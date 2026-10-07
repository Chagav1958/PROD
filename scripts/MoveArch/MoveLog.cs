using System.Text;
using System.Text.Json;

namespace MoveArch;

/// <summary>Журнал переноса (JSONL) и опись (md / csv / json) — требования R20, R21.
/// Журнал — основа для восстановления: по нему `MoveArch --restore` возвращает
/// файлы на прежние места (R22).</summary>
public sealed class MoveLog
{
    public sealed class Entry
    {
        public string ts { get; set; } = "";
        public string run_id { get; set; } = "";
        public string bucket { get; set; } = "";
        public string project { get; set; } = "";
        public string service { get; set; } = "";
        public string source { get; set; } = "";
        public string dest { get; set; } = "";
        public long size { get; set; }
        public string created { get; set; } = "";
        public string reason { get; set; } = "";
        /// <summary>moved / skipped / error / restored</summary>
        public string result { get; set; } = "";
        public string note { get; set; } = "";
    }

    public string Path { get; }
    public string RunId { get; }
    private readonly List<Entry> _entries = new();
    private readonly object _lock = new();

    public MoveLog(string logPath, string runId)
    {
        Path = logPath;
        RunId = runId;
    }

    public IReadOnlyList<Entry> Entries
    {
        get { lock (_lock) return _entries.ToList(); }
    }

    public void Add(Entry e)
    {
        lock (_lock) _entries.Add(e);
    }

    /// <summary>Пишет журнал построчно (JSONL) — так его легко дочитать после
    /// сбоя и легко распарсить при восстановлении.</summary>
    public void Flush()
    {
        Directory.CreateDirectory(System.IO.Path.GetDirectoryName(Path)!);
        var opts = new JsonSerializerOptions { Encoder =
            System.Text.Encodings.Web.JavaScriptEncoder.UnsafeRelaxedJsonEscaping };
        using var w = new StreamWriter(Path, false, new UTF8Encoding(false));
        lock (_lock)
            foreach (var e in _entries)
                w.WriteLine(JsonSerializer.Serialize(e, opts));
    }

    /// <summary>Читает журнал (для --restore).</summary>
    public static List<Entry> Read(string path)
    {
        var list = new List<Entry>();
        if (!File.Exists(path)) return list;
        foreach (var line in File.ReadLines(path, Encoding.UTF8))
        {
            if (line.Length < 10) continue;
            try
            {
                var e = JsonSerializer.Deserialize<Entry>(line);
                if (e != null) list.Add(e);
            }
            catch { /* повреждённая строка — пропускаем */ }
        }
        return list;
    }
}

