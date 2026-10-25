using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.Json;
using System.Text.RegularExpressions;

namespace Show_TimeFIX
{
    /// <summary>
    /// Короткие названия задач для компактных мест (запрос пользователя 08.10.2026):
    /// из названия убирается «контекст» — ведущие метки вида РАЗРАБОТКА. / SYBASE. / AIS.
    /// (с точкой). «Дейли. Внутренние встречи» и «Sybase - Импортозамещение» НЕ трогаем:
    /// там нет метки-категории, а дефис — часть названия.
    /// </summary>
    public static class TaskText
    {
        private static readonly Regex TagPrefix =
            new(@"^((?:SYBASE|AIS|РАЗРАБОТКА)\.\s*)+",
                RegexOptions.IgnoreCase | RegexOptions.Compiled);

        public static string ShortName(string? name)
        {
            if (string.IsNullOrWhiteSpace(name)) return "";
            var s = TagPrefix.Replace(name.Trim(), "").Trim();
            return s.Length > 0 ? s : name.Trim();
        }
    }

    /// <summary>Форматирование длительности в формате Jira (0,5h / 1,5h / 2h).</summary>
    public static class TimeFormat
    {
        public static string Hours(int minutes) =>
            ((double)minutes / 60).ToString("0.##", System.Globalization.CultureInfo.InvariantCulture)
                .Replace('.', ',') + "h";
    }

    /// <summary>Строка свода «что списано за день» (как «Учет времени» в System Dashboard).</summary>
    public class TaskSummaryRow
    {
        public string TaskKey { get; set; } = "";
        public string Name { get; set; } = "";
        public int Minutes { get; set; }
        public string HoursText => TimeFormat.Hours(Minutes);
        public string DurationText => Minutes >= 60
            ? (Minutes % 60 == 0 ? $"{Minutes / 60} ч" : $"{Minutes / 60} ч {Minutes % 60} мин")
            : $"{Minutes} мин";
    }

    /// <summary>Строка вкладки «Дашборд» (уже списанное время).</summary>
    public class DashboardRow
    {
        public bool Selected { get; set; }
        public string WorklogId { get; set; } = "";
        /// <summary>Все id worklog'ов этой строки (строка может объединять несколько одинаковых записей).</summary>
        public List<string> WorklogIds { get; set; } = new();
        /// <summary>Сколько исходных записей объединено в строку (1 — без склейки).</summary>
        public int Count { get; set; } = 1;
        public string CountText => Count > 1 ? $"{Count}" : "";
        public string DateText { get; set; } = "";
        public string TaskKey { get; set; } = "";
        public string StartedText { get; set; } = "";
        public DateTime Started { get; set; }
        public int Minutes { get; set; }
        /// <summary>Длительность в виде «1 ч 30 мин» (точное, без округления).</summary>
        public string DurationText => Minutes >= 60
            ? (Minutes % 60 == 0 ? $"{Minutes / 60} ч" : $"{Minutes / 60} ч {Minutes % 60} мин")
            : $"{Minutes} мин";
        /// <summary>Проверка кратности (списывать корректно: кратность 15 мин; обычно 30/60).</summary>
        public string Check => (Minutes % 15 == 0)
            ? (Minutes % 30 == 0 ? "ок" : "15 мин")
            : "не кратно 15";
        /// <summary>
        /// Замечание по строке: начало не на сетке :00/:15/:30/:45 и/или пересечение с
        /// другой записью. Непустое значение подсвечивает строку светло-красным.
        /// </summary>
        public string Issue { get; set; } = "";
        /// <summary>Есть ли замечание (привязка для подсветки строки).</summary>
        public bool HasIssue => !string.IsNullOrEmpty(Issue);
        public double Hours => Minutes / 60.0;
        public string Name { get; set; } = "";
        public string Comment { get; set; } = "";
    }

