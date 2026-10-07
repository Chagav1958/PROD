using ControlSql.Commands;
using ControlSql.Core;
using ControlSql.Models;

namespace ControlSql;

/// <summary>
/// ControlSql - контроль целостности SQL-объектов при импорте
/// </summary>
class Program
{
    static int Main(string[] args)
    {
        try
        {
            return Run(args);
        }
        catch (Exception ex)
        {
            Console.Error.WriteLine($"[ERROR] {ex.Message}");
            return 1;
        }
    }

    static int Run(string[] args)
    {
        if (args.Length == 0 || args[0] == "-Help" || args[0] == "--help" || args[0] == "-?")
        {
            PrintHelp();
            return 0;
        }

        var command = args[0].ToUpperInvariant();

        switch (command)
        {
            case "-INIT":
                return RunInit(args);
                
            case "-CHECK":
                return RunCheck(args);
                
            case "-ADD":
                return RunAdd(args);
                
            case "-REMOVE":
                return RunRemove(args);
                
            case "-IMPORT":
                return RunImport(args);
                
            case "-STATUS":
                return RunStatus(args);
                
            case "-SNAPSHOT":
            case "-RESNAPSHOT":
                return RunResnapshot(args);
                
            case "-HELP":
                PrintHelp();
                return 0;
                
            default:
                Console.Error.WriteLine($"Неизвестная команда: {command}");
                Console.Error.WriteLine("Используйте CONTROL_SQL -Help для справки");
                return 1;
        }
    }

    static int RunInit(string[] args)
    {
        var taskName = GetArgValue(args, "-Init") ?? GetArgValue(args, "-Task");
        var dbName = GetArgValue(args, "-DbName") ?? "dev_golden";
        var objectsStr = GetArgValue(args, "-Objects");
        var objects = objectsStr?.Split(',').Select(o => o.Trim()).ToArray();

        if (string.IsNullOrEmpty(taskName))
        {
            Console.Error.WriteLine("Не указано имя задачи: CONTROL_SQL -Init <имя_задачи>");
            return 1;
        }

        var registryPath = ObjectsRegistryManager.FindRegistryForTask(taskName);
        if (string.IsNullOrEmpty(registryPath))
        {
            Console.Error.WriteLine($"Папка задачи не найдена: {taskName}");
            return 2;
        }

        var taskRoot = Path.GetDirectoryName(registryPath) ?? "";
        var registry = new ObjectsRegistryManager(taskRoot);
        var config = ConfigLoader.Load();
        var snapshotManager = new SnapshotManager(taskRoot);
        var dbReader = new DbReader(config, dbName);

        var cmd = new InitCommand(registry, snapshotManager, dbReader);
        var result = cmd.Init(taskName, dbName, objects);
        
        InitCommand.PrintResult(result, taskRoot);
        return result.FailedCount > 0 ? 1 : 0;
    }

    static int RunCheck(string[] args)
    {
        var taskName = GetArgValue(args, "-Check") ?? GetArgValue(args, "-Task");
        var objectName = GetArgValue(args, "-Object");
        var interactive = HasArg(args, "-Interactive");

        if (string.IsNullOrEmpty(taskName))
        {
            Console.Error.WriteLine("Не указано имя задачи: CONTROL_SQL -Check <имя_задачи>");
            return 1;
        }

        var registryPath = ObjectsRegistryManager.FindRegistryForTask(taskName);
        if (string.IsNullOrEmpty(registryPath))
        {
            Console.Error.WriteLine($"Папка задачи или control_sql_objects.json не найдены. Выполните CONTROL_SQL -Init.");
            return 2;
        }

        var taskRoot = Path.GetDirectoryName(registryPath) ?? "";
        var registry = new ObjectsRegistryManager(taskRoot);
        var config = ConfigLoader.Load();
        var dbReader = new DbReader(config, registry.Registry.Db);
        var snapshotManager = new SnapshotManager(taskRoot);
        var diffEngine = new DiffEngine();

        var cmd = new CheckCommand(registry, dbReader, snapshotManager, diffEngine);
        var summary = cmd.Check(objectName, interactive);
        
        CheckCommand.PrintSummary(summary);

        if (summary.HasConflicts && interactive)
        {
            Console.WriteLine();
            Console.WriteLine("Для разрешения конфликтов используйте:");
            Console.WriteLine("  CONTROL_SQL -Import <файл> -Task <задача> -Strategy A  (импортировать нашу версию)");
            Console.WriteLine("  CONTROL_SQL -Import <файл> -Task <задача> -Strategy B  (взять чужую версию)");
            Console.WriteLine("  CONTROL_SQL -Import <файл> -Task <задача> -Strategy C  (отмена)");
        }

        return summary.HasConflicts ? 1 : 0;
    }

