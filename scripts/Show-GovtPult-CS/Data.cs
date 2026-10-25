using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.Json;

namespace Show_GovtPult
{
    /// <summary>Карточка службы (из services-map.json).</summary>
    public class SvcCard
    {
        public string Name { get; set; } = "";
        public string Alias { get; set; } = "";
        public string Purpose { get; set; } = "";
        public List<string> Zone { get; set; } = new();
        public string? Skill { get; set; }
        public List<string> Components { get; set; } = new();
        public string Status { get; set; } = "OK";
        public string? LastReport { get; set; }
        public Dictionary<string, object> Metrics { get; set; } = new();
        public List<string> Tasks { get; set; } = new();
        public List<string> Bugs { get; set; } = new();
        public List<string> Plans { get; set; } = new();
        public List<ActionDef> Actions { get; set; } = new();
    }

    /// <summary>Действие службы (кнопка в её табе).</summary>
    public class ActionDef
    {
        public string Label { get; set; } = "";
        public string Kind { get; set; } = "cmd"; // cmd | open | app | docs | table
        public string Target { get; set; } = "";
        public string? Hint { get; set; }
    }

    /// <summary>Запись истории статусов (журнал выполнения замечания).</summary>
    public class HistoryItem
    {
        public string Ts { get; set; } = "";
        public string Status { get; set; } = "";
        public string Service { get; set; } = "";
    }

    /// <summary>Замечание пользователя с жизненным циклом.</summary>
    public class TaskItem
    {
        public int Id { get; set; }
        public string Ts { get; set; } = "";
        public string Text { get; set; } = "";
        public string Status { get; set; } = "Принято";
        public string Service { get; set; } = "";
        public List<HistoryItem> History { get; set; } = new();
        /// <summary>Факт исполнения (числа, пути, проверки). Сохраняется при перезаписи файла окном.</summary>
        public string? Fact { get; set; }
        /// <summary>Краткий результат исполнения. Сохраняется при перезаписи файла окном.</summary>
        public string? Result { get; set; }
    }

    /// <summary>JSON-опции: кириллица не экранируется.</summary>
    public static class JsonOpt
    {
        public static readonly JsonSerializerOptions O = new()
        {
            WriteIndented = true,
            PropertyNameCaseInsensitive = true,
            Encoder = System.Text.Encodings.Web.JavaScriptEncoder.UnsafeRelaxedJsonEscaping
        };
    }

    /// <summary>Журнал ДО (СТАНДАРТ2 §10): tech_journal_&lt;stamp&gt;.log, [HH:mm:ss.fff] [LEVEL] message, ротация 5.</summary>
    public static class Journal
    {
        public static string LogDir { get; set; } =
            Environment.GetEnvironmentVariable("GOVTPULT_LOG_DIR") ??
            @"C:\AIS\AI\Prod\logs\do\Show-GovtPult";
        public static bool Quiet { get; set; }

        private static string? _path;
        private static readonly object _lock = new();

        /// <summary>Путь текущего файла журнала (для автотеста: assert_log).</summary>
        public static string? CurrentPath => _path;

        public static void Log(string level, string message)
        {
            if (Quiet) return;
            try
            {
                lock (_lock)
                {
                    Directory.CreateDirectory(LogDir);
                    if (_path == null)
                    {
                        string stamp = DateTime.Now.ToString("yyyyMMdd_HHmmss");
                        _path = Path.Combine(LogDir, $"tech_journal_{stamp}.log");
                        var files = new DirectoryInfo(LogDir).GetFiles("tech_journal_*.log")
                            .OrderBy(f => f.Name).ToList();
                        for (int i = 0; i < files.Count - 4; i++)
                            try { files[i].Delete(); } catch { }
                    }
                    File.AppendAllText(_path,
                        $"[{DateTime.Now:HH:mm:ss.fff}] [{level}] {message}\r\n");
                }
            }
            catch { }
        }
    }

    /// <summary>Хранилище замечаний: активные + архив + журналы выполнения.</summary>
    public static class TaskStore
    {
        public static string Dir { get; set; } =
            Environment.GetEnvironmentVariable("GOVTPULT_TASKS_DIR") ??
            @"C:\AIS\data\govt-pult";
        public static string TasksFile => Path.Combine(Dir, "tasks.json");
        public static string ArchiveFile => Path.Combine(Dir, "archive.json");