    /// <summary>
    /// Склейка одинаковых строк Дашборда/журнала и добавление названия задачи к комментарию.
    /// Правило (запрос пользователя 08.10.2026): не дублировать подряд идущие одинаковые строки
    /// (та же дата/задача/начало/длительность) и давать НАЗВАНИЕ задачи, чтобы искать было понятно,
    /// а не только по ключу. Все id worklog'ов строки сохраняются — откат удаляет их все.
    /// </summary>
    public static class DashboardMerge
    {
        public static List<DashboardRow> Merge(List<DashboardRow> rows, Func<string, string> taskNameOf)
        {
            var res = new List<DashboardRow>();
            foreach (var g in rows.GroupBy(r => new { r.DateText, r.TaskKey, r.StartedText, r.Minutes }))
            {
                var first = g.First();
                var ids = g.Select(x => x.WorklogId).Where(id => !string.IsNullOrEmpty(id)).Distinct().ToList();
                first.WorklogIds = ids;
                first.WorklogId = ids.FirstOrDefault() ?? "";
                first.Count = g.Count();

                var name = "";
                try { name = taskNameOf?.Invoke(first.TaskKey) ?? ""; } catch { name = ""; }
                if (string.IsNullOrEmpty(name))
                    name = g.Select(x => x.Name).FirstOrDefault(x => !string.IsNullOrEmpty(x)) ?? "";
                first.Name = name;

                var comments = g.Select(x => (x.Comment ?? "").Trim())
                    .Where(c => c.Length > 0).Distinct().ToList();
                var joined = string.Join("; ", comments);
                if (string.IsNullOrEmpty(name)) first.Comment = joined;
                else if (joined.Length == 0) first.Comment = name;
                else first.Comment = joined.IndexOf(name, StringComparison.OrdinalIgnoreCase) >= 0
                    ? joined
                    : joined + ". " + name;
                res.Add(first);
            }
            return res.OrderBy(r => r.DateText).ThenBy(r => r.StartedText).ToList();
        }
    }

    /// <summary>
    /// Проверки строк дня (запрос пользователя 08.10.2026): начало записи должно быть на сетке
    /// :00 / :15 / :30 / :45, записи не должны налезать друг на друга. Проблемные строки
    /// подсвечиваются светло-красным. Шаг 15 минут согласован с вкладкой «День» (09.10.2026).
    /// </summary>
    public static class DayCheck
    {
        /// <summary>Основная сетка начала — 15 минут (:00 / :15 / :30 / :45). Согласовано с шагом
        /// изменения блоков на вкладке «День» (запросы 08.10.2026 и 09.10.2026).</summary>
        public const int GridMinutes = 15;

        public static void Mark(List<DashboardRow> rows)
        {
            if (rows == null) return;
            foreach (var r in rows) r.Issue = "";
            var ordered = rows.OrderBy(r => r.Started).ThenBy(r => r.WorklogId).ToList();
            for (int i = 0; i < ordered.Count; i++)
            {
                var r = ordered[i];
                DateTime end = r.Started.AddMinutes(r.Minutes);
                var probs = new List<string>();

                if (r.Started.Minute % GridMinutes != 0)
                    probs.Add($"начало {r.Started:HH:mm} — не по сетке ({GridMinutes} мин)");

                int clash = ordered.Count(o => !ReferenceEquals(o, r) &&
                                               o.Started < end &&
                                               o.Started.AddMinutes(o.Minutes) > r.Started);
                if (clash > 0) probs.Add($"пересечение ×{clash}");

                r.Issue = string.Join("; ", probs);
            }
        }

        /// <summary>Сколько строк с замечаниями и из них сколько по сетке / по пересечениям.</summary>
        public static (int Total, int OffGrid, int Overlap) Count(List<DashboardRow> rows)
        {
            int off = rows.Count(r => r.Issue.Contains("не по сетке"));
            int ov = rows.Count(r => r.Issue.Contains("пересечение"));
            return (rows.Count(r => r.HasIssue), off, ov);
        }
    }

    /// <summary>Одно предложение исправления: перенос worklog'а на правильное начало.</summary>
    public class DayFixItem
    {
        public string TaskKey { get; set; } = "";
        public string WorklogId { get; set; } = "";
        public DateTime OldStarted { get; set; }
        public DateTime NewStarted { get; set; }
        public int Minutes { get; set; }
        public string Comment { get; set; } = "";
        public bool Changed => OldStarted != NewStarted;
    }

    /// <summary>
    /// Предложение исправления дня (запрос пользователя 08.10.2026): каждая запись начинается
    /// на сетке :00/:30, а записи укладываются ПОСЛЕДОВАТЕЛЬНО без пересечений — если мероприятие
    /// началось в 09:30 и длилось 30 минут, следующее начинается в 10:00. Длительности не меняются,
    /// меняется только начало. Первая запись приводится к сетке вниз (10:36 → 10:30).
    /// </summary>
    public static class DayNormalize
    {
        public static int SnapDown(int minutes, int grid)
            => minutes - (((minutes % grid) + grid) % grid);

