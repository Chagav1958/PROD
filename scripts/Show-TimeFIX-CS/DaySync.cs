using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;

namespace Show_TimeFIX
{
    public enum SyncActionKind
    {
        Keep,    // совпадает — оставить как есть (не пересоздавать)
        Add,     // есть на экране, нет в Jira — создать
        Update,  // есть в обоих, но различаются — изменить (PUT, id сохраняется)
        Delete   // есть в Jira, нет на экране — удалить
    }

    /// <summary>Одно действие синхронизации «экран вкладки «День» ↔ worklog'и Jira».</summary>
    public class SyncAction
    {
        public SyncActionKind Kind { get; set; }
        public TimeEntry? Existing { get; set; }
        public TimeEntry? Screen { get; set; }
        public string Detail { get; set; } = "";

        public string Sign => Kind == SyncActionKind.Keep ? "=" :
                              Kind == SyncActionKind.Add ? "+" :
                              Kind == SyncActionKind.Update ? "~" : "-";

        public string Line => $"{Sign} {Detail}";
    }

    /// <summary>
    /// Diff-синхронизация дня: «то, что совпадает — оставлено, то, что не совпадает — переделано».
    /// Совпадающие записи НЕ удаляются и НЕ создаются заново — их id в Jira сохраняются.
    /// Порядок применения: сначала добавить, затем изменить, затем удалить (не теряем данные).
    /// </summary>
    public static class DaySync
    {
        /// <summary>Нормализация комментария (переводы строк/пробелы Jira могут отличаться от отправленных).</summary>
        public static string Norm(string? s) => Regex.Replace((s ?? "").Trim(), @"\s+", " ");

        /// <summary>Одна и та же минута (дата + ЧЧ:ММ), секунды игнорируются.</summary>
        public static bool SameMinute(DateTime a, DateTime b) =>
            a.Year == b.Year && a.Month == b.Month && a.Day == b.Day &&
            a.Hour == b.Hour && a.Minute == b.Minute;

        /// <summary>Полное совпадение: задача + начало + длительность + комментарий.</summary>
        public static bool ExactMatch(TimeEntry e, TimeEntry s) =>
            e.TaskKey == s.TaskKey && SameMinute(e.Start, s.Start) &&
            e.Minutes == s.Minutes && Norm(e.Comment) == Norm(s.Comment);

        public static string Desc(TimeEntry e)
        {
            var c = Norm(e.Comment);
            if (c.Length > 70) c = c.Substring(0, 70) + "…";
            return $"{e.TaskKey} {e.Start:HH:mm}-{e.End:HH:mm} {e.Minutes} мин" +
                   (string.IsNullOrEmpty(c) ? "" : $"  ·  {c}");
        }

        /// <summary>Расчёт diff. existing — записи из Jira (с WorklogId), screen — строки на экране.</summary>
        public static List<SyncAction> ComputeDiff(IEnumerable<TimeEntry> existing, IEnumerable<TimeEntry> screen)
        {
            var ex = existing.Where(x => !string.IsNullOrEmpty(x.WorklogId)).ToList();
            var sc = screen.ToList();
            var exUsed = new bool[ex.Count];
            var scUsed = new bool[sc.Count];
            var actions = new List<SyncAction>();

            // 1) Строки, пришедшие из Jira (указан WorklogId) — сопоставление по id.
            for (int i = 0; i < sc.Count; i++)
            {
                if (string.IsNullOrEmpty(sc[i].WorklogId)) continue;
                int j = ex.FindIndex(x => x.WorklogId == sc[i].WorklogId);
                if (j < 0) continue;              // записи уже нет в Jira — станет Add (п.4)
                exUsed[j] = true; scUsed[i] = true;
                actions.AddRange(Classify(ex[j], sc[i]));
            }

            // 2) Точные совпадения (задача + начало + длительность + комментарий) — оставить.
            for (int i = 0; i < sc.Count; i++)
            {
                if (scUsed[i]) continue;
                int j = FirstFree(ex, exUsed, x => ExactMatch(x, sc[i]));
                if (j < 0) continue;
                exUsed[j] = true; scUsed[i] = true;
                actions.Add(new SyncAction { Kind = SyncActionKind.Keep, Existing = ex[j], Screen = sc[i],
                    Detail = Desc(sc[i]) });
            }

            // 3) Совпали задача и начало — отличаются длительность/комментарий -> изменить.
            for (int i = 0; i < sc.Count; i++)
            {
                if (scUsed[i]) continue;
                int j = FirstFree(ex, exUsed, x => x.TaskKey == sc[i].TaskKey && SameMinute(x.Start, sc[i].Start));
                if (j < 0) continue;
                exUsed[j] = true; scUsed[i] = true;
                actions.AddRange(Classify(ex[j], sc[i]));
            }

            // 4) Остатки: в Jira есть, на экране нет — удалить; на экране есть, в Jira нет — добавить.
            for (int i = 0; i < ex.Count; i++)
                if (!exUsed[i])
                    actions.Add(new SyncAction { Kind = SyncActionKind.Delete, Existing = ex[i], Detail = Desc(ex[i]) });
            for (int i = 0; i < sc.Count; i++)
                if (!scUsed[i])
                    actions.Add(new SyncAction { Kind = SyncActionKind.Add, Screen = sc[i], Detail = Desc(sc[i]) });

            return actions;
        }

        private static int FirstFree(List<TimeEntry> ex, bool[] used, Func<TimeEntry, bool> pred)
        {
            for (int i = 0; i < ex.Count; i++) if (!used[i] && pred(ex[i])) return i;
            return -1;
        }

        private static IEnumerable<SyncAction> Classify(TimeEntry e, TimeEntry s)
        {
            // Задача поменялась -> рабочий лог относится к другому issue: удалить + создать в новом.
            if (e.TaskKey != s.TaskKey)
            {
                yield return new SyncAction { Kind = SyncActionKind.Delete, Existing = e,
                    Detail = Desc(e) + $"   (задача изменилась: {e.TaskKey} → {s.TaskKey})" };
                yield return new SyncAction { Kind = SyncActionKind.Add, Screen = s, Detail = Desc(s) };
                yield break;
            }
            if (ExactMatch(e, s))
            {
                yield return new SyncAction { Kind = SyncActionKind.Keep, Existing = e, Screen = s, Detail = Desc(s) };
                yield break;
            }
            yield return new SyncAction { Kind = SyncActionKind.Update, Existing = e, Screen = s,
                Detail = $"{Desc(e)}  →  {s.Start:HH:mm}-{s.End:HH:mm} {s.Minutes} мин" };
        }
    }
}