    static int RunAdd(string[] args)
    {
        var taskName = GetArgValue(args, "-Add") ?? GetArgValue(args, "-Task");
        var objectName = GetArgValue(args, "-Object") ?? GetNextArg(args, "-Add");
        var typeStr = GetArgValue(args, "-Type");
        var force = HasArg(args, "-Force");

        if (string.IsNullOrEmpty(taskName) || string.IsNullOrEmpty(objectName))
        {
            Console.Error.WriteLine("Не указаны параметры: CONTROL_SQL -Add <задача> <объект> -Type <тип>");
            return 1;
        }

        var objectType = ParseObjectType(typeStr);

        var registryPath = ObjectsRegistryManager.FindRegistryForTask(taskName);
        if (string.IsNullOrEmpty(registryPath))
        {
            Console.Error.WriteLine($"Папка задачи не найдена. Выполните CONTROL_SQL -Init.");
            return 2;
        }

        var taskRoot = Path.GetDirectoryName(registryPath) ?? "";
        var registry = new ObjectsRegistryManager(taskRoot);
        var config = ConfigLoader.Load();
        var snapshotManager = new SnapshotManager(taskRoot);
        var dbReader = new DbReader(config, registry.Registry.Db);

        var cmd = new AddCommand(registry, snapshotManager, dbReader);
        var result = cmd.Add(objectName, objectType, force);

        if (result.Success)
            Console.WriteLine($"✓ {result.Message}");
        else
            Console.Error.WriteLine($"✗ {result.Message}");

        return result.Success ? 0 : 1;
    }

    static int RunRemove(string[] args)
    {
        var taskName = GetArgValue(args, "-Remove") ?? GetArgValue(args, "-Task");
        var objectName = GetArgValue(args, "-Object") ?? GetNextArg(args, "-Remove");

        if (string.IsNullOrEmpty(taskName) || string.IsNullOrEmpty(objectName))
        {
            Console.Error.WriteLine("Не указаны параметры: CONTROL_SQL -Remove <задача> <объект>");
            return 1;
        }

        var registryPath = ObjectsRegistryManager.FindRegistryForTask(taskName);
        if (string.IsNullOrEmpty(registryPath))
        {
            Console.Error.WriteLine($"Папка задачи не найдена.");
            return 2;
        }

        var taskRoot = Path.GetDirectoryName(registryPath) ?? "";
        var registry = new ObjectsRegistryManager(taskRoot);

        var existing = registry.GetObject(objectName);
        if (existing == null)
        {
            Console.Error.WriteLine($"Объект '{objectName}' не найден в перечне.");
            return 1;
        }

        registry.RemoveObject(objectName);
        registry.Save();

        Console.WriteLine($"✓ Объект '{objectName}' удалён из перечня (слепок сохранён).");
        return 0;
    }

    static int RunImport(string[] args)
    {
        var filePath = GetNextArg(args, "-Import");
        var taskName = GetArgValue(args, "-Task");
        var strategyStr = GetArgValue(args, "-Strategy");

        if (string.IsNullOrEmpty(filePath))
        {
            Console.Error.WriteLine("Не указан файл: CONTROL_SQL -Import <путь_к_файлу>");
            return 1;
        }

        if (!File.Exists(filePath))
        {
            Console.Error.WriteLine($"Файл не найден: {filePath}");
            return 1;
        }

        // Определяем задачу из пути, если не указана
        if (string.IsNullOrEmpty(taskName))
        {
            taskName = FindTaskByPath(filePath);
        }

        if (string.IsNullOrEmpty(taskName))
        {
            Console.Error.WriteLine("Не указана задача. Используйте: CONTROL_SQL -Import <файл> -Task <задача>");
            return 1;
        }

        var registryPath = ObjectsRegistryManager.FindRegistryForTask(taskName);
        if (string.IsNullOrEmpty(registryPath))
        {
            Console.Error.WriteLine($"Папка задачи не найдена. Выполните CONTROL_SQL -Init.");
            return 2;
        }

        var taskRoot = Path.GetDirectoryName(registryPath) ?? "";
        var registry = new ObjectsRegistryManager(taskRoot);
        var config = ConfigLoader.Load();
        var dbReader = new DbReader(config, registry.Registry.Db);
        var snapshotManager = new SnapshotManager(taskRoot);
        var diffEngine = new DiffEngine();
        var dbWriter = new DbWriter(config, registry.Registry.Db);
        var conflictResolver = new ConflictResolver(snapshotManager, dbWriter, taskRoot);
        var checkCommand = new CheckCommand(registry, dbReader, snapshotManager, diffEngine);
        var importCommand = new ImportCommand(registry, checkCommand, conflictResolver, taskRoot);

        ConflictStrategy? strategy = null;
        if (!string.IsNullOrEmpty(strategyStr) && Enum.TryParse<ConflictStrategy>(strategyStr.ToUpperInvariant(), out var s))
            strategy = s;

        var result = importCommand.Import(filePath, strategy);

        if (result.Success)
            Console.WriteLine($"✓ {result.Message}");
        else if (result.NeedsStrategySelection)
            Console.WriteLine($"⚠ {result.Message}");
        else
            Console.Error.WriteLine($"✗ {result.Message}");

        return result.Success ? 0 : 1;
    }

