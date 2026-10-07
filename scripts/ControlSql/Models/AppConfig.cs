using System.Collections.Generic;

namespace ControlSql.Models;

/// <summary>
/// Конфигурация подключения к БД
/// </summary>
public class DbConnectionConfig
{
    public string Server { get; set; } = string.Empty;
    public string Database { get; set; } = string.Empty;
    public string User { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
}

/// <summary>
/// Конфигурация сервиса
/// </summary>
public class AppConfig
{
    public Dictionary<string, DbConnectionConfig> Databases { get; set; } = new();
    public string DefaultDb { get; set; } = "dev_golden";
    public string SnapshotRootTemplate { get; set; } = "{task_root}\\Git_{timestamp}";
    public string IsqlPath { get; set; } = @"C:\Program Files\Sybase\SQL Anywhere 12\bin64\isql.exe";
    public int IsqlTimeoutSec { get; set; } = 30;
}
