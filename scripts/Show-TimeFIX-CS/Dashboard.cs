using System;
using System.IO;
using System.Text;
using System.Text.Json;

namespace Show_TimeFIX
{
    /// <summary>Строка вкладки «Дашборд» (уже списанное время).</summary>
    public class DashboardRow
    {
        public string DateText { get; set; } = "";
        public string TaskKey { get; set; } = "";
        public string StartedText { get; set; } = "";
        public double Hours { get; set; }
        public string Comment { get; set; } = "";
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
