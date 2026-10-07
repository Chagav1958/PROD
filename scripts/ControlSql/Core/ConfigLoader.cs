using System.Text.Json;
using ControlSql.Models;

namespace ControlSql.Core;

/// <summary>
/// Загрузчик конфигурации
/// </summary>
public static class ConfigLoader
{
    private static AppConfig? _config;
    private static readonly object _lock = new();

    public static AppConfig Load(string configPath = "config.json")
    {
        lock (_lock)
        {
            if (_config != null)
                return _config;

            var fullPath = FindConfigFile(configPath);
            if (fullPath == null)
                throw new FileNotFoundException($"Конфигурация не найдена: {configPath}");

            var json = File.ReadAllText(fullPath);
            var options = new JsonSerializerOptions
            {
                PropertyNamingPolicy = JsonNamingPolicy.CamelCase
            };
            
            // Подстановка {file:...}
            json = SubstituteSecrets(json, fullPath);

            _config = JsonSerializer.Deserialize<AppConfig>(json, options);
            return _config ?? throw new InvalidOperationException("Конфигурация пуста");
        }
    }

    private static string? FindConfigFile(string configPath)
    {
        var searchPaths = new[]
        {
            configPath,
            Path.Combine(AppDomain.CurrentDomain.BaseDirectory, configPath),
            Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "..", "..", "..", "..", "..", "config", configPath),
            @"C:\AIS\AI\Prod\config\control_sql.json",
            @"C:\AIS\AI\Prod\config\config.json"
        };

        foreach (var path in searchPaths)
        {
            if (File.Exists(path))
                return Path.GetFullPath(path);
        }
        return null;
    }

    private static string SubstituteSecrets(string json, string configFilePath)
    {
        var configDir = Path.GetDirectoryName(configFilePath) ?? "";
        
        // Подстановка {file:config.json:key}
        var pattern = @"\{file:([^:}]+):([^}]+)\}";
        return System.Text.RegularExpressions.Regex.Replace(json, pattern, match =>
        {
            var file = match.Groups[1].Value;
            var key = match.Groups[2].Value;
            
            var filePath = file == "config.json" 
                ? Path.Combine(configDir, "..", "..", "..", "..", "config", file)
                : Path.Combine(configDir, file);
            filePath = Path.GetFullPath(filePath);
            
            if (!File.Exists(filePath))
                return match.Value; // вернуть как есть, если файл не найден
                
            var fileJson = File.ReadAllText(filePath);
            try
            {
                using var doc = JsonDocument.Parse(fileJson);
                if (doc.RootElement.TryGetProperty(key, out var value))
                    return value.GetString() ?? match.Value;
            }
            catch { }
            return match.Value;
        });
    }

    public static void Reset()
    {
        lock (_lock)
        {
            _config = null;
        }
    }
}
