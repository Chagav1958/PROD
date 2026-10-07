using System;
using System.Collections.Generic;
using System.Net.Http;

namespace Show_TimeFIX
{
    /// <summary>Производственный календарь: онлайн-источник isDayOff.ru.</summary>
    public static class ProductionCalendar
    {
        public const string ApiBase = "https://isdayoff.ru/api/getdata";

        // Коды isDayOff: 0 — рабочий; 1 — нерабочий; 2 — сокращённый рабочий;
        // 4 — рабочий (перенесённый выходной); 8 — нерабочий (перенесённый).
        public static (List<string> nonWorking, List<string> working) Parse(string digits, DateTime start)
        {
            var nw = new List<string>();
            var w = new List<string>();
            if (string.IsNullOrEmpty(digits)) return (nw, w);
            for (int i = 0; i < digits.Length; i++)
            {
                char c = digits[i];
                if (c != '0' && c != '1' && c != '2' && c != '4' && c != '8') continue;
                var d = start.AddDays(i);
                bool weekend = d.DayOfWeek == DayOfWeek.Saturday || d.DayOfWeek == DayOfWeek.Sunday;
                // В список нерабочих добавляем только исключения (праздники на буднях);
                // в список рабочих — только перенесённые рабочие выходные (субботы).
                if ((c == '1' || c == '8') && !weekend) nw.Add(d.ToString("yyyy-MM-dd"));
                else if (c == '4' && weekend) w.Add(d.ToString("yyyy-MM-dd"));
            }
            return (nw, w);
        }

        /// <summary>Загрузить календарь за год (январь–декабрь).</summary>
        public static (List<string> nonWorking, List<string> working) Fetch(int year, int timeoutSec = 25)
        {
            var url = $"{ApiBase}?date1={year}0101&date2={year}1231";
            using var http = new HttpClient { Timeout = TimeSpan.FromSeconds(timeoutSec) };
            var digits = http.GetStringAsync(url).GetAwaiter().GetResult().Trim();
            return Parse(digits, new DateTime(year, 1, 1));
        }
    }
}
