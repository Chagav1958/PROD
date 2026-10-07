using System;
using System.Collections.Generic;
using System.Linq;

namespace Show_TimeFIX
{
    /// <summary>Строка списания времени за день.</summary>
    public class TimeEntry
    {
        public DateTime Start { get; set; }
        public DateTime End { get; set; }
        public string TaskKey { get; set; } = "";
        public string Comment { get; set; } = "";
        public bool IsExisting { get; set; }
        public string WorklogId { get; set; } = "";
        public int Minutes => (int)(End - Start).TotalMinutes;
        public string TimeText => $"{Start:HH:mm}-{End:HH:mm}";
        public string StartText
        {
            get => Start.ToString("HH:mm");
            set { if (TryParse(value, out var ts)) Start = Start.Date + ts; }
        }
        public string EndText
        {
            get => End.ToString("HH:mm");
            set { if (TryParse(value, out var ts)) End = End.Date + ts; }
        }
        private static bool TryParse(string s, out TimeSpan ts)
        {
            ts = TimeSpan.Zero;
            if (string.IsNullOrWhiteSpace(s)) return false;
            var p = s.Split(':');
            if (p.Length == 2 && int.TryParse(p[0], out var h) && int.TryParse(p[1], out var m)
                && h >= 0 && h < 24 && m >= 0 && m < 60)
            { ts = new TimeSpan(h, m, 0); return true; }
            return false;
        }
    }

    /// <summary>
    /// Детерминированный алгоритм предложения дня (8 часов):
    /// Дейли 09:30–10:00 -> мероприятия календаря (по правилам) -> задачи Kanban (по приоритету/остатку)
    /// -> фиксированный перечень. Шаг 30 минут, без пересечений, итог ровно 480 минут.
    /// </summary>
    public static class FillEngine
    {
        public const int FullDay = 480;

        public static List<TimeEntry> Propose(DateTime date, IEnumerable<CalendarEntryEx> events,
            IList<JiraIssue> kanban, IList<string> fixedTasks, AppSettings s)
        {
            var day = date.Date;
            var workStart = day + ParseTime(s.WorkDayStart, 9, 30);
            var workEnd = day + ParseTime(s.WorkDayEnd, 18, 30);
            var entries = new List<TimeEntry>();

            // 1) Дейли
            if (!string.IsNullOrEmpty(s.DailyTaskKey))
                entries.Add(new TimeEntry
                {
                    Start = workStart, End = workStart.AddMinutes(30),
                    TaskKey = s.DailyTaskKey, Comment = s.DailySubject
                });

            // 2) Мероприятия календаря
            foreach (var e in events.OrderBy(x => x.Start))
            {
                var st = TimeUtil.RoundDown(Max(e.Start, workStart));
                var en = TimeUtil.RoundUp(Min(e.End, workEnd));
                if (en <= st) continue;
                if (entries.Any(x => Overlap(x.Start, x.End, st, en))) continue;
                var task = s.ResolveTaskForSubject(e.Subject) ?? s.DefaultMeetingTask;
                entries.Add(new TimeEntry { Start = st, End = en, TaskKey = task, Comment = e.Subject });
            }

            // 3) Кандидаты: Kanban (по остатку, возрастание) + фиксированный перечень
            var budget = new Dictionary<string, int>();
            var order = new List<string>();
            foreach (var k in kanban.Where(k => k.RemainingSeconds > 0).OrderBy(k => k.RemainingSeconds))
                if (budget.TryAdd(k.Key, (int)(k.RemainingSeconds / 60))) order.Add(k.Key);
            foreach (var k in fixedTasks)
                if (!string.IsNullOrEmpty(k) && budget.TryAdd(k, int.MaxValue)) order.Add(k);
            if (order.Count == 0 && !string.IsNullOrEmpty(s.DefaultMeetingTask))
            {
                order.Add(s.DefaultMeetingTask);
                budget[s.DefaultMeetingTask] = int.MaxValue;
            }

            // 4) Заполнение свободных слотов
            int total = entries.Sum(x => x.Minutes);
            int endMin = (int)(workEnd - day).TotalMinutes;
            int cursor = (int)(workStart - day).TotalMinutes;
            int ci = 0;
            while (total < FullDay && cursor + 30 <= endMin)
            {
                if (entries.Any(x => Overlap(x.Start, x.End, day.AddMinutes(cursor), day.AddMinutes(cursor + 30))))
                { cursor += 30; continue; }

                int block = 0;
                while (block < 120 && total + block + 30 <= FullDay && cursor + block + 30 <= endMin
                       && !entries.Any(x => Overlap(x.Start, x.End, day.AddMinutes(cursor + block), day.AddMinutes(cursor + block + 30))))
                    block += 30;
                if (block == 0) { cursor += 30; continue; }

                string? task = null;
                for (int t = 0; t < order.Count; t++)
                {
                    var k = order[(ci + t) % order.Count];
                    if (budget[k] >= 30) { task = k; ci = (ci + t + 1) % order.Count; break; }
                }
                if (task == null) break;

                entries.Add(new TimeEntry
                {
                    Start = day.AddMinutes(cursor), End = day.AddMinutes(cursor + block),
                    TaskKey = task, Comment = ""
                });
                if (budget[task] != int.MaxValue) budget[task] -= block;
                cursor += block; total += block;
            }

            return entries.OrderBy(x => x.Start).ToList();
        }

        public static TimeSpan ParseTime(string? text, int defHour, int defMinute)
        {
            if (!string.IsNullOrWhiteSpace(text))
            {
                var parts = text.Split(':');
                if (parts.Length == 2 && int.TryParse(parts[0], out var h) && int.TryParse(parts[1], out var m))
                    return new TimeSpan(h, m, 0);
            }
            return new TimeSpan(defHour, defMinute, 0);
        }

        private static bool Overlap(DateTime aStart, DateTime aEnd, DateTime bStart, DateTime bEnd)
            => aStart < bEnd && aEnd > bStart;
        private static DateTime Max(DateTime a, DateTime b) => a > b ? a : b;
        private static DateTime Min(DateTime a, DateTime b) => a < b ? a : b;
    }
}