/// <summary>Опись переноса: что, откуда, куда и почему (R20).
/// Колонки ровно те, что просил пользователь: проект, сервис, перечень файлов,
/// дата создания и адрес переноса.</summary>
public static class Manifest
{
    /// <param name="onlyMovable">Только переносимые строки. Защищённых
    /// в описи десятки тысяч (на полном обходе — 560 тыс. строк), и они
    /// раздували JSON на сотни мегабайт. Полная картина защит остаётся
    /// в разделе md и в журнале переноса.</param>
    public static void Write(string outDir, string runId, string mode,
        IReadOnlyList<MoveDecision> decisions, IReadOnlyList<MoveLog.Entry> log,
        string summary, bool onlyMovable = true)
    {
        var rows = onlyMovable ? decisions.Where(d => d.Movable).ToList() : decisions.ToList();
        Directory.CreateDirectory(outDir);
        var stamp = DateTime.Now.ToString("yyyy_MM_dd__HH_mm");

        // --- md (человекочитаемый)
        var sb = new StringBuilder();
        sb.AppendLine("# Опись переноса в архив");
        sb.AppendLine();
        sb.AppendLine("**Дата:** " + DateTime.Now.ToString("dd.MM.yyyy HH:mm"));
        sb.AppendLine("**Режим:** " + mode + " (журнал: " + runId + ")");
        sb.AppendLine();
        sb.AppendLine(summary);
        sb.AppendLine();
        sb.AppendLine("## Переносимые файлы");
        sb.AppendLine();
        sb.AppendLine("| Проект | Сервис | Файл | Дата создания | Размер | Корзина | Причина | Адрес назначения |");
        sb.AppendLine("|---|---|---|---|---|---|---|---|");
        foreach (var d in decisions.Where(x => x.Movable).OrderBy(x => x.Bucket).ThenBy(x => x.Source))
            sb.AppendLine($"| {Esc(d.Project)} | {Esc(d.Service)} | {Esc(d.Name)} | "
                + $"{d.Created:dd.MM.yyyy} | {Size(d.SizeBytes)} | {d.Bucket} | {Esc(d.Reason)} | `{Esc(d.Destination)}` |");
        sb.AppendLine();
        sb.AppendLine("## Защищённые файлы (не переносятся)");
        sb.AppendLine();
        sb.AppendLine("| Файл | Причина защиты |");
        sb.AppendLine("|---|---|");
        foreach (var g in decisions.Where(x => !x.Movable)
                     .GroupBy(x => x.ProtectedReason)
                     .OrderByDescending(g => g.Count()))
            sb.AppendLine($"| {g.Count()} шт. | {Esc(g.Key)} |");
        sb.AppendLine();
        if (log.Count > 0)
        {
            sb.AppendLine("## Журнал переноса (выборка)");
            sb.AppendLine();
            sb.AppendLine("| Время | Корзина | Результат | Откуда | Куда |");
            sb.AppendLine("|---|---|---|---|---|");
            foreach (var e in log.Take(200))
                sb.AppendLine($"| {Esc(e.ts)} | {e.bucket} | {e.result} | `{Esc(e.source)}` | `{Esc(e.dest)}` |");
            if (log.Count > 200) sb.AppendLine($"| … | | | всего записей: {log.Count} | |");
        }
        File.WriteAllText(Path.Combine(outDir, $"move-archive_{stamp}.md"), sb.ToString(),
            new UTF8Encoding(true));

        // --- csv
        var csv = new StringBuilder();
        csv.AppendLine("Проект;Сервис;Файл;Путь исходный;Дата создания;Размер байт;Корзина;Причина;Адрес назначения;Результат");
        foreach (var d in rows.OrderBy(x => x.Bucket).ThenBy(x => x.Source))
        {
            var res = log.FirstOrDefault(e => string.Equals(e.source, d.Source, StringComparison.OrdinalIgnoreCase));
            csv.AppendLine(string.Join(";",
                Csv(d.Project), Csv(d.Service), Csv(d.Name), Csv(d.Source),
                d.Created.ToString("yyyy-MM-dd"), d.SizeBytes.ToString(),
                Csv(d.Movable ? d.Bucket : "НЕ ПЕРЕНОСИТЬ"),
                Csv(d.Movable ? d.Reason : d.ProtectedReason),
                Csv(d.Destination),
                Csv(res?.result ?? "—")));
        }
        File.WriteAllText(Path.Combine(outDir, $"move-archive_{stamp}.csv"), csv.ToString(),
            new UTF8Encoding(true));

        // --- json
        var payload = new
        {
            run_id = runId,
            mode,
            created_at = DateTime.Now.ToString("o"),
            summary,
            item_count = rows.Count,
            total_files_considered = decisions.Count,
            items = rows.Select(d => new Dictionary<string, object>
            {
                ["project"] = Safe(d.Project),
                ["service"] = Safe(d.Service),
                ["file"] = d.Name,
                ["source"] = d.Source,
                ["created_at"] = d.Created.ToString("o"),
                ["modified_at"] = d.Modified.ToString("o"),
                ["size_bytes"] = d.SizeBytes,
                ["bucket"] = d.Movable ? d.Bucket : "",
                ["reason"] = d.Movable ? d.Reason : d.ProtectedReason,
                ["destination"] = d.Destination,
                ["movable"] = d.Movable
            }),
            log
        };
        File.WriteAllText(Path.Combine(outDir, $"move-archive_{stamp}.json"),
            JsonSerializer.Serialize(payload,
                new JsonSerializerOptions { WriteIndented = true, Encoder =
                    System.Text.Encodings.Web.JavaScriptEncoder.UnsafeRelaxedJsonEscaping }),
            new UTF8Encoding(false));
    }

    private static string Safe(string s) => s ?? "";
    private static string Csv(string s) => "\"" + (s ?? "").Replace("\"", "\"\"") + "\"";
    private static string Esc(string s) => (s ?? "").Replace("|", "\\|");
    private static string Size(long b) =>
        b >= 1024 * 1024 * 1024 ? $"{(double)b / 1073741824:0.0} ГБ"
        : b >= 1024 * 1024 ? $"{(double)b / 1048576:0.0} МБ"
        : b >= 1024 ? $"{(double)b / 1024:0.0} КБ" : $"{b} Б";
}