        public static List<TaskItem> Load(string path)
        {
            try
            {
                if (!File.Exists(path)) return new List<TaskItem>();
                return JsonSerializer.Deserialize<List<TaskItem>>(
                           File.ReadAllText(path), JsonOpt.O) ?? new List<TaskItem>();
            }
            catch { return new List<TaskItem>(); }
        }

        public static void Save(string path, List<TaskItem> items)
        {
            try
            {
                Directory.CreateDirectory(Dir);
                File.WriteAllText(path, JsonSerializer.Serialize(items, JsonOpt.O));
            }
            catch { }
        }
    }

    /// <summary>Карта служб (services-map.json).</summary>
    public static class ServicesMap
    {
        public static string MapPath { get; set; } =
            Environment.GetEnvironmentVariable("GOVTPULT_MAP") ??
            @"C:\AIS\AI\Service\docs\govt\services-map.json";

        public static List<SvcCard> Load()
        {
            var doc = JsonDocument.Parse(File.ReadAllText(MapPath));
            var list = new List<SvcCard>();
            foreach (var el in doc.RootElement.GetProperty("services").EnumerateArray())
            {
                var c = JsonSerializer.Deserialize<SvcCard>(
                    el.GetRawText(), JsonOpt.O) ?? new SvcCard();
                list.Add(c);
            }
            return list;
        }
    }

    /// <summary>Пути контура недельного цикла служб (Разведка/Аналитика) и хелперов цикла.
    /// Все пути переопределяются переменными окружения (без жёсткой привязки к диску).</summary>
    public static class CyclePaths
    {
        public static string ReconDir { get; set; } = Env("GOVTPULT_RECON_DIR")
            ?? @"C:\AIS\AI\Service\docs\recon";
        public static string StateFile => Path.Combine(ReconDir, "cycle-state.json");
        public static string LogFile => Path.Combine(ReconDir, "cycle-log.jsonl");

        /// <summary>Хелперы лежат рядом с exe (копируются сборкой из исходников).</summary>
        public static string HelperClaim => Path.Combine(AppContext.BaseDirectory, "cycle_claim.py");
        public static string HelperReport => Path.Combine(AppContext.BaseDirectory, "cycle_report.py");

        private static string? Env(string name)
        {
            var v = Environment.GetEnvironmentVariable(name);
            return string.IsNullOrWhiteSpace(v) ? null : v;
        }
    }

    /// <summary>Факт недельного цикла (метка и значение).</summary>
    public class CycleFact
    {
        public string Label { get; set; } = "";
        public string Value { get; set; } = "";
    }

    /// <summary>Состояние недельного цикла одной службы (последний запуск).</summary>
    public class CycleEntry
    {
        public string Unit { get; set; } = "";
        public string Service { get; set; } = "";
        public string? LastRun { get; set; }
        public string Result { get; set; } = "";
        public List<CycleFact> Facts { get; set; } = new();
        public string? Notes { get; set; }
    }

    /// <summary>Файл состояния циклов (cycle-state.json).</summary>
    public class CycleState
    {
        public string Schema { get; set; } = "";
        public string Updated { get; set; } = "";
        public Dictionary<string, CycleEntry> Cycles { get; set; } = new();
    }

    /// <summary>Чтение состояния недельного цикла — терпимо к отсутствию файла.</summary>
    public static class CycleStore
    {
        public static CycleState Load()
        {
            try
            {
                if (!File.Exists(CyclePaths.StateFile)) return new CycleState();
                using var doc = JsonDocument.Parse(File.ReadAllText(CyclePaths.StateFile));
                var st = JsonSerializer.Deserialize<CycleState>(doc.RootElement.GetRawText(), JsonOpt.O);
                if (st == null) return new CycleState();
                if (st.Cycles == null) st.Cycles = new Dictionary<string, CycleEntry>();
                return st;
            }
            catch { return new CycleState(); }
        }

        /// <summary>Последняя строка журнала цикла по юниту (для «когда запускалась»).</summary>
        public static string? LastLogLine(string unit)
        {
            try
            {
                if (!File.Exists(CyclePaths.LogFile)) return null;
                string? found = null;
                foreach (var line in File.ReadLines(CyclePaths.LogFile))
                    if (line.IndexOf(unit, StringComparison.OrdinalIgnoreCase) >= 0)
                        found = line;
                return found;
            }
            catch { return null; }
        }
    }
}
