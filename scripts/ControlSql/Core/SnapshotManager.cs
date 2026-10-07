using System;
using System.IO;
using System.Security.Cryptography;
using System.Text;
using ControlSql.Models;

namespace ControlSql.Core;

/// <summary>
/// Менеджер слепков SQL-объектов
/// </summary>
public class SnapshotManager
{
    private readonly string _taskRoot;
    private readonly string _gitFolder;

    public SnapshotManager(string taskRoot)
    {
        _taskRoot = taskRoot;
        _gitFolder = CreateGitFolder(taskRoot);
    }

    private static string CreateGitFolder(string taskRoot)
    {
        var timestamp = DateTime.Now.ToString("yyyy_MM_dd__HH_mm");
        var gitPath = Path.Combine(taskRoot, $"Git_{timestamp}");
        
        if (!Directory.Exists(gitPath))
            Directory.CreateDirectory(gitPath);
            
        return gitPath;
    }

    public string GitFolder => _gitFolder;

    /// <summary>
    /// Создать слепок объекта из текста
    /// </summary>
    public SnapshotInfo CreateSnapshot(string objectName, SqlObjectType objectType, string text, string db)
    {
        var subFolder = GetSubFolder(objectType);
        var folder = Path.Combine(_gitFolder, subFolder);
        
        if (!Directory.Exists(folder))
            Directory.CreateDirectory(folder);
            
        var filePath = Path.Combine(folder, $"{objectName}.sql");
        
        // Добавляем заголовок слепка
        var snapshotText = CreateSnapshotHeader(objectName, objectType, db) + "\r\n" + text;
        
        var hash = ComputeHash(text);
        var snapshotTime = DateTime.Now;
        
        File.WriteAllText(filePath, snapshotText, Encoding.UTF8);
        
        return new SnapshotInfo
        {
            FilePath = filePath,
            Hash = hash,
            SnapshotTime = snapshotTime,
            ObjectName = objectName,
            ObjectType = objectType
        };
    }

    /// <summary>
    /// Прочитать слепок из файла
    /// </summary>
    public (string text, SnapshotInfo info)? ReadSnapshot(string filePath)
    {
        if (!File.Exists(filePath))
            return null;
            
        var text = File.ReadAllText(filePath, Encoding.UTF8);
        var info = ParseSnapshotHeader(text, filePath);
        var cleanText = ExtractBody(text);
        
        return (cleanText, info);
    }

    /// <summary>
    /// Найти слепок объекта
    /// </summary>
    public string? FindSnapshotFile(string objectName, SqlObjectType objectType)
    {
        // Ищем во всех папках Git_*
        var gitDirs = Directory.GetDirectories(_taskRoot, "Git_*");
        
        foreach (var gitDir in gitDirs.OrderByDescending(d => d)) // свежие первыми
        {
            var subFolder = GetSubFolder(objectType);
            var filePath = Path.Combine(gitDir, subFolder, $"{objectName}.sql");
            if (File.Exists(filePath))
                return filePath;
        }
        return null;
    }

    private static string GetSubFolder(SqlObjectType type) => type switch
    {
        SqlObjectType.Procedure => "golden\\Procedure",
        SqlObjectType.Function => "golden\\Function",
        SqlObjectType.View => "golden\\View",
        SqlObjectType.Trigger => "golden\\Trigger",
        _ => "golden\\Other"
    };

    private static string CreateSnapshotHeader(string objectName, SqlObjectType objectType, string db)
    {
        var now = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
        return $@"-- ============================================================
-- SNAPSHOT: {db}.dbo.{objectName}
-- Дата создания: {now}
-- Создано: CONTROL_SQL (AI-сессия)
-- Тип объекта: {objectType}
-- ============================================================
-- ВЕРСИЯ_БД: {now} (ДО нашей работы)
-- ХЭШ: sha256:{ComputeHashPlaceholder()}
-- ============================================================";
    }

    private static SnapshotInfo ParseSnapshotHeader(string text, string filePath)
    {
        var info = new SnapshotInfo { FilePath = filePath };
        
        var lines = text.Split('\n');
        foreach (var line in lines)
        {
            if (line.StartsWith("-- Дата создания:"))
                DateTime.TryParse(line.Replace("-- Дата создания:", "").Trim(), out var dt);
            else if (line.StartsWith("-- ХЭШ: sha256:"))
                info.Hash = line.Replace("-- ХЭШ: sha256:", "").Trim();
        }
        
        info.SnapshotTime = File.GetLastWriteTime(filePath);
        return info;
    }

    private static string ExtractBody(string text)
    {
        // Удаляем заголовок слепка (все строки начинающиеся с -- до первого CREATE)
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

    private static string ComputeHashPlaceholder() => "COMPUTED_AT_SAVE";

    public static string ComputeHash(string text)
    {
        using var sha256 = SHA256.Create();
        var bytes = Encoding.UTF8.GetBytes(text);
        var hashBytes = sha256.ComputeHash(bytes);
        return Convert.ToHexString(hashBytes).ToLowerInvariant();
    }
}

/// <summary>
/// Информация о слепке
/// </summary>
public class SnapshotInfo
{
    public string FilePath { get; set; } = string.Empty;
    public string Hash { get; set; } = string.Empty;
    public DateTime SnapshotTime { get; set; }
    public string ObjectName { get; set; } = string.Empty;
    public SqlObjectType ObjectType { get; set; }
}