    static int RunStatus(string[] args)
    {
        var taskName = GetArgValue(args, "-Status") ?? GetArgValue(args, "-Task");

        if (string.IsNullOrEmpty(taskName))
        {
            Console.Error.WriteLine("Не указано имя задачи: CONTROL_SQL -Status <имя_задачи>");
            return 1;
        }

        var registryPath = ObjectsRegistryManager.FindRegistryForTask(taskName);
        if (string.IsNullOrEmpty(registryPath))
        {
            Console.Error.WriteLine($"control_sql_objects.json не найден. Выполните CONTROL_SQL -Init.");
            return 2;
        }

        var taskRoot = Path.GetDirectoryName(registryPath) ?? "";
        var registry = new ObjectsRegistryManager(taskRoot);

        Console.WriteLine();
        Console.WriteLine($"=== STATUS: {registry.Registry.Task} ===");
        Console.WriteLine($"Папка: {registry.Registry.TaskRoot}");
        Console.WriteLine($"БД: {registry.Registry.Db}");
        Console.WriteLine($"Создан: {registry.Registry.Created:yyyy-MM-dd HH:mm}");
        Console.WriteLine($"Обновлён: {registry.Registry.Updated:yyyy-MM-dd HH:mm}");
        Console.WriteLine();
        Console.WriteLine($"{"Объект",-35} | {"Тип",-10} | {"Статус",-12} | {"Слепок",-18} | {"Примечание"}");
        Console.WriteLine(new string('-', 100));

        foreach (var obj in registry.Registry.Objects)
        {
            var statusIcon = obj.Status switch
            {
                TaskObjectStatus.Pending => "[ ] pending",
                TaskObjectStatus.Checked => "[x] checked",
                TaskObjectStatus.Conflict => "[!] conflict",
                TaskObjectStatus.Imported => "[x] imported",
                TaskObjectStatus.Removed => "[-] removed",
                _ => "[?]"
            };

            var snapshotTime = obj.SnapshotTime?.ToString("yyyy-MM-dd HH:mm") ?? "-";
            Console.WriteLine($"{obj.Name,-35} | {obj.Type,-10} | {statusIcon,-12} | {snapshotTime,-18} | {obj.Note ?? ""}");
        }

        Console.WriteLine();
        Console.WriteLine($"ИТОГО: {registry.Registry.Objects.Count} объектов в перечне");
        return 0;
    }

    static int RunResnapshot(string[] args)
    {
        var taskName = GetArgValue(args, "-Resnapshot") ?? GetArgValue(args, "-Snapshot") ?? GetArgValue(args, "-Task");
        var objectName = GetArgValue(args, "-Object");
        var force = HasArg(args, "-Force");

        if (string.IsNullOrEmpty(taskName))
        {
            Console.Error.WriteLine("Не указано имя задачи: CONTROL_SQL -Resnapshot <имя_задачи>");
            return 1;
        }

        var registryPath = ObjectsRegistryManager.FindRegistryForTask(taskName);
        if (string.IsNullOrEmpty(registryPath))
        {
            Console.Error.WriteLine($"Папка задачи не найдена.");
            return 2;
        }

        var taskRoot = Path.GetDirectoryName(registryPath) ?? "";
        var registry = new ObjectsRegistryManager(taskRoot);
        var config = ConfigLoader.Load();
        var dbReader = new DbReader(config, registry.Registry.Db);
        var snapshotManager = new SnapshotManager(taskRoot);

        var objects = string.IsNullOrEmpty(objectName)
            ? registry.GetActiveObjects()
            : registry.GetActiveObjects().Where(o => o.Name.Equals(objectName, StringComparison.OrdinalIgnoreCase));

        int count = 0;
        foreach (var obj in objects)
        {
            var text = dbReader.GetObjectText(obj.Name, obj.Type);
            if (text == null)
            {
                Console.WriteLine($"✗ {obj.Name}: не удалось прочитать из БД");
                continue;
            }

            var info = snapshotManager.CreateSnapshot(obj.Name, obj.Type, text, registry.Registry.Db);
            
            registry.UpdateObject(obj.Name, o =>
            {
                o.SnapshotFile = info.FilePath;
                o.SnapshotHash = info.Hash;
                o.SnapshotTime = info.SnapshotTime;
                o.Status = TaskObjectStatus.Pending;
            });

            Console.WriteLine($"✓ {obj.Name}: слепок обновлён ({info.SnapshotTime:HH:mm:ss})");
            count++;
        }

        registry.Save();
        Console.WriteLine($"\nОбновлено {count} слепков.");
        return 0;
    }

