using ControlSql.Core;
using ControlSql.Models;

namespace ControlSql.Commands;

/// <summary>
/// Команда CHECK - проверка объектов задачи
/// </summary>
public class CheckCommand
{
    private readonly ObjectsRegistryManager _registry;
    private readonly DbReader _dbReader;
    private readonly SnapshotManager _snapshotManager;
    private readonly DiffEngine _diffEngine;

    public CheckCommand(ObjectsRegistryManager registry, DbReader dbReader, 
        SnapshotManager snapshotManager, DiffEngine diffEngine)
    {
        _registry = registry;
        _dbReader = dbReader;
        _snapshotManager = snapshotManager;
        _diffEngine = diffEngine;
    }

    /// <summary>
    /// Проверить все объекты задачи или один объект
    /// </summary>
    public CheckSummary Check(string? objectName = null, bool interactive = false)
    {
        var summary = new CheckSummary
        {
            TaskName = _registry.Registry.Task,
            CheckTime = DateTime.Now
        };

        var objects = objectName != null
            ? _registry.GetActiveObjects().Where(o => o.Name.Equals(objectName, StringComparison.OrdinalIgnoreCase))
            : _registry.GetActiveObjects();

        foreach (var obj in objects)
        {
            var result = CheckSingleObject(obj);
            summary.Results.Add(result);
            
            // Обновляем статус в перечне
            _registry.UpdateObject(obj.Name, o =>
            {
                o.LastCheck = summary.CheckTime;
                o.LastResult = result.Result;
                if (result.Result == CheckResultType.Conflict)
                    o.Status = TaskObjectStatus.Conflict;
                else if (result.Result == CheckResultType.Match)
                    o.Status = TaskObjectStatus.Checked;
            });
        }

        // Подсчёт статистики
        summary.TotalObjects = summary.Results.Count;
        summary.MatchCount = summary.Results.Count(r => r.Result == CheckResultType.Match);
        summary.ConflictCount = summary.Results.Count(r => r.Result == CheckResultType.Conflict);
        summary.NoSnapshotCount = summary.Results.Count(r => r.Result == CheckResultType.NoSnapshot);
        summary.NotFoundCount = summary.Results.Count(r => r.Result == CheckResultType.ObjectNotFound);
        summary.ErrorCount = summary.Results.Count(r => r.Result == CheckResultType.Error);

        _registry.Save();

        return summary;
    }

    private CheckResult CheckSingleObject(TaskObject obj)
    {
        var result = new CheckResult
        {
            ObjectName = obj.Name,
            ObjectType = obj.Type
        };

        try
        {
            // 1. Читаем слепок
            string? snapshotText = null;
            if (obj.SnapshotFile != null && File.Exists(obj.SnapshotFile))
            {
                var snapshotData = _snapshotManager.ReadSnapshot(obj.SnapshotFile);
                if (snapshotData.HasValue)
                {
                    snapshotText = snapshotData.Value.text;
                    result.SnapshotFile = obj.SnapshotFile;
                    result.SnapshotHash = snapshotData.Value.info.Hash;
                    result.SnapshotTime = snapshotData.Value.info.SnapshotTime;
                }
            }

            if (snapshotText == null)
            {
                result.Result = CheckResultType.NoSnapshot;
                return result;
            }

            // 2. Читаем текущее состояние из БД
            var dbText = _dbReader.GetObjectText(obj.Name, obj.Type);

            if (dbText == null)
            {
                result.Result = CheckResultType.ObjectNotFound;
                return result;
            }

            // 3. Сравниваем
            return _diffEngine.CompareWithSnapshot(obj.Name, obj.Type, snapshotText, dbText);
        }
        catch (Exception ex)
        {
            result.Result = CheckResultType.Error;
            result.ErrorMessage = ex.Message;
            return result;
        }
    }

    public static void PrintSummary(CheckSummary summary)
    {
        Console.WriteLine();
        Console.WriteLine($"=== ПРОВЕРКА SQL-ОБЪЕКТОВ: {summary.TaskName} ===");
        Console.WriteLine($"Время проверки: {summary.CheckTime:yyyy-MM-dd HH:mm:ss}");
        Console.WriteLine();
        Console.WriteLine($"{"Объект",-35} | {"Тип",-10} | {"Слепок",-18} | {"Статус БД",-10}");
        Console.WriteLine(new string('-', 80));

        foreach (var r in summary.Results)
        {
            var snapshotTime = r.SnapshotTime?.ToString("HH:mm") ?? "-";
            var statusIcon = r.Result switch
            {
                CheckResultType.Match => "✓ MATCH",
                CheckResultType.Conflict => "⚠ CONFLICT",
                CheckResultType.NoSnapshot => "⊘ NO_SNAPSHOT",
                CheckResultType.ObjectNotFound => "✗ NOT_FOUND",
                CheckResultType.Error => $"✗ ERROR: {r.ErrorMessage}",
                _ => "?"
            };

            Console.WriteLine($"{r.ObjectName,-35} | {r.ObjectType,-10} | {snapshotTime,-18} | {statusIcon}");
        }

        Console.WriteLine();
        Console.WriteLine($"ИТОГО: {summary.TotalObjects} объектов | " +
            $"✓ {summary.MatchCount} | " +
            $"⚠ {summary.ConflictCount} конфликтов | " +
            $"⊘ {summary.NoSnapshotCount} без слепка | " +
            $"✗ {summary.NotFoundCount} не найдено");
    }
}
