using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.Json;
using ControlSql.Models;

namespace ControlSql.Core;

/// <summary>
/// Управление перечнем объектов задачи (control_sql_objects.json)
/// </summary>
public class ObjectsRegistryManager
{
    private readonly string _registryPath;
    private ObjectsRegistry _registry;

    public ObjectsRegistryManager(string taskRoot)
    {
        _registryPath = Path.Combine(taskRoot, "control_sql_objects.json");
        _registry = LoadOrCreate();
    }

    public ObjectsRegistry Registry => _registry;

    private ObjectsRegistry LoadOrCreate()
    {
        if (File.Exists(_registryPath))
        {
            var json = File.ReadAllText(_registryPath);
            var options = new JsonSerializerOptions
            {
                PropertyNamingPolicy = JsonNamingPolicy.CamelCase
            };
            return JsonSerializer.Deserialize<ObjectsRegistry>(json, options) ?? new ObjectsRegistry();
        }
        return new ObjectsRegistry();
    }

    public void Save()
    {
        _registry.Updated = DateTime.Now;
        var options = new JsonSerializerOptions
        {
            PropertyNamingPolicy = JsonNamingPolicy.CamelCase,
            WriteIndented = true
        };
        var json = JsonSerializer.Serialize(_registry, options);
        File.WriteAllText(_registryPath, json);
    }

    public TaskObject? GetObject(string name)
    {
        return _registry.Objects.FirstOrDefault(o => 
            o.Name.Equals(name, StringComparison.OrdinalIgnoreCase));
    }

    public void AddObject(TaskObject obj)
    {
        var existing = GetObject(obj.Name);
        if (existing != null)
        {
            throw new InvalidOperationException($"Объект {obj.Name} уже существует в перечне");
        }
        _registry.Objects.Add(obj);
    }

    public void UpdateObject(string name, Action<TaskObject> update)
    {
        var obj = GetObject(name);
        if (obj == null)
            throw new InvalidOperationException($"Объект {name} не найден в перечне");
        update(obj);
    }

    public void RemoveObject(string name)
    {
        var obj = GetObject(name);
        if (obj != null)
        {
            obj.Status = TaskObjectStatus.Removed;
        }
    }

    public IEnumerable<TaskObject> GetActiveObjects()
    {
        return _registry.Objects.Where(o => o.Status != TaskObjectStatus.Removed);
    }

    public static string FindRegistryForTask(string taskName)
    {
        // Поиск папки задачи
        var releaseRoot = @"C:\AIS\1 Release";
        var tasksRoot = @"C:\AIS\AI\Prod\tasks";
        
        var searchRoots = new[] { releaseRoot, tasksRoot };
        
        foreach (var root in searchRoots)
        {
            if (!Directory.Exists(root))
                continue;
                
            // Ищем папку начинающуюся с имени задачи
            var dirs = Directory.GetDirectories(root, $"{taskName}*");
            foreach (var dir in dirs)
            {
                var registryPath = Path.Combine(dir, "control_sql_objects.json");
                if (File.Exists(registryPath))
                    return registryPath;
            }
        }
        
        return string.Empty;
    }
}
