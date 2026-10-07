using ControlSql.Core;
using ControlSql.Models;
using System;

namespace ControlSql.Commands;

/// <summary>
/// Команда ADD - добавление объекта в перечень
/// </summary>
public class AddCommand
{
    private readonly ObjectsRegistryManager _registry;
    private readonly SnapshotManager _snapshotManager;
    private readonly DbReader _dbReader;

    public AddCommand(ObjectsRegistryManager registry, SnapshotManager snapshotManager, DbReader dbReader)
    {
        _registry = registry;
        _snapshotManager = snapshotManager;
        _dbReader = dbReader;
    }

    /// <summary>
    /// Добавить объект в перечень
    /// </summary>
    public AddResult Add(string objectName, SqlObjectType objectType, bool force = false)
    {
        var result = new AddResult { ObjectName = objectName };

        try
        {
            // Проверяем существование объекта
            if (!_dbReader.ObjectExists(objectName, objectType))
            {
                result.Success = false;
                result.Message = "Объект не найден в БД";
                return result;
            }

            // Проверяем, не существует ли уже
            var existing = _registry.GetObject(objectName);
            if (existing != null && !force)
            {
                result.Success = false;
                result.Message = $"Объект уже есть в перечне (статус: {existing.Status}). Используйте -Force для пересоздания слепка.";
                return result;
            }

            // Получаем текст из БД
            var text = _dbReader.GetObjectText(objectName, objectType);
            if (text == null)
            {
                result.Success = false;
                result.Message = "Не удалось прочитать текст объекта из БД";
                return result;
            }

            // Создаём слепок
            var snapshotInfo = _snapshotManager.CreateSnapshot(
                objectName, 
                objectType, 
                text, 
                _registry.Registry.Db);

            if (existing != null)
            {
                // Обновляем существующий
                _registry.UpdateObject(objectName, o =>
                {
                    o.Type = objectType;
                    o.SnapshotFile = snapshotInfo.FilePath;
                    o.SnapshotHash = snapshotInfo.Hash;
                    o.SnapshotTime = snapshotInfo.SnapshotTime;
                    o.Status = TaskObjectStatus.Pending;
                    o.Note = "слепок обновлён принудительно";
                });
            }
            else
            {
                // Добавляем новый
                var obj = new TaskObject
                {
                    Name = objectName,
                    Type = objectType,
                    Schema = "dbo",
                    SnapshotFile = snapshotInfo.FilePath,
                    SnapshotHash = snapshotInfo.Hash,
                    SnapshotTime = snapshotInfo.SnapshotTime,
                    Status = TaskObjectStatus.Pending,
                    Note = "добавлен командой ADD"
                };
                _registry.AddObject(obj);
            }

            _registry.Save();

            result.Success = true;
            result.SnapshotFile = snapshotInfo.FilePath;
            result.SnapshotTime = snapshotInfo.SnapshotTime;
            result.Message = $"Объект добавлен в перечень. Слепок: {snapshotInfo.FilePath}";
        }
        catch (Exception ex)
        {
            result.Success = false;
            result.Message = $"Ошибка: {ex.Message}";
        }

        return result;
    }
}

public class AddResult
{
    public string ObjectName { get; set; } = string.Empty;
    public bool Success { get; set; }
    public string? Message { get; set; }
    public string? SnapshotFile { get; set; }
    public DateTime? SnapshotTime { get; set; }
}
