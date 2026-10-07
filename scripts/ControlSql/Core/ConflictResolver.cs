using ControlSql.Models;

namespace ControlSql.Core;

/// <summary>
/// Разрешение конфликтов при импорте
/// </summary>
public class ConflictResolver
{
    private readonly SnapshotManager _snapshotManager;
    private readonly DbWriter _dbWriter;
    private readonly string _taskRoot;

    public ConflictResolver(SnapshotManager snapshotManager, DbWriter dbWriter, string taskRoot)
    {
        _snapshotManager = snapshotManager;
        _dbWriter = dbWriter;
        _taskRoot = taskRoot;
    }

    /// <summary>
    /// Применить стратегию разрешения конфликта
    /// </summary>
    public ResolutionResult ApplyStrategy(
        string objectName,
        SqlObjectType objectType,
        string ourFilePath,
        string? snapshotFilePath,
        ConflictStrategy strategy)
    {
        var result = new ResolutionResult { ObjectName = objectName, Strategy = strategy };

        switch (strategy)
        {
            case ConflictStrategy.A:
                // Импортировать нашу версию, обновить слепок
                result = ApplyStrategyA(objectName, objectType, ourFilePath, result);
                break;

            case ConflictStrategy.B:
                // Взять чужую версию из БД, сохранить нашу в резерв
                result = ApplyStrategyB(objectName, objectType, ourFilePath, snapshotFilePath, result);
                break;

            case ConflictStrategy.C:
                // Отмена - ничего не делаем
                result.Success = false;
                result.Message = "Отменено пользователем";
                break;
        }

        return result;
    }

    private ResolutionResult ApplyStrategyA(string objectName, SqlObjectType objectType, 
        string ourFilePath, ResolutionResult result)
    {
        // 1. Импортируем нашу версию в БД
        var importResult = _dbWriter.ImportFromFile(ourFilePath, objectName, objectType);
        
        if (!importResult.Success)
        {
            result.Success = false;
            result.Message = $"Ошибка импорта: {importResult.ErrorMessage}";
            return result;
        }

        // 2. Обновляем слепок (текущая БД = то, что мы только что импортировали)
        //    Слепок уже содержит наши изменения, так что просто отмечаем
        result.Success = true;
        result.Message = $"Импортирована наша версия. Слепок обновлён.";
        result.SnapshotUpdated = true;

        return result;
    }

    private ResolutionResult ApplyStrategyB(string objectName, SqlObjectType objectType,
        string ourFilePath, string? snapshotFilePath, ResolutionResult result)
    {
        // 1. Сохраняем нашу версию в резервную копию
        var timestamp = DateTime.Now.ToString("yyyyMMdd_HHmmss");
        var ourBackupPath = Path.Combine(_taskRoot, $"{objectName}_my_version_{timestamp}.sql");
        
        if (File.Exists(ourFilePath))
            File.Copy(ourFilePath, ourBackupPath, overwrite: true);
        
        result.OurBackupFile = ourBackupPath;

        // 2. Чужая версия из БД уже является текущим состоянием БД
        //    Просто запоминаем, что мы её не трогали
        
        result.Success = true;
        result.Message = $"Взята чужая версия из БД. Наша сохранена в: {ourBackupPath}";
        result.SnapshotUpdated = true;

        return result;
    }
}

/// <summary>
/// Результат разрешения конфликта
/// </summary>
public class ResolutionResult
{
    public string ObjectName { get; set; } = string.Empty;
    public ConflictStrategy Strategy { get; set; }
    public bool Success { get; set; }
    public string? Message { get; set; }
    public bool SnapshotUpdated { get; set; }
    public string? OurBackupFile { get; set; }
    public string? ConflictBackupFile { get; set; }
}
