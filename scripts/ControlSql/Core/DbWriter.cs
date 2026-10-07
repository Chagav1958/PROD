using System.Diagnostics;
using System.Text;
using ControlSql.Models;

namespace ControlSql.Core;

/// <summary>
/// Запись объектов в БД Sybase ASA через isql
/// </summary>
public class DbWriter
{
    private readonly AppConfig _config;
    private readonly string _dbName;

    public DbWriter(AppConfig config, string dbName)
    {
        _config = config;
        _dbName = dbName;
    }

    /// <summary>
    /// Импортировать объект в БД из SQL-файла
    /// </summary>
    public ImportResult ImportFromFile(string filePath, string objectName, SqlObjectType objectType)
    {
        if (!File.Exists(filePath))
            return new ImportResult { Success = false, ErrorMessage = $"Файл не найден: {filePath}" };

        var dbConfig = GetDbConfig();
        if (dbConfig == null)
            return new ImportResult { Success = false, ErrorMessage = $"БД {_dbName} не настроена" };

        var sqlContent = File.ReadAllText(filePath, Encoding.UTF8);
        
        // Убираем заголовок слепка (если есть)
        sqlContent = RemoveSnapshotHeader(sqlContent);

        return ExecuteImport(sqlContent, dbConfig, objectName, objectType);
    }

    private ImportResult ExecuteImport(string sql, DbConnectionConfig dbConfig, string objectName, SqlObjectType objectType)
    {
        if (!File.Exists(_config.IsqlPath))
            return new ImportResult { Success = false, ErrorMessage = $"isql не найден: {_config.IsqlPath}" };

        // Для procedure/function: DROP + CREATE
        // Для view: DROP VIEW + CREATE VIEW
        // Для trigger: DROP TRIGGER + CREATE TRIGGER
        var dropStmt = BuildDropStatement(objectName, objectType);
        var fullSql = $@"
{dropStmt}
GO
{sql}
GO
";

        var args = $@"-S {dbConfig.Server} -D {dbConfig.Database} -U {dbConfig.User} -P {dbConfig.Password} -w 65535";

        var startInfo = new ProcessStartInfo
        {
            FileName = _config.IsqlPath,
            Arguments = args,
            RedirectStandardInput = true,
            RedirectStandardOutput = true,
            RedirectStandardError = true,
            UseShellExecute = false,
            CreateNoWindow = true,
            StandardOutputEncoding = Encoding.UTF8,
            StandardErrorEncoding = Encoding.UTF8
        };

        using var process = new Process { StartInfo = startInfo };
        process.Start();

        process.StandardInput.Write(fullSql);
        process.StandardInput.Close();

        var output = process.StandardOutput.ReadToEnd();
        var error = process.StandardError.ReadToEnd();

        process.WaitForExit(_config.IsqlTimeoutSec * 1000);

        var success = process.ExitCode == 0 && string.IsNullOrWhiteSpace(error);

        return new ImportResult
        {
            Success = success,
            Output = output,
            ErrorMessage = success ? null : error
        };
    }

    private static string BuildDropStatement(string objectName, SqlObjectType objectType) => objectType switch
    {
        SqlObjectType.Procedure => $"DROP PROCEDURE {objectName}",
        SqlObjectType.Function => $"DROP FUNCTION {objectName}",
        SqlObjectType.View => $"DROP VIEW {objectName}",
        SqlObjectType.Trigger => $"DROP TRIGGER {objectName}",
        _ => throw new NotSupportedException($"Тип объекта {objectType} не поддерживается")
    };

    private static string RemoveSnapshotHeader(string text)
    {
        var lines = text.Split('\n');
        var result = new List<string>();
        bool foundCreate = false;

        foreach (var line in lines)
        {
            if (!foundCreate && line.TrimStart().StartsWith("CREATE", StringComparison.OrdinalIgnoreCase))
                foundCreate = true;

            if (foundCreate)
                result.Add(line);
        }

        return string.Join("\n", result);
    }

    private DbConnectionConfig? GetDbConfig()
    {
        return _config.Databases.GetValueOrDefault(_dbName);
    }
}

/// <summary>
/// Результат импорта
/// </summary>
public class ImportResult
{
    public bool Success { get; set; }
    public string? Output { get; set; }
    public string? ErrorMessage { get; set; }
}
