using System;
using System.Collections.Generic;
using System.Linq;

namespace Show_TimeFIX
{
    /// <summary>
    /// Контроль блоков-встреч по данным календаря (правило пользователя 09.10.2026):
    ///  • НАЧАЛО блока-встречи обязано совпадать с началом мероприятия в календаре;
    ///  • ДЛИТЕЛЬНОСТЬ может отличаться — встреча могла затянуться или закончиться раньше,
    ///    поэтому выход за рамки мероприятия — это ПРЕДУПРЕЖДЕНИЕ, а не запрет;
    ///  • блок, ушедший за пределы мероприятия, помечается отдельно.
    /// Блоки без привязки к календарю (CalStart не задан) не проверяются.
    /// </summary>
    public static class MeetingValidation
    {
        public static List<string> Validate(IEnumerable<TimeEntry>? rows)
        {
            var res = new List<string>();
            if (rows == null) return res;
            foreach (var r in rows)
            {
                if (r == null || !r.IsMeeting) continue;
                string what = string.IsNullOrEmpty(r.Comment) || r.Comment.Length > 28
                    ? r.Comment : r.Comment;
                string tail = string.IsNullOrEmpty(what) ? "" : $" «{Trunc(what, 28)}»";

                if (r.Start != r.CalStart)
                    res.Add($"{r.TaskKey}{tail}: начало {r.Start:HH:mm} не совпадает с календарём " +
                            $"{r.CalStart:HH:mm} — начало встречи должно совпадать");
                else if (r.End > r.CalEnd)
                    res.Add($"{r.TaskKey}{tail}: конец {r.End:HH:mm} позже конца встречи " +
                            $"{r.CalEnd:HH:mm} (встреча длилась дольше — проверьте, так ли верно)");
                else if (r.End < r.CalEnd)
                    res.Add($"{r.TaskKey}{tail}: конец {r.End:HH:mm} раньше конца встречи " +
                            $"{r.CalEnd:HH:mm} (встреча закончилась раньше — так и должно быть)");
                else if (r.Start < r.CalStart)
                    res.Add($"{r.TaskKey}{tail}: начало {r.Start:HH:mm} раньше начала встречи {r.CalStart:HH:mm}");
            }
            return res;
        }

        private static string Trunc(string s, int n)
            => string.IsNullOrEmpty(s) ? "" : (s.Length <= n ? s : s.Substring(0, n) + "…");
    }
}