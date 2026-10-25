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
        public string Kind { get; set; } = "";   // EV (мероприятие) | KB (Kanban) | FX (мой список)
        /// <summary>
        /// Начало мероприятия календаря, к которому привязан блок-встреча. Начало блока
        /// обязано совпадать с ним (правило пользователя 09.10.2026).
        /// </summary>
        public DateTime CalStart { get; set; }
        /// <summary>Конец мероприятия календаря. Длительность встречи может отличаться.</summary>
        public DateTime CalEnd { get; set; }
        /// <summary>Блок является встречей, привязанной к мероприятию календаря.</summary>
        public bool IsMeeting => CalStart != default && CalEnd > CalStart;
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

        /// <summary>
        /// Задача про «встречи» (в описании есть слово «встреч»). Такую задачу имеет смысл
        /// предлагать в день ТОЛЬКО если на этот день в календаре есть неотменённое
        /// мероприятие, которое на неё списывается (правило пользователя 09.10.2026).
        /// </summary>
        public static bool IsMeetingTaskName(string? name)
            => !string.IsNullOrWhiteSpace(name) && name.ToLowerInvariant().Contains("встреч");

        public static List<TimeEntry> Propose(DateTime date, IEnumerable<CalendarEntryEx> events,
            IList<JiraIssue> kanban, IList<string> fixedTasks, AppSettings s,
            IDictionary<string, string>? taskNames = null)
        {
            var day = date.Date;
            var workStart = day + ParseTime(s.WorkDayStart, 9, 30);
            var workEnd = day + ParseTime(s.WorkDayEnd, 18, 30);
            var entries = new List<TimeEntry>();
            var evList = events.Where(x => !x.IsCanceled).OrderBy(x => x.Start).ToList();

            // Задачи, на которые в этот день реально списываются встречи из календаря.
            var meetingTaskKeys = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            var meetingEvents = new Dictionary<string, List<CalendarEntryEx>>(StringComparer.OrdinalIgnoreCase);
            foreach (var e in evList)
            {
                var t = (s.ResolveTaskForSubject(e.Subject) ?? s.DefaultMeetingTask ?? "").Trim();
                if (t.Length == 0) continue;
                meetingTaskKeys.Add(t);
                if (!meetingEvents.TryGetValue(t, out var lst)) { lst = new List<CalendarEntryEx>(); meetingEvents[t] = lst; }
                lst.Add(e);
            }
            string NameOf(string key)
            {
                if (taskNames != null && taskNames.TryGetValue(key, out var tn) && !string.IsNullOrWhiteSpace(tn)) return tn;
                return kanban.FirstOrDefault(k => string.Equals(k.Key, key, StringComparison.OrdinalIgnoreCase))?.Summary ?? "";
            }

            // 1) Дейли
            if (!string.IsNullOrEmpty(s.DailyTaskKey))
                entries.Add(new TimeEntry
                {
                    Start = workStart, End = workStart.AddMinutes(30),
                    TaskKey = s.DailyTaskKey, Comment = s.DailySubject, Kind = "KB"
                });

            // 2) Мероприятия календаря (отменённые не предлагаем).
            //    Время берётся ИЗ КАЛЕНДАРЯ без округления: начало блока-встречи обязано
            //    совпадать с началом в календаре (правило пользователя 09.10.2026).
            foreach (var e in evList)
            {
                var st = Max(e.Start, workStart);
                var en = Min(e.End, workEnd);
                if (en <= st) continue;
                if (entries.Any(x => Overlap(x.Start, x.End, st, en))) continue;
                var task = (s.ResolveTaskForSubject(e.Subject) ?? s.DefaultMeetingTask ?? "").Trim();
                entries.Add(new TimeEntry
                {
                    Start = st, End = en, TaskKey = task, Comment = e.Subject, Kind = "EV",
                    CalStart = e.Start, CalEnd = e.End
                });
            }

            // 3) Кандидаты: Kanban (по остатку, возрастание) + фиксированный перечень.
            //    Задачи про «встречи» без встречи в календаре НЕ предлагаем.
            var budget = new Dictionary<string, int>();
            var kindOf = new Dictionary<string, string>();
            var order = new List<string>();
            foreach (var k in kanban.Where(k => k.RemainingSeconds > 0).OrderBy(k => k.RemainingSeconds))
            {
                if (IsMeetingTaskName(k.Summary) && !meetingTaskKeys.Contains(k.Key)) continue;
                if (budget.TryAdd(k.Key, (int)(k.RemainingSeconds / 60))) { order.Add(k.Key); kindOf[k.Key] = "KB"; }
            }
            foreach (var k in fixedTasks)
            {
                if (string.IsNullOrEmpty(k)) continue;
                var key = k.Trim();
                if (IsMeetingTaskName(NameOf(key)) && !meetingTaskKeys.Contains(key)) continue;
                if (budget.TryAdd(key, int.MaxValue)) { order.Add(key); kindOf[key] = "FX"; }
            }
            if (order.Count == 0 && !string.IsNullOrEmpty(s.DefaultMeetingTask))
            {
                order.Add(s.DefaultMeetingTask);
                budget[s.DefaultMeetingTask] = int.MaxValue;
                kindOf[s.DefaultMeetingTask] = "FX";
            }

            // 4) Заполнение свободных слотов. Перерыв на обед (по умолчанию 14:00–15:00) НЕ занимаем:
            //    09:30–18:30 без часа обеда — это 9 ч, а нужно 8 (запрос пользователя 09.10.2026).
            var lunchS = day + ParseTime(s.LunchStart, 14, 0);
            var lunchE = day + ParseTime(s.LunchEnd, 15, 0);
            bool lunchOn = s.LunchEnabled && lunchE > lunchS;
            bool InLunch(DateTime a, DateTime b) => lunchOn && Overlap(a, b, lunchS, lunchE);

            int total = entries.Sum(x => x.Minutes);
            int endMin = (int)(workEnd - day).TotalMinutes;
            int cursor = (int)(workStart - day).TotalMinutes;
            int ci = 0;
            while (total < FullDay && cursor + 30 <= endMin)
            {
                var slotS = day.AddMinutes(cursor);
                var slotE = slotS.AddMinutes(30);
                if (InLunch(slotS, slotE)) { cursor += 30; continue; }
                if (entries.Any(x => Overlap(x.Start, x.End, slotS, slotE)))
                { cursor += 30; continue; }

                int block = 0;
                while (block < 120 && total + block + 30 <= FullDay && cursor + block + 30 <= endMin
                       && !InLunch(day.AddMinutes(cursor + block), day.AddMinutes(cursor + block + 30))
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

                // Блок, начинающийся ровно в начале встречи, привязываем к ней — тогда
                // контроль «начало = календарь» работает и для блоков заполнения.
                DateTime calS = default, calE = default;
                if (meetingEvents.TryGetValue(task, out var mlist))
                {
                    var hit = mlist.FirstOrDefault(m => m.Start == day.AddMinutes(cursor));
                    if (hit != null) { calS = hit.Start; calE = hit.End; }
                }

                entries.Add(new TimeEntry
                {
                    Start = day.AddMinutes(cursor), End = day.AddMinutes(cursor + block),
                    TaskKey = task, Comment = s.ResolveDefaultComment(task),
                    Kind = kindOf.TryGetValue(task, out var kd) ? kd : "FX",
                    CalStart = calS, CalEnd = calE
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
