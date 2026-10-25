using System;
using System.Collections.Generic;
using System.IO;
using System.Text;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace Show_TimeFIX
{
    /// <summary>Правило сопоставления: подстрока темы мероприятия -> задача Jira.</summary>
    public class MappingRule
    {
        public string Pattern { get; set; } = "";
        public string TaskKey { get; set; } = "";
        /// <summary>
        /// Название задачи (настраиваемое пользователем: можно сокращать). Добавляется к
        /// наименованию мероприятия при отображении. Пусто — в интерфейсе подставляется
        /// название из Jira, но в настройки не записывается.
        /// </summary>
        public string TaskName { get; set; } = "";
        /// <summary>
        /// Комментарий списания по умолчанию для этой задачи (запрос пользователя 09.10.2026):
        /// пишется в журнал работ Jira, если строка НЕ является временем мероприятия.
        /// Для мероприятий в комментарий пишется наименование мероприятия.
        /// </summary>
        public string WorklogComment { get; set; } = "";
    }

    /// <summary>
    /// Комментарий списания по умолчанию для задачи (вкладка «Соответствия»,
    /// запрос пользователя 09.10.2026): пишется в журнал работ Jira при списании
    /// времени, НЕ связанного с мероприятием календаря.
    /// </summary>
    public class TaskDefaultComment
    {
        public string TaskKey { get; set; } = "";
        public string Comment { get; set; } = "";
    }

    /// <summary>Настройки сервиса (несекретные). Секреты — отдельно (SecretsStore).</summary>
    public class AppSettings
    {
        public string JiraUrl { get; set; } = "https://mytask.renins.com";
        public string KanbanJql { get; set; } =
            "assignee = currentUser() AND (project = SYBASE OR project = SUPRT) AND statusCategory != Done ORDER BY priority DESC";
        public string DailySubject { get; set; } = "Дейли";
        public string DailyTaskKey { get; set; } = "SYBASE-18616";
        public string WorkDayStart { get; set; } = "09:30";
        public string WorkDayEnd { get; set; } = "18:30";
        /// <summary>
        /// Перерыв на обед в раскладке дня: 09:30–18:30 без часа обеда — это 9 ч, а нужно 8.
        /// Обеденный интервал планировщик НЕ занимает (запрос пользователя 09.10.2026).
        /// </summary>
        public bool LunchEnabled { get; set; } = true;
        public string LunchStart { get; set; } = "14:00";
        public string LunchEnd { get; set; } = "15:00";
        public bool AskUnconfirmedEvents { get; set; } = true;
        public int SuprtSoftLimitMinutes { get; set; } = 240;
        public string DefaultMeetingTask { get; set; } = "AS-428";
        public string TimeZoneOffset { get; set; } = "+0300";
        public int MorningThresholdHour { get; set; } = 12;
        public List<MappingRule> EventTaskRules { get; set; } = new()
        {
            new MappingRule { Pattern = "Дейли", TaskKey = "SYBASE-18616" },
            new MappingRule { Pattern = "Гильдия", TaskKey = "AS-428" },
            new MappingRule { Pattern = "Импортозамещение", TaskKey = "AS-428" },
            new MappingRule { Pattern = "Репликация Sybase", TaskKey = "SYBASE-19924" },
            new MappingRule { Pattern = "Планирование спринта", TaskKey = "SYBASE-18616" },
        };
        public List<string> FixedTaskKeys { get; set; } = new() { "AS-428", "AS-1892", "SYBASE-18088" };
        public List<string> RecentTaskKeys { get; set; } = new();
        /// <summary>
        /// Комментарии списания по умолчанию по задачам (вкладка «Соответствия»).
        /// Приоритет выше, чем у <see cref="MappingRule.WorklogComment"/>.
        /// </summary>
        public List<TaskDefaultComment> TaskComments { get; set; } = new();
        /// <summary>Нерабочие даты по производственному календарю ("yyyy-MM-dd").</summary>
        public List<string> NonWorkingDates { get; set; } = new();
        /// <summary>Перенесённые рабочие дни (например, субботы), "yyyy-MM-dd".</summary>
        public List<string> WorkingDates { get; set; } = new();

        /// <summary>Рабочий ли день (производственный календарь: переносы + праздники + выходные).</summary>
        public bool IsWorkingDay(DateTime d)
        {
            var s = d.ToString("yyyy-MM-dd");
            if (WorkingDates.Contains(s)) return true;
            if (NonWorkingDates.Contains(s)) return false;
            return d.DayOfWeek != DayOfWeek.Saturday && d.DayOfWeek != DayOfWeek.Sunday;
        }

        /// <summary>Задача для мероприятия по правилам (регистронезависимо, первое совпадение).</summary>
        public string? ResolveTaskForSubject(string subject)
        {
            if (string.IsNullOrEmpty(subject)) return null;
            foreach (var r in EventTaskRules)
            {
                if (!string.IsNullOrEmpty(r.Pattern) &&
                    subject.IndexOf(r.Pattern, StringComparison.OrdinalIgnoreCase) >= 0)
                    return r.TaskKey;
            }
            return null;
        }
        /// <summary>
        /// Комментарий списания по умолчанию для задачи (запрос пользователя 09.10.2026).
        /// Порядок: таблица «Комментарии списания по задачам» (TaskComments), затем первое
        /// правило с этой задачей, где задан WorklogComment. Пусто — комментария по умолчанию нет.
        /// Для времени мероприятий используется наименование мероприятия, а не это значение.
        /// </summary>
        public string ResolveDefaultComment(string? taskKey)
        {
            if (string.IsNullOrWhiteSpace(taskKey)) return "";
            var k = taskKey.Trim();
            foreach (var t in TaskComments)
            {
                if (string.Equals((t.TaskKey ?? "").Trim(), k, StringComparison.OrdinalIgnoreCase) &&
                    !string.IsNullOrWhiteSpace(t.Comment))
                    return t.Comment.Trim();
            }
            foreach (var r in EventTaskRules)
            {
                if (string.Equals((r.TaskKey ?? "").Trim(), k, StringComparison.OrdinalIgnoreCase) &&
                    !string.IsNullOrWhiteSpace(r.WorklogComment))
                    return r.WorklogComment.Trim();
            }
            return "";
        }
    }

    /// <summary>Загрузка/сохранение настроек: config\timefix.json (UTF-8 без BOM).</summary>
    public static class SettingsStore
    {
        public static string DefaultPath =>
            Path.Combine(@"C:\AIS\AI\Prod\config", "timefix.json");

        public static AppSettings Load(string? path = null)
        {
            path ??= DefaultPath;
            try
            {
                if (File.Exists(path))
                {
                    var json = File.ReadAllText(path, Encoding.UTF8);
                    var s = JsonSerializer.Deserialize<AppSettings>(json, Options());
                    if (s != null) return s;
                }
            }
            catch { /* при ошибке — значения по умолчанию */ }
            return new AppSettings();
        }

        public static void Save(AppSettings s, string? path = null)
        {
            path ??= DefaultPath;
            Directory.CreateDirectory(Path.GetDirectoryName(path)!);
            var json = JsonSerializer.Serialize(s, Options());
            File.WriteAllText(path, json, new UTF8Encoding(false));
        }

        private static JsonSerializerOptions Options() => new()
        {
            WriteIndented = true,
            Encoder = System.Text.Encodings.Web.JavaScriptEncoder.UnsafeRelaxedJsonEscaping,
            DefaultIgnoreCondition = JsonIgnoreCondition.Never,
        };
    }

    /// <summary>Чтение секретов (вне Git). Только значения по запросу, без журналирования.</summary>
    public static class SecretsStore
    {
        public static string JiraTokenPath =>
            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.UserProfile),
                ".ais-secrets", "opencode", "jira_token.txt");

        public static string? JiraToken()
        {
            try
            {
                if (File.Exists(JiraTokenPath))
                    return File.ReadAllText(JiraTokenPath, Encoding.UTF8).Trim().Trim('\uFEFF');
            }
            catch { }
            return null;
        }
    }
}
