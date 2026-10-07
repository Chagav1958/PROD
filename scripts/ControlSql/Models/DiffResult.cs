using System.Collections.Generic;

namespace ControlSql.Models;

/// <summary>
/// Результат сравнения двух текстов
/// </summary>
public class DiffResult
{
    public bool AreEqual { get; set; }
    public string? DiffText { get; set; }
    public int LinesAdded { get; set; }
    public int LinesRemoved { get; set; }
    public int LinesUnchanged { get; set; }
    public List<DiffLine> DiffLines { get; set; } = new();
}

/// <summary>
/// Одна строка в diff
/// </summary>
public class DiffLine
{
    public DiffLineType Type { get; set; }
    public int? LeftLineNum { get; set; }
    public int? RightLineNum { get; set; }
    public string Content { get; set; } = string.Empty;
}

/// <summary>
/// Тип строки в diff
/// </summary>
public enum DiffLineType
{
    Unchanged,
    Added,
    Removed
}
