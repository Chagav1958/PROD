using System;
using System.Collections.Generic;

namespace ControlSql.Models;

/// <summary>
/// Результат проверки одного объекта
/// </summary>
public class CheckResult
{
    public string ObjectName { get; set; } = string.Empty;
    public SqlObjectType ObjectType { get; set; }
    public CheckResultType Result { get; set; }
    public string? SnapshotHash { get; set; }
    public string? DbHash { get; set; }
    public DateTime? SnapshotTime { get; set; }
    public string? SnapshotFile { get; set; }
    public string? DiffText { get; set; }
    public string? ErrorMessage { get; set; }
}

/// <summary>
/// Результат проверки всех объектов задачи
/// </summary>
public class CheckSummary
{
    public string TaskName { get; set; } = string.Empty;
    public DateTime CheckTime { get; set; } = DateTime.Now;
    public int TotalObjects { get; set; }
    public int MatchCount { get; set; }
    public int ConflictCount { get; set; }
    public int NoSnapshotCount { get; set; }
    public int NotFoundCount { get; set; }
    public int ErrorCount { get; set; }
    public List<CheckResult> Results { get; set; } = new();
    
    public bool HasConflicts => ConflictCount > 0;
    public bool AllMatch => ConflictCount == 0 && NoSnapshotCount == 0 && NotFoundCount == 0 && ErrorCount == 0;
}
