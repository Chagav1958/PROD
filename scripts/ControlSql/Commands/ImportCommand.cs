using ControlSql.Core;
using ControlSql.Models;

namespace ControlSql.Commands;

/// <summary>
/// Команда IMPORT - импорт объекта с контролем
/// </summary>
public class ImportCommand
{
    private readonly ObjectsRegistryManager _registry;
    private readonly CheckCommand _checkCommand;
    private readonly ConflictResolver _conflictResolver;
    private readonly string _taskRoot;

    public ImportCommand(ObjectsRegistryManager registry, CheckCommand checkCommand,
        ConflictResolver conflictResolver, string taskRoot)
    {
        _registry = registry;
        _checkCommand = checkCommand;
        _conflictResolver = conflictResolver;
        _taskRoot = taskRoot;
    }

    /// <summary>
    /// Импортировать объект
    /// </summary>
    public ImportCommandResult Import(string filePath, ConflictStrategy? strategy = null)
    {
        var result = new ImportCommandResult { FilePath = filePath };

        // 1. Определяем имя объекта из пути файла
        var fileName = Path.GetFileNameWithoutExtension(filePath);
        var obj = _registry.GetObject(fileName);

        if (obj == null)
        {
            result.Success = false;
            result.Message = $"Объект '{fileName}' не найден в перечне задачи. Добавьте его через CONTROL_SQL -Add.";
            return result;
        }

        if (obj.Status == TaskObjectStatus.Removed)
        {
            result.Success = false;
            result.Message = $"Объект '{fileName}' удалён из перечня.";
            return result;
        }

        // 2. Проверяем объект
        var checkSummary = _checkCommand.Check(fileName);
        var checkResult = checkSummary.Results.FirstOrDefault();

        if (checkResult == null)
        {
            result.Success = false;
            result.Message = "Не удалось выполнить проверку объекта";
            return result;
        }

        result.CheckResult = checkResult;

        // 3. Если конфликт - нужна стратегия
        if (checkResult.Result == CheckResultType.Conflict)
        {
            if (strategy == null)
            {
                result.NeedsStrategySelection = true;
                result.Message = $"Конфликт: объект '{fileName}' изменился в БД. Выберите стратегию: A (импортировать нашу), B (взять чужую), C (отмена)";
                return result;
            }

            // Применяем стратегию
            var resolutionResult = _conflictResolver.ApplyStrategy(
                fileName,
                obj.Type,
                filePath,
                obj.SnapshotFile,
                strategy.Value);

            result.Success = resolutionResult.Success;
            result.Message = resolutionResult.Message;

            if (resolutionResult.Success)
            {
                // Обновляем статус в перечне
                _registry.UpdateObject(fileName, o =>
                {
                    o.Status = TaskObjectStatus.Imported;
                    o.Resolution = strategy;
                    o.ResolutionTime = DateTime.Now;
                    o.Note = resolutionResult.Message;
                });
                _registry.Save();
            }

            return result;
        }

        // 4. MATCH - импортируем без вопросов
        if (checkResult.Result == CheckResultType.Match)
        {
            // TODO: вызвать DbWriter.ImportFromFile
            result.Success = true;
            result.Message = $"Объект '{fileName}' не изменился. Импорт разрешён.";
            return result;
        }

        // 5. NO_SNAPSHOT или OBJECT_NOT_FOUND
        result.Success = false;
        result.Message = checkResult.Result switch
        {
            CheckResultType.NoSnapshot => "Слепок не найден. Выполните CONTROL_SQL -Init или -Add.",
            CheckResultType.ObjectNotFound => "Объект не найден в БД.",
            _ => "Проверка не пройдена."
        };

        return result;
    }
}

public class ImportCommandResult
{
    public string FilePath { get; set; } = string.Empty;
    public bool Success { get; set; }
    public string? Message { get; set; }
    public bool NeedsStrategySelection { get; set; }
    public CheckResult? CheckResult { get; set; }
}