        public static (List<DayFixItem> Fixes, List<string> Warnings) Propose(
            List<DashboardRow> raw, int gridMinutes, int dayStartMinutes, int dayEndMinutes)
        {
            var fixes = new List<DayFixItem>();
            var warns = new List<string>();
            if (raw == null || raw.Count == 0) { warns.Add("нет записей за день"); return (fixes, warns); }

            var ordered = raw.OrderBy(r => r.Started).ThenBy(r => r.WorklogId).ToList();
            var date = ordered[0].Started.Date;
            int cursor = Math.Max(dayStartMinutes,
                SnapDown((int)(ordered[0].Started - date).TotalMinutes, gridMinutes));

            foreach (var r in ordered)
            {
                fixes.Add(new DayFixItem
                {
                    TaskKey = r.TaskKey, WorklogId = r.WorklogId, Comment = r.Comment,
                    Minutes = r.Minutes, OldStarted = r.Started, NewStarted = date.AddMinutes(cursor)
                });
                cursor += Math.Max(15, r.Minutes);
            }

            int total = ordered.Sum(r => r.Minutes);
            int firstStart = (int)(fixes[0].NewStarted - date).TotalMinutes;
            int lastEnd = cursor;
            if (lastEnd > dayEndMinutes)
                warns.Add($"итого {Fmt(total)} — не влезает в рабочий день " +
                          $"{Fmt(dayStartMinutes)}–{Fmt(dayEndMinutes)} (перебор {Fmt(lastEnd - dayEndMinutes)})");
            int offGrid = raw.Count(r => r.Started.Minute % gridMinutes != 0);
            int overlaps = OverlapCount(ordered);
            if (offGrid > 0) warns.Add($"записей с началом не на сетке: {offGrid}");
            if (overlaps > 0) warns.Add($"записей, налезающих друг на друга: {overlaps}");
            warns.Add($"изменится начало у {fixes.Count(f => f.Changed)} из {fixes.Count} записей");
            if (firstStart > (int)(ordered[0].Started - date).TotalMinutes)
                warns.Add("первая запись сдвинута позже (граница рабочего дня)");
            return (fixes, warns);
        }

        public static string Fmt(int minutes) => $"{minutes / 60:00}:{minutes % 60:00}";

        private static int OverlapCount(List<DashboardRow> ordered)
        {
            int n = 0;
            for (int i = 0; i < ordered.Count; i++)
            {
                var r = ordered[i];
                DateTime end = r.Started.AddMinutes(r.Minutes);
                if (ordered.Any(o => !ReferenceEquals(o, r) && o.Started < end &&
                                     o.Started.AddMinutes(o.Minutes) > r.Started)) n++;
            }
            return n;
        }
    }

    /// <summary>Строка матрицы «План недели» (задача × дни).</summary>
    public class WeekRow
    {
        public string TaskKey { get; set; } = "";
        public string Summary { get; set; } = "";
        public double D0 { get; set; }
        public double D1 { get; set; }
        public double D2 { get; set; }
        public double D3 { get; set; }
        public double D4 { get; set; }
        public double D5 { get; set; }
        public double D6 { get; set; }
        public double Total => D0 + D1 + D2 + D3 + D4 + D5 + D6;
    }

    /// <summary>
    /// Журнал созданных worklog'ов (для отката тестового периода — R30).
    /// Формат: JSONL. Восстановление: удаление записей по id.
    /// </summary>
    public static class WorklogJournal
    {
        public static string Path =>
            @"C:\AIS\AI\Prod\tasks\TIMEFIX\Describe\jira_worklogs_journal.jsonl";

        public static void Append(string action, string issueKey, string worklogId,
            DateTime started, int seconds, string comment)
        {
            try
            {
                Directory.CreateDirectory(System.IO.Path.GetDirectoryName(Path)!);
                var rec = JsonSerializer.Serialize(new
                {
                    ts = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"),
                    action,
                    issue = issueKey,
                    id = worklogId,
                    started = started.ToString("yyyy-MM-dd HH:mm"),
                    seconds,
                    comment
                });
                File.AppendAllText(Path, rec + Environment.NewLine, new UTF8Encoding(false));
            }
            catch { /* журнал не должен ломать работу */ }
        }
    }
}
