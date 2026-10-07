using ControlSql.Core;
using ControlSql.Models;
using System;
using System.Collections.Generic;
using System.Text.RegularExpressions;

namespace ControlSql.Commands;

/// <summary>
/// Команда INIT - инициализация перечня объектов для задачи
/// </summary>
public class InitCommand
{
    private readonly ObjectsRegistryManager _registry;
    private readonly SnapshotManager _snapshotManager;
    private readonly DbReader _dbReader;

    public InitCommand(ObjectsRegistryManager registry, SnapshotManager snapshotManager, DbReader dbReader)
    {
        _registry = registry;
        _snapshotManager = snapshotManager;
        _dbReader = dbReader;
    }

    /// <summary>
    /// Инициализировать перечень объектов для задачи
    /// </summary>
    public InitResult Init(string taskName, string dbName, string[]? explicitObjects = null)
    {
        var result = new InitResult { TaskName = taskName };

        // Парсим ПЛАН_РЕАЛИЗАЦИИ.txt для извлечения имён объектов
        var planObjects = ParsePlanFile();

        // Объединяем с явно указанными
        var allObjects = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        
        if (explicitObjects != null)
            foreach (var o in explicitObjects)
                allObjects.Add(o);
                
        foreach (var o in planObjects)
            allObjects.Add(o);

        Console.WriteLine($"[{taskName}] Найдено объектов для контроля: {allObjects.Count}");

        // Создаём слепки для каждого объекта
        foreach (var objectName in allObjects)
        {
            var objResult = ProcessObject(objectName, dbName);
            result.ObjectResults.Add(objResult);
            
            if (objResult.Success)
                result.SuccessCount++;
            else
                result.FailedCount++;
        }

        // Заполняем перечень
        _registry.Registry.Task = taskName;
        _registry.Registry.Db = dbName;

        foreach (var objResult in result.ObjectResults.Where(r => r.Success))
        {
            var obj = new TaskObject
            {
                Name = objResult.ObjectName,
                Type = DetectObjectType(objResult.ObjectName),
                Schema = "dbo",
                SnapshotFile = objResult.SnapshotFile,
                SnapshotHash = objResult.SnapshotHash,
                SnapshotTime = objResult.SnapshotTime,
                Status = TaskObjectStatus.Pending,
                Note = "создан автоматически"
            };

            try
            {
                _registry.AddObject(obj);
            }
            catch (InvalidOperationException)
            {
                // Уже существует - обновляем
                _registry.UpdateObject(obj.Name, o =>
                {
                    o.SnapshotFile = obj.SnapshotFile;
                    o.SnapshotHash = obj.SnapshotHash;
                    o.SnapshotTime = obj.SnapshotTime;
                    o.Status = TaskObjectStatus.Pending;
                });
            }
        }

        _registry.Save();

        return result;
    }

    private ObjectProcessResult ProcessObject(string objectName, string dbName)
    {
        var result = new ObjectProcessResult { ObjectName = objectName };

        try
        {
            // Определяем тип объекта
            var objectType = DetectObjectType(objectName);

            // Проверяем существование в БД
            if (!_dbReader.ObjectExists(objectName, objectType))
            {
                result.Success = false;
                result.ErrorMessage = "Объект не найден в БД";
                return result;
            }

            // Получаем текст из БД
            var text = _dbReader.GetObjectText(objectName, objectType);
            if (text == null)
            {
                result.Success = false;
                result.ErrorMessage = "Не удалось прочитать текст объекта";
                return result;
            }

            // Создаём слепок
            var snapshotInfo = _snapshotManager.CreateSnapshot(objectName, objectType, text, dbName);
            
            result.Success = true;
            result.ObjectType = objectType;
            result.SnapshotFile = snapshotInfo.FilePath;
            result.SnapshotHash = snapshotInfo.Hash;
            result.SnapshotTime = snapshotInfo.SnapshotTime;
        }
        catch (Exception ex)
        {
            result.Success = false;
            result.ErrorMessage = ex.Message;
        }

        return result;
    }

    private List<string> ParsePlanFile()
    {
        var objects = new List<string>();
        var planPath = Path.Combine(_registry.Registry.TaskRoot, "ПЛАН_РЕАЛИЗАЦИИ.txt");

        if (!File.Exists(planPath))
            return objects;

        var content = File.ReadAllText(planPath);

        // Паттерны для поиска имён объектов SQL
        var patterns = new[]
        {
            @"\b(usp_\w+)\b",           // usp_...
            @"\b(fn_\w+)\b",             // fn_...
            @"\b(v_\w+)\b",             // v_...
            @"\b(trg_\w+)\b",           // trg_...
        };

        foreach (var pattern in patterns)
        {
            var matches = Regex.Matches(content, pattern, RegexOptions.IgnoreCase);
            foreach (Match m in matches)
                objects.Add(m.Groups[1].Value);
        }

        return objects.Distinct().ToList();
    }

    private static SqlObjectType DetectObjectType(string objectName)
    {
        if (objectName.StartsWith("usp_", StringComparison.OrdinalIgnoreCase))
            return SqlObjectType.Procedure;
        if (objectName.StartsWith("fn_", StringComparison.OrdinalIgnoreCase))
            return SqlObjectType.Function;
        if (objectName.StartsWith("v_", StringComparison.OrdinalIgnoreCase))
            return SqlObjectType.View;
        if (objectName.StartsWith("trg_", StringComparison.OrdinalIgnoreCase))
            return SqlObjectType.Trigger;
        return SqlObjectType.Procedure; // по умолчанию
    }

    public static void PrintResult(InitResult result, string? taskRoot = null)
    {
        Console.WriteLine();
        Console.WriteLine($"=== INIT: {result.TaskName} ===");
        Console.WriteLine($"Папка: {taskRoot ?? "N/A"}");
        Console.WriteLine();
        
        foreach (var obj in result.ObjectResults)
        {
            var icon = obj.Success ? "✓" : "✗";
            var type = obj.ObjectType.ToString();
            Console.WriteLine($"  {icon} {obj.ObjectName,-35} [{type}]");
            if (!obj.Success)
                Console.WriteLine($"    Ошибка: {obj.ErrorMessage}");
        }

        Console.WriteLine();
        Console.WriteLine($"ИТОГО: ✓ {result.SuccessCount} создано | ✗ {result.FailedCount} ошибок");
    }
}

public class ObjectProcessResult
{
    public string ObjectName { get; set; } = string.Empty;
    public SqlObjectType ObjectType { get; set; }
    public bool Success { get; set; }
    public string? SnapshotFile { get; set; }
    public string? SnapshotHash { get; set; }
    public DateTime? SnapshotTime { get; set; }
    public string? ErrorMessage { get; set; }
}

public class InitResult
{
    public string TaskName { get; set; } = string.Empty;
    public int SuccessCount { get; set; }
    public int FailedCount { get; set; }
    public List<ObjectProcessResult> ObjectResults { get; set; } = new();
}
