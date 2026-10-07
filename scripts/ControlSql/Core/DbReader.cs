using System.Diagnostics;
using System.Text;
using ControlSql.Models;

namespace ControlSql.Core;

/// <summary>
/// Чтение объектов из БД Sybase ASA через isql
/// </summary>
public class DbReader
{
    private readonly AppConfig _config;
    private readonly string _dbName;

    public DbReader(AppConfig config, string dbName)
    {
        _config = config;
        _dbName = dbName;
    }

    /// <summary>
    /// Получить текст объекта из БД
    /// </summary>
    public string? GetObjectText(string objectName, SqlObjectType objectType)
    {
        var dbConfig = GetDbConfig();
        if (dbConfig == null)
            throw new InvalidOperationException($"БД {_dbName} не настроена");

        var query = BuildQuery(objectName, objectType);
        
        return ExecuteIsql(query, dbConfig);
    }

    /// <summary>
    /// Проверить существование объекта в БД
    /// </summary>
    public bool ObjectExists(string objectName, SqlObjectType objectType)
    {
        var dbConfig = GetDbConfig();
        if (dbConfig == null)
            return false;

        var typeWhere = objectType switch
        {
            SqlObjectType.Procedure => "AND proc_type = 2",
            SqlObjectType.Function => "AND proc_type IN (1, 3)",
            SqlObjectType.View => "AND proc_type = 1 AND object_type = 'V'",
            SqlObjectType.Trigger => "AND object_type = 'T'",
            _ => ""
        };

        var query = $@"
SELECT 1 FROM sysobjects 
WHERE name = '{objectName}' {typeWhere}";

        var result = ExecuteIsql(query, dbConfig);
        return !string.IsNullOrWhiteSpace(result);
    }

    /// <summary>
    /// Вычислить hash текста объекта в БД
    /// </summary>
    public string ComputeDbHash(string objectName, SqlObjectType objectType)
    {
        var text = GetObjectText(objectName, objectType);
        if (text == null)
            return string.Empty;
        return SnapshotManager.ComputeHash(text);
    }

    private string? ExecuteIsql(string query, DbConnectionConfig dbConfig)
    {
        if (!File.Exists(_config.IsqlPath))
            throw new FileNotFoundException($"isql не найден: {_config.IsqlPath}");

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

        process.StandardInput.WriteLine("SET OPTION ANSI_NULLS = ON");
        process.StandardInput.WriteLine("SET OPTION ANSI_WARNINGS = ON");
        process.StandardInput.WriteLine(query);
        process.StandardInput.WriteLine("GO");
        process.StandardInput.WriteLine("EXIT");

        var output = process.StandardOutput.ReadToEnd();
        var error = process.StandardError.ReadToEnd();

        process.WaitForExit(_config.IsqlTimeoutSec * 1000);

        if (!string.IsNullOrWhiteSpace(error))
            Console.WriteLine($"[WARN] isql stderr: {error}");

        // Убираем служебные строки isql
        return CleanIsqlOutput(output);
    }

    private static string? CleanIsqlOutput(string output)
    {
        if (string.IsNullOrWhiteSpace(output))
            return null;

        var lines = output.Split('\n')
            .Where(l => !string.IsNullOrWhiteSpace(l))
            .Select(l => l.Trim())
            .ToList();

        // Убираем пустые строки в начале и конце
        while (lines.Count > 0 && string.IsNullOrWhiteSpace(lines[0]))
            lines.RemoveAt(0);
        while (lines.Count > 0 && string.IsNullOrWhiteSpace(lines[^1]))
            lines.RemoveAt(lines.Count - 1);

        // Убираем строки "------", заголовки и т.д.
        lines = lines
            .Where(l => !l.StartsWith("---") && !l.Contains(" rows affected"))
            .ToList();

        var result = string.Join("\n", lines);
        return string.IsNullOrWhiteSpace(result) ? null : result;
    }

    private string BuildQuery(string objectName, SqlObjectType objectType) => objectType switch
    {
        SqlObjectType.Procedure or SqlObjectType.Function =>
            $@"SELECT syscomments.text FROM sysprocedures 
JOIN sysobjects ON sysprocedures.id = sysobjects.id 
WHERE sysobjects.name = '{objectName}'
ORDER BY sysprocedures.colid",

        SqlObjectType.View =>
            $@"SELECT definition FROM sysviews 
JOIN sysobjects ON sysviews.view_id = sysobjects.id 
WHERE sysobjects.name = '{objectName}'",

        SqlObjectType.Trigger =>
            $@"SELECT tsql FROM systriggers 
JOIN sysobjects ON systriggers.table_id = sysobjects.id 
WHERE sysobjects.name = '{objectName}'",

        _ => throw new NotSupportedException($"Тип объекта {objectType} не поддерживается")
    };

    private DbConnectionConfig? GetDbConfig()
    {
        return _config.Databases.GetValueOrDefault(_dbName);
    }
}
