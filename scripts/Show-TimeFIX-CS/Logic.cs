using System;
using System.Collections.Generic;
using System.Linq;

namespace Show_TimeFIX
{
    /// <summary>Чистые функции времени (тестируемые без GUI и без ввода).</summary>
    public static class TimeUtil
    {
        public const int DefaultStepMinutes = 30;

        public static DateTime RoundDown(DateTime dt, int step = DefaultStepMinutes)
        {
            int total = dt.Hour * 60 + dt.Minute;
            int r = total - (total % step);
            return new DateTime(dt.Year, dt.Month, dt.Day, r / 60, r % 60, 0);
        }

        public static DateTime RoundUp(DateTime dt, int step = DefaultStepMinutes)
        {
            var d = RoundDown(dt, step);
            return d == dt ? dt : d.AddMinutes(step);
        }

        public static bool IsMultipleOf(DateTime dt, int step = DefaultStepMinutes)
            => (dt.Minute % step) == 0 && dt.Second == 0;

        public static string FormatStarted(DateTime dt)
            => dt.ToString("yyyy-MM-dd'T'HH:mm:ss.fff") + "+0300";

        public static int Minutes(DateTime a, DateTime b) => (int)(b - a).TotalMinutes;
    }

    /// <summary>Классификация темы мероприятия (отмена и т.п.).</summary>
    public static class SubjectUtil
    {
        public static bool IsCanceledSubject(string? subject)
        {
            if (string.IsNullOrEmpty(subject)) return false;
            return subject.StartsWith("Canceled:", StringComparison.OrdinalIgnoreCase)
                || subject.StartsWith("Отменено:", StringComparison.OrdinalIgnoreCase);
        }

        public static string StripCanceledPrefix(string? subject)
        {
            if (string.IsNullOrEmpty(subject)) return subject ?? "";
            if (!IsCanceledSubject(subject)) return subject;
            int i = subject.IndexOf(':');
            return i >= 0 ? subject.Substring(i + 1).Trim() : subject;
        }

        /// <summary>Убирает ведущие префиксы пересылки/ответа (FW:/FWD:/RE:) — возможно многократно.</summary>
        public static string StripForwardPrefix(string? subject)
        {
            if (string.IsNullOrEmpty(subject)) return subject ?? "";
            var t = subject.Trim();
            bool changed = true;
            while (changed)
            {
                changed = false;
                foreach (var p in new[] { "fw:", "fwd:", "re:" })
                    if (t.StartsWith(p, StringComparison.OrdinalIgnoreCase))
                    { t = t.Substring(p.Length).TrimStart(); changed = true; }
            }
            return t;
        }
    }

    /// <summary>Раскладка пересекающихся интервалов «бок о бок».</summary>
    public static class LayoutUtil
    {
        public struct Placed { public int Index; public int Col; public int Cols; }

        public static List<Placed> AssignColumns(IList<(DateTime Start, DateTime End)> items)
        {
            int n = items.Count;
            var colOf = new int[n];
            var colsOf = new int[n];
            var order = Enumerable.Range(0, n).OrderBy(k => items[k].Start).ToList();
            int i = 0;
            while (i < order.Count)
            {
                var cluster = new List<int>();
                var placed = new List<int>();
                DateTime clusterEnd = items[order[i]].End;
                int maxCol = 0;
                int j = i;
                while (j < order.Count && items[order[j]].Start < clusterEnd)
                {
                    int idx = order[j];
                    var used = new HashSet<int>();
                    foreach (var p in placed)
                        if (items[p].End > items[idx].Start) used.Add(colOf[p]);
                    int col = 0;
                    while (used.Contains(col)) col++;
                    colOf[idx] = col;
                    placed.Add(idx);
                    cluster.Add(idx);
                    if (col > maxCol) maxCol = col;
                    if (items[idx].End > clusterEnd) clusterEnd = items[idx].End;
                    j++;
                }
                foreach (var idx in cluster) colsOf[idx] = maxCol + 1;
                i = j;
            }
            var res = new List<Placed>(n);
            for (int k = 0; k < n; k++)
                res.Add(new Placed { Index = k, Col = colOf[k], Cols = colsOf[k] });
            return res;
        }
    }

    /// <summary>Проверки дня (8 часов, кратность, пересечения).</summary>
    public static class DayValidation
    {
        public const int FullDayMinutes = 8 * 60;

        public static int TotalMinutes(IEnumerable<(DateTime Start, DateTime End)> entries)
            => entries.Sum(e => (int)(e.End - e.Start).TotalMinutes);

        public static List<string> Validate(IList<(DateTime Start, DateTime End)> entries,
            int expectedMinutes = FullDayMinutes, int stepMinutes = 15)
        {
            var issues = new List<string>();
            var sorted = entries.OrderBy(e => e.Start).ToList();
            for (int k = 1; k < sorted.Count; k++)
                if (sorted[k].Start < sorted[k - 1].End)
                    issues.Add($"Пересечение: {sorted[k - 1].Start:HH:mm}-{sorted[k - 1].End:HH:mm} и {sorted[k].Start:HH:mm}-{sorted[k].End:HH:mm}");
            foreach (var e in sorted)
            {
                if (e.End <= e.Start)
                    issues.Add($"Некорректная длительность: {e.Start:HH:mm}-{e.End:HH:mm}");
                else if (!TimeUtil.IsMultipleOf(e.Start, stepMinutes) || !TimeUtil.IsMultipleOf(e.End, stepMinutes))
                    issues.Add($"Не кратно {stepMinutes} мин: {e.Start:HH:mm}-{e.End:HH:mm}");
            }
            int total = TotalMinutes(sorted);
            if (total != expectedMinutes)
                issues.Add($"Итог {total} мин, ожидается {expectedMinutes} мин");
            return issues;
        }
    }
}