    static void PrintHelp()
    {
        Console.WriteLine(@"
CONTROL_SQL - Контроль целостности SQL-объектов при импорте

ИСПОЛЬЗОВАНИЕ:
  CONTROL_SQL <команда> [параметры]

КОМАНДЫ:

  -Init <задача> [-DbName <БД>] [-Objects <список>]
    Инициализация перечня объектов для задачи.
    Парсит ПЛАН_РЕАЛИЗАЦИИ.txt, создаёт слепки в Git_*.
    
    Пример:
      CONTROL_SQL -Init SYBASE-19922
      CONTROL_SQL -Init SYBASE-19922 -DbName dev_golden -Objects ""usp_report,fn_calc""

  -Check <задача> [-Object <объект>] [-Interactive]
    Проверка объектов задачи перед импортом.
    Сравнивает слепки с текущим состоянием БД.
    
    Пример:
      CONTROL_SQL -Check SYBASE-19922
      CONTROL_SQL -Check SYBASE-19922 -Object usp_report

  -Add <задача> <объект> -Type <Procedure|Function|View|Trigger> [-Force]
    Добавить объект в перечень задачи.
    
    Пример:
      CONTROL_SQL -Add SYBASE-19922 v_client_detail -Type View

  -Remove <задача> <объект>
    Удалить объект из перечня (слепок сохраняется).
    
    Пример:
      CONTROL_SQL -Remove SYBASE-19922 v_client_detail

  -Import <файл.sql> -Task <задача> [-Strategy A|B|C]
    Импорт объекта с контролем.
    При конфликте:
      A - импортировать нашу версию (затрёт чужие изменения)
      B - взять чужую версию из БД (наша в резерв)
      C - отмена
    
    Пример:
      CONTROL_SQL -Import ""Test_\...\usp_report.sql"" -Task SYBASE-19922 -Strategy A

  -Status <задача>
    Показать статус всех объектов задачи.
    
    Пример:
      CONTROL_SQL -Status SYBASE-19922

  -Resnapshot <задача> [-Object <объект>] [-Force]
    Обновить слепки объектов из текущей БД.
    
    Пример:
      CONTROL_SQL -Resnapshot SYBASE-19922
      CONTROL_SQL -Resnapshot SYBASE-19922 -Object usp_report

  -Help
    Показать эту справку.

КОДЫ ВОЗВРАТА:
  0 - успех
  1 - ошибка / есть конфликты
  2 - задача не найдена
");
    }

    static string? GetArgValue(string[] args, string argName)
    {
        int idx = Array.FindIndex(args, a => a.Equals(argName, StringComparison.OrdinalIgnoreCase));
        if (idx >= 0 && idx < args.Length - 1)
            return args[idx + 1];
        return null;
    }

    static string? GetNextArg(string[] args, string current)
    {
        int idx = Array.FindIndex(args, a => a.Equals(current, StringComparison.OrdinalIgnoreCase));
        if (idx >= 0 && idx < args.Length - 1 && !args[idx + 1].StartsWith("-"))
            return args[idx + 1];
        return null;
    }

    static bool HasArg(string[] args, string argName)
    {
        return Array.Exists(args, a => a.Equals(argName, StringComparison.OrdinalIgnoreCase));
    }

    static SqlObjectType ParseObjectType(string? typeStr)
    {
        return typeStr?.ToLowerInvariant() switch
        {
            "procedure" or "proc" => SqlObjectType.Procedure,
            "function" or "fn" => SqlObjectType.Function,
            "view" or "v" => SqlObjectType.View,
            "trigger" or "trg" => SqlObjectType.Trigger,
            _ => SqlObjectType.Procedure
        };
    }

    static string? FindTaskByPath(string filePath)
    {
        // Ищем папку задачи по пути файла
        var dir = Path.GetDirectoryName(filePath);
        while (!string.IsNullOrEmpty(dir))
        {
            var parent = Directory.GetParent(dir);
            if (parent == null) break;

            var grandParent = parent.Parent?.FullName;
            if (grandParent != null)
            {
                // Проверяем, не папка ли это с именем задачи
                var dirName = Path.GetFileName(dir);
                if (dirName.StartsWith("SYBASE-") || dirName.StartsWith("SUPRT-") || dirName.StartsWith("TASK-"))
                    return dirName;
            }

            dir = parent.FullName;
        }
        return null;
    }
}
