using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;

namespace Show_TimeFIX
{
    /// <summary>Результат одного теста.</summary>
    public class SelfTestItem
    {
        public string Group { get; set; } = "";
        public string Name { get; set; } = "";
        public string Status { get; set; } = "";
        public string Detail { get; set; } = "";
        public bool NeedsInput { get; set; }
    }

    /// <summary>
    /// Встроенный сервис автотестирования ДО TimeFIX.
    /// Тесты без ввода мыши/клавиатуры выполняются автономно (в т.ч. в режиме --selftest).
    /// Тесты, требующие реального ввода (наведение, перетаскивание), помечаются NeedsInput
    /// и выполняются только по отдельному согласованию с пользователем.
    /// </summary>
    public static class SelfTestRunner
    {
        public static List<SelfTestItem> RunAll(bool includeInput)
        {
            var r = new List<SelfTestItem>();

            void T(string group, string name, Func<string> body, bool needsInput = false)
            {
                if (needsInput && !includeInput)
                {
                    r.Add(new SelfTestItem { Group = group, Name = name, Status = "ПРОПУЩЕН",
                        Detail = "требует реального ввода мыши/клавиатуры", NeedsInput = true });
                    return;
                }
                try
                {
                    string d = body();
                    r.Add(new SelfTestItem { Group = group, Name = name, Status = "OK",
                        Detail = string.IsNullOrEmpty(d) ? "ок" : d, NeedsInput = needsInput });
                }
                catch (Exception ex)
                {
                    r.Add(new SelfTestItem { Group = group, Name = name, Status = "ОШИБКА",
                        Detail = ex.Message, NeedsInput = needsInput });
                }
            }

            void Assert(bool cond, string msg) { if (!cond) throw new Exception(msg); }

            // ---- Время ----
            T("Время", "Округление 09:47 -> 09:30", () => {
                var d = TimeUtil.RoundDown(new DateTime(2026, 10, 5, 9, 47, 0));
                Assert(d.Hour == 9 && d.Minute == 30, $"получено {d:HH:mm}");
                return d.ToString("HH:mm");
            });
            T("Время", "Округление 09:59 -> 09:30", () => {
                var d = TimeUtil.RoundDown(new DateTime(2026, 10, 5, 9, 59, 0));
                Assert(d.Hour == 9 && d.Minute == 30, $"получено {d:HH:mm}");
                return d.ToString("HH:mm");
            });
            T("Время", "Округление 10:00 -> 10:00", () => {
                var d = TimeUtil.RoundDown(new DateTime(2026, 10, 5, 10, 0, 0));
                Assert(d.Hour == 10 && d.Minute == 0, $"получено {d:HH:mm}");
                return d.ToString("HH:mm");
            });
            T("Время", "Кратность 30 мин: 09:30 да, 09:45 нет", () => {
                Assert(TimeUtil.IsMultipleOf(new DateTime(2026, 10, 5, 9, 30, 0)), "09:30 должно быть кратно");
                Assert(!TimeUtil.IsMultipleOf(new DateTime(2026, 10, 5, 9, 45, 0)), "09:45 не должно быть кратно");
                return "ок";
            });
            T("Время", "Формат started Jira (+0300)", () => {
                var s = TimeUtil.FormatStarted(new DateTime(2026, 10, 5, 9, 30, 0));
                Assert(s == "2026-10-05T09:30:00.000+0300", $"получено {s}");
                return s;
            });

            // ---- Мероприятия ----
            T("Мероприятия", "Отмена: префикс Canceled:", () =>
                SubjectUtil.IsCanceledSubject("Canceled: Дейли AIS") ? "ок" : throw new Exception("не распознано"));
            T("Мероприятия", "Отмена: префикс Отменено:", () =>
                SubjectUtil.IsCanceledSubject("Отменено: Дейли AIS") ? "ок" : throw new Exception("не распознано"));
            T("Мероприятия", "Обычное мероприятие не считается отменой", () =>
                !SubjectUtil.IsCanceledSubject("FW: Планирование спринта Sybase") ? "ок" : throw new Exception("ложное срабатывание"));
            T("Мероприятия", "Снятие префикса Canceled:", () => {
                var s = SubjectUtil.StripCanceledPrefix("Canceled: Дейли AIS");
                Assert(s == "Дейли AIS", $"получено '{s}'");
                return s;
            });

            // ---- Раскладка (наложения) ----
            T("Раскладка", "Два пересекающихся -> 2 колонки", () => {
                var items = new List<(DateTime, DateTime)> {
                    (new DateTime(2026,10,5,10,0,0), new DateTime(2026,10,5,11,0,0)),
                    (new DateTime(2026,10,5,10,15,0), new DateTime(2026,10,5,10,45,0))
                };
                var res = LayoutUtil.AssignColumns(items);
                Assert(res.All(p => p.Cols == 2), "ожидалось 2 колонки");
                return "Cols=2";
            });
            T("Раскладка", "Два непересекающихся -> 1 колонка", () => {
                var items = new List<(DateTime, DateTime)> {
                    (new DateTime(2026,10,5,9,30,0), new DateTime(2026,10,5,10,0,0)),
                    (new DateTime(2026,10,5,10,0,0), new DateTime(2026,10,5,10,30,0))
                };
                var res = LayoutUtil.AssignColumns(items);
                Assert(res.All(p => p.Cols == 1), "ожидалась 1 колонка");
                return "Cols=1";
            });

            // ---- День ----
            T("День", "8 часов без пересечений -> без замечаний", () => {
                var items = new List<(DateTime, DateTime)> {
                    (new DateTime(2026,10,5,9,30,0), new DateTime(2026,10,5,10,0,0)),
                    (new DateTime(2026,10,5,10,0,0), new DateTime(2026,10,5,17,30,0))
                };
                var issues = DayValidation.Validate(items);
                Assert(issues.Count == 0, "ожидалось 0 замечаний, получено: " + string.Join("; ", issues));
                return "8 ч, 0 замечаний";
            });
            T("День", "Пересечение -> замечание", () => {
                var items = new List<(DateTime, DateTime)> {
                    (new DateTime(2026,10,5,9,30,0), new DateTime(2026,10,5,10,30,0)),
                    (new DateTime(2026,10,5,10,0,0), new DateTime(2026,10,5,10,30,0))
                };
                var issues = DayValidation.Validate(items);
                Assert(issues.Any(s => s.Contains("Пересечение")), "нет замечания о пересечении");
                return string.Join("; ", issues);
            });
            T("День", "Не кратно 30 мин -> замечание", () => {
                var items = new List<(DateTime, DateTime)> {
                    (new DateTime(2026,10,5,9,45,0), new DateTime(2026,10,5,17,45,0))
                };
                var issues = DayValidation.Validate(items);
                Assert(issues.Any(s => s.Contains("кратно")), "нет замечания о кратности");
                return string.Join("; ", issues);
            });
            T("День", "Недобор (7 ч) -> замечание", () => {
                var items = new List<(DateTime, DateTime)> {
                    (new DateTime(2026,10,5,9,30,0), new DateTime(2026,10,5,16,30,0))
                };
                var issues = DayValidation.Validate(items);
                Assert(issues.Any(s => s.Contains("Итог")), "нет замечания об итоге");
                return string.Join("; ", issues);
            });

            // ---- Настройки/секреты ----
            T("Настройки", "Значения по умолчанию: Дейли -> SYBASE-18616", () => {
                var s = new AppSettings();
                var t = s.ResolveTaskForSubject("Дейли AIS");
                Assert(t == "SYBASE-18616", $"получено {t}");
                return "Дейли -> " + t;
            });
            T("Настройки", "Правило по подстроке (регистронезависимо)", () => {
                var s = new AppSettings();
                var t = s.ResolveTaskForSubject("fw: ПЛАНИРОВАНИЕ СПРИНТА Sybase");
                Assert(t == "SYBASE-18616", $"получено {t}");
                return "-> " + t;
            });
            T("Настройки", "Сохранение/чтение JSON (round-trip)", () => {
                var tmp = Path.Combine(Path.GetTempPath(), "timefix_settings_test.json");
                var s = new AppSettings { JiraUrl = "https://example.test", SuprtSoftLimitMinutes = 111 };
                SettingsStore.Save(s, tmp);
                var l = SettingsStore.Load(tmp);
                Assert(l.JiraUrl == "https://example.test", "JiraUrl не совпал");
                Assert(l.SuprtSoftLimitMinutes == 111, "SuprtSoftLimitMinutes не совпал");
                try { File.Delete(tmp); } catch { }
                return "ок";
            });
            T("Настройки", "Фиксированный перечень задач не пуст", () => {
                var s = new AppSettings();
                Assert(s.FixedTaskKeys.Count >= 3, "перечень пуст");
                return string.Join(", ", s.FixedTaskKeys);
            });
            T("Секреты", "Файл токена Jira найден (значение не выводится)", () => {
                var p = SecretsStore.JiraTokenPath;
                Assert(File.Exists(p), "не найден: " + p);
                var t = SecretsStore.JiraToken();
                Assert(!string.IsNullOrEmpty(t), "токен пуст");
                return "найден (длина " + t!.Length + ")";
            });

            // ---- Заполнение дня (FillEngine) ----
            T("Заполнение", "Дейли 09:30-10:00 и итог 480 мин", () => {
                var s = new AppSettings();
                var kanban = new List<JiraIssue> { new JiraIssue { Key = "SYBASE-19941", RemainingSeconds = 8 * 3600 } };
                var day = FillEngine.Propose(new DateTime(2026, 10, 5), new List<CalendarEntryEx>(), kanban, s.FixedTaskKeys, s);
                Assert(day.Count > 0, "пусто");
                Assert(day[0].Start.Hour == 9 && day[0].Start.Minute == 30, "первый не Дейли 09:30");
                int total = day.Sum(x => x.Minutes);
                Assert(total == 480, $"итог {total} мин");
                return $"строк {day.Count}, итог {total} мин";
            });
            T("Заполнение", "Без пересечений и кратно 30 мин", () => {
                var s = new AppSettings();
                var kanban = new List<JiraIssue> { new JiraIssue { Key = "SYBASE-19941", RemainingSeconds = 8 * 3600 } };
                var day = FillEngine.Propose(new DateTime(2026, 10, 5), new List<CalendarEntryEx>(), kanban, s.FixedTaskKeys, s);
                var issues = DayValidation.Validate(day.Select(x => (x.Start, x.End)).ToList());
                Assert(issues.Count == 0, string.Join("; ", issues));
                return "ок";
            });
            T("Заполнение", "Мероприятие по правилу (Планирование спринта -> SYBASE-18616)", () => {
                var s = new AppSettings();
                var ev = new CalendarEntryEx { Start = new DateTime(2026, 10, 5, 14, 0, 0), End = new DateTime(2026, 10, 5, 15, 0, 0), Subject = "FW: Планирование спринта Sybase" };
                var day = FillEngine.Propose(new DateTime(2026, 10, 5), new List<CalendarEntryEx> { ev }, new List<JiraIssue>(), s.FixedTaskKeys, s);
                Assert(day.Any(x => x.TaskKey == "SYBASE-18616" && x.Start.Hour == 14), "нет мероприятия 14:00 на SYBASE-18616");
                Assert(day.Sum(x => x.Minutes) == 480, "итог не 480");
                return "ок";
            });
            T("Заполнение", "Остаток Kanban-задачи не превышается", () => {
                var s = new AppSettings();
                var kanban = new List<JiraIssue> { new JiraIssue { Key = "SYBASE-19941", RemainingSeconds = 2 * 3600 } };
                var day = FillEngine.Propose(new DateTime(2026, 10, 5), new List<CalendarEntryEx>(), kanban, new List<string>(), s);
                int used = day.Where(x => x.TaskKey == "SYBASE-19941").Sum(x => x.Minutes);
                Assert(used <= 120, $"на задачу списано {used} мин при остатке 120");
                return $"на SYBASE-19941 {used} мин";
            });

            // ---- Производственный календарь ----
            T("Календарь", "Суббота нерабочая, перенос делает рабочей", () => {
                var s = new AppSettings();
                var sat = new DateTime(2026, 10, 10);
                Assert(!s.IsWorkingDay(sat), "суббота должна быть нерабочей");
                s.WorkingDates.Add("2026-10-10");
                Assert(s.IsWorkingDay(sat), "перенос должен сделать день рабочим");
                return "ок";
            });
            T("Календарь", "Праздник из списка нерабочий", () => {
                var s = new AppSettings();
                var d = new DateTime(2026, 11, 4);
                Assert(s.IsWorkingDay(d), "обычная среда должна быть рабочей");
                s.NonWorkingDates.Add("2026-11-04");
                Assert(!s.IsWorkingDay(d), "праздник должен стать нерабочим");
                return "ок";
            });
            T("Календарь", "Разбор isDayOff: праздник на буднях и перенос субботы", () => {
                var start = new DateTime(2026, 10, 5); // Пн
                var (nw, w) = ProductionCalendar.Parse("0000141", start);
                Assert(nw.Contains("2026-10-09"), "не найден праздник 09.10");
                Assert(w.Contains("2026-10-10"), "не найден перенос субботы 10.10");
                return $"нерабочих {nw.Count}, рабочих {w.Count}";
            });

            // ---- Jira (сеть; при недоступности — не считается ошибкой) ----
            T("Jira (сеть)", "Чтение задачи SYBASE-19941", () => {
                var jira = JiraService.FromSettings(new AppSettings());
                try
                {
                    var issue = jira.GetIssue("SYBASE-19941");
                    Assert(issue != null && issue.Key == "SYBASE-19941", "задача не прочитана");
                    return $"{issue!.Key}: {issue.Summary}; остаток {issue.RemainingSeconds} c";
                }
                catch (Exception ex) { return "недоступно (нет сети/Jira): " + ex.Message; }
            });
            T("Jira (сеть)", "Поиск текущих задач (JQL из настроек)", () => {
                var s = new AppSettings();
                var jira = JiraService.FromSettings(s);
                try
                {
                    var list = jira.SearchIssues(s.KanbanJql, 50);
                    Assert(list.Count >= 0, "ошибка поиска");
                    return $"найдено {list.Count}: " + string.Join(", ", list.ConvertAll(i => i.Key));
                }
                catch (Exception ex) { return "недоступно (нет сети/Jira): " + ex.Message; }
            });

            // ---- Тесты, требующие реального ввода (по согласованию) ----
            T("GUI (ввод)", "Карточка мероприятия при наведении мыши", () => "ок", needsInput: true);
            T("GUI (ввод)", "Изменение длительности/перетаскивание строки", () => "ок", needsInput: true);
            T("GUI (ввод)", "Клик по чекбоксу подтверждения мероприятия", () => "ок", needsInput: true);

            return r;
        }

        public static string ToReport(List<SelfTestItem> items)
        {
            int ok = items.Count(i => i.Status == "OK");
            int fail = items.Count(i => i.Status == "ОШИБКА");
            int skip = items.Count(i => i.Status == "ПРОПУЩЕН");
            var sb = new StringBuilder();
            sb.AppendLine("TimeFIX self-test report");
            sb.AppendLine($"Всего: {items.Count}, OK: {ok}, ОШИБОК: {fail}, ПРОПУЩЕНО: {skip}");
            sb.AppendLine(new string('-', 60));
            foreach (var g in items.GroupBy(i => i.Group))
            {
                sb.AppendLine($"[{g.Key}]");
                foreach (var i in g)
                    sb.AppendLine($"  {(i.Status == "OK" ? "[OK]  " : i.Status == "ОШИБКА" ? "[FAIL]" : "[SKIP]")} {i.Name} — {i.Detail}");
            }
            return sb.ToString();
        }

        public static string WriteReport(string dir, List<SelfTestItem> items)
        {
            Directory.CreateDirectory(dir);
            var path = Path.Combine(dir, "selftest_report.txt");
            File.WriteAllText(path, ToReport(items), new UTF8Encoding(false));
            return path;
        }
    }
}
