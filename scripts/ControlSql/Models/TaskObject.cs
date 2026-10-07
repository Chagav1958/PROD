using System;
using System.Collections.Generic;

namespace ControlSql.Models;

/// <summary>
/// Типы SQL-объектов
/// </summary>
public enum SqlObjectType
{
    Procedure,
    Function,
    View,
    Trigger
}

/// <summary>
/// Статус объекта в перечне задачи
/// </summary>
public enum TaskObjectStatus
{
    Pending,    // ожидает проверки
    Checked,    // проверен, без конфликтов
    Conflict,   // обнаружен конфликт
    Imported,   // импортирован
    Removed     // удален из перечня (но слепок сохранён)
}

/// <summary>
/// Результат проверки одного объекта
/// </summary>
public enum CheckResultType
{
    Match,              // БД совпадает со слепком
    Conflict,           // БД отличается от слепка (чужие изменения)
    NoSnapshot,         // слепок не найден
    ObjectNotFound,     // объект не найден в БД
    Error               // ошибка при проверке
}

/// <summary>
/// Стратегия разрешения конфликта
/// </summary>
public enum ConflictStrategy
{
    A,  // импортировать свою версию, обновить слепок
    B,  // взять чужую версию из БД, сохранить свою в резерв
    C   // отмена
}

/// <summary>
/// Объект из перечня задачи
/// </summary>
public class TaskObject
{
    public string Name { get; set; } = string.Empty;
    public SqlObjectType Type { get; set; } = SqlObjectType.Procedure;
    public string Schema { get; set; } = "dbo";
    public string? SnapshotFile { get; set; }
    public string? SnapshotHash { get; set; }
    public DateTime? SnapshotTime { get; set; }
    public TaskObjectStatus Status { get; set; } = TaskObjectStatus.Pending;
    public DateTime? LastCheck { get; set; }
    public CheckResultType? LastResult { get; set; }
    public ConflictStrategy? Resolution { get; set; }
    public DateTime? ResolutionTime { get; set; }
    public string? Note { get; set; }
}

/// <summary>
/// Перечень объектов задачи
/// </summary>
public class ObjectsRegistry
{
    public string Task { get; set; } = string.Empty;
    public string TaskRoot { get; set; } = string.Empty;
    public DateTime Created { get; set; } = DateTime.Now;
    public DateTime Updated { get; set; } = DateTime.Now;
    public string Db { get; set; } = "dev_golden";
    public List<TaskObject> Objects { get; set; } = new();
}
