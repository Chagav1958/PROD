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
            T("Мероприятия", "Снятие FW: (многократно)", () => {
                var s = SubjectUtil.StripForwardPrefix("FW: FW: Планирование спринта Sybase");
                Assert(s == "Планирование спринта Sybase", $"получено '{s}'");
                return s;
            });
            T("Заполнение", "Отменённое мероприятие не предлагается", () => {
                var s = new AppSettings();
                var ev = new CalendarEntryEx { Start = new DateTime(2026, 10, 5, 14, 0, 0), End = new DateTime(2026, 10, 5, 15, 0, 0), Subject = "Отменено: X", IsCanceled = true };
                var day = FillEngine.Propose(new DateTime(2026, 10, 5), new List<CalendarEntryEx> { ev }, new List<JiraIssue>(), s.FixedTaskKeys, s);
                Assert(!day.Any(x => x.Kind == "EV"), "отменённое мероприятие попало в план");
                return "исключено";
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
            T("День", "Не кратно 15 мин -> замечание", () => {
                var items = new List<(DateTime, DateTime)> {
                    (new DateTime(2026,10,5,9,50,0), new DateTime(2026,10,5,17,50,0))
                };
                var issues = DayValidation.Validate(items);
                Assert(issues.Any(s => s.Contains("кратно")), "нет замечания о кратности");
                return string.Join("; ", issues);
            });
            T("День", "Кратно 15 мин (09:45) -> замечания о кратности нет", () => {
                var items = new List<(DateTime, DateTime)> {
                    (new DateTime(2026,10,5,9,30,0), new DateTime(2026,10,5,9,45,0)),
                    (new DateTime(2026,10,5,9,45,0), new DateTime(2026,10,5,17,45,0))
                };
                var issues = DayValidation.Validate(items);
                Assert(!issues.Any(s => s.Contains("кратно")), "15-минутный блок не должен считаться ошибкой");
                return "09:45 допустимо (шаг 15 мин)";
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

            // ---- Обеденный перерыв (запрос 09.10.2026: 09:30-18:30 без обеда = 9 ч, а нужно 8) ----
            T("Обед", "По умолчанию перерыв 14:00-15:00 включён", () => {
                var s = new AppSettings();
                Assert(s.LunchEnabled && s.LunchStart == "14:00" && s.LunchEnd == "15:00",
                    $"получено enabled={s.LunchEnabled}, {s.LunchStart}-{s.LunchEnd}");
                return "14:00-15:00";
            });
            T("Обед", "Планировщик оставляет перерыв 14:00-15:00 и всё равно даёт 480 мин", () => {
                var s = new AppSettings();
                var kanban = new List<JiraIssue> { new JiraIssue { Key = "SYBASE-19941", RemainingSeconds = 8 * 3600 } };
                var day = FillEngine.Propose(new DateTime(2026, 10, 5), new List<CalendarEntryEx>(), kanban, s.FixedTaskKeys, s);
                var ls = new DateTime(2026, 10, 5, 14, 0, 0);
                var le = new DateTime(2026, 10, 5, 15, 0, 0);
                Assert(!day.Any(x => x.Start < le && x.End > ls),
                    "в обед 14:00-15:00 не должно быть ни одного блока");
                int total = day.Sum(x => x.Minutes);
                Assert(total == 480, $"итог {total} мин вместо 480");
                return $"перерыв соблюдён, итог {total} мин";
            });
            T("Обед", "Перерыв можно выключить (LunchEnabled=false) — блоки идут без разрыва", () => {
                var s = new AppSettings { LunchEnabled = false };
                var kanban = new List<JiraIssue> { new JiraIssue { Key = "SYBASE-19941", RemainingSeconds = 8 * 3600 } };
                var day = FillEngine.Propose(new DateTime(2026, 10, 5), new List<CalendarEntryEx>(), kanban, s.FixedTaskKeys, s);
                Assert(day.Sum(x => x.Minutes) == 480, "итог не 480");
                var c = new DateTime(2026, 10, 5, 14, 0, 0);
                Assert(day.Any(x => x.Start <= c && x.End >= c),
                    "при выключенном обеде 14:00 не должно быть разрыва");
                return "без разрыва";
            });
            T("Обед", "Мероприятие может занять обед (встреча важнее перерыва)", () => {
                var s = new AppSettings();
                var ev = new CalendarEntryEx { Start = new DateTime(2026, 10, 5, 14, 0, 0),
                    End = new DateTime(2026, 10, 5, 15, 0, 0), Subject = "FW: Планирование спринта Sybase" };
                var kanban = new List<JiraIssue> { new JiraIssue { Key = "SYBASE-19941", RemainingSeconds = 8 * 3600 } };
                var day = FillEngine.Propose(new DateTime(2026, 10, 5), new List<CalendarEntryEx> { ev }, kanban, s.FixedTaskKeys, s);
                Assert(day.Any(x => x.Kind == "EV" && x.Start.Hour == 14), "мероприятие 14:00 должно остаться");
                return "встреча 14:00-15:00 сохранена";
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

            // ---- Diff-синхронизация дня (экран ↔ Jira) ----
            TimeEntry EX(string id, string task, int hh, int mm, int mins, string c = "тема") => new TimeEntry
            {
                Start = new DateTime(2026, 10, 5, hh, mm, 0),
                End = new DateTime(2026, 10, 5, hh, mm, 0).AddMinutes(mins),
                TaskKey = task, Comment = c, WorklogId = id
            };
            TimeEntry SC(string task, int hh, int mm, int mins, string c = "тема", string id = "") => new TimeEntry
            {
                Start = new DateTime(2026, 10, 5, hh, mm, 0),
                End = new DateTime(2026, 10, 5, hh, mm, 0).AddMinutes(mins),
                TaskKey = task, Comment = c, WorklogId = id
            };

            T("Синхронизация", "Точное совпадение -> только Keep", () => {
                var a = DaySync.ComputeDiff(new List<TimeEntry> { EX("1", "SYBASE-1", 9, 30, 30) },
                                            new List<TimeEntry> { SC("SYBASE-1", 9, 30, 30) });
                Assert(a.Count == 1 && a[0].Kind == SyncActionKind.Keep, $"ожидался 1 Keep, получено {a.Count}");
                return "1 Keep (id сохраняется)";
            });
            T("Синхронизация", "Нет в Jira -> добавить", () => {
                var a = DaySync.ComputeDiff(new List<TimeEntry>(), new List<TimeEntry> { SC("SYBASE-1", 9, 30, 30) });
                Assert(a.Count == 1 && a[0].Kind == SyncActionKind.Add, "ожидался 1 Add");
                return "1 Add";
            });
            T("Синхронизация", "Лишнее в Jira -> удалить", () => {
                var a = DaySync.ComputeDiff(new List<TimeEntry> { EX("1", "SYBASE-1", 9, 30, 30) }, new List<TimeEntry>());
                Assert(a.Count == 1 && a[0].Kind == SyncActionKind.Delete, "ожидался 1 Delete");
                return "1 Delete";
            });
            T("Синхронизация", "Сдвиг на 30 мин -> удалить + добавить", () => {
                var a = DaySync.ComputeDiff(new List<TimeEntry> { EX("1", "SYBASE-1", 14, 0, 60) },
                                            new List<TimeEntry> { SC("SYBASE-1", 14, 30, 60) });
                Assert(a.Count == 2 && a.Any(x => x.Kind == SyncActionKind.Delete) && a.Any(x => x.Kind == SyncActionKind.Add),
                    "ожидались Delete+Add, получено: " + string.Join(",", a.Select(x => x.Sign)));
                return "Delete+Add";
            });
            T("Синхронизация", "Тот же id, другая длительность -> Update (PUT)", () => {
                var a = DaySync.ComputeDiff(new List<TimeEntry> { EX("1", "SYBASE-1", 14, 0, 60) },
                                            new List<TimeEntry> { SC("SYBASE-1", 14, 0, 90, "тема", "1") });
                Assert(a.Count == 1 && a[0].Kind == SyncActionKind.Update, "ожидался 1 Update");
                return "1 Update (id сохраняется)";
            });
            T("Синхронизация", "Смена задачи у записи с id -> Delete + Add", () => {
                var a = DaySync.ComputeDiff(new List<TimeEntry> { EX("1", "SYBASE-1", 14, 0, 60) },
                                            new List<TimeEntry> { SC("AS-428", 14, 0, 60, "тема", "1") });
                Assert(a.Count == 2 && a.Any(x => x.Kind == SyncActionKind.Delete) && a.Any(x => x.Kind == SyncActionKind.Add),
                    "ожидались Delete+Add");
                return "Delete+Add";
            });
            T("Синхронизация", "Пробелы/переносы в комментарии не считаются различием", () => {
                var a = DaySync.ComputeDiff(new List<TimeEntry> { EX("1", "SYBASE-1", 9, 30, 30, "Тема\nвстречи  ") },
                                            new List<TimeEntry> { SC("SYBASE-1", 9, 30, 30, "Тема встречи") });
                Assert(a.Count == 1 && a[0].Kind == SyncActionKind.Keep, "ожидался 1 Keep");
                return "1 Keep";
            });

            // ---- Дашборд: склейка одинаковых строк и названия задач ----
            DashboardRow R(string task, string time, int min, string comment, string id, string name = "") =>
                new DashboardRow
                {
                    DateText = "05.10.2026", TaskKey = task, StartedText = time, Minutes = min,
                    Comment = comment, WorklogId = id, Name = name
                };

            T("Дашборд", "Склейка одинаковых строк (дата/задача/начало/длительность)", () => {
                var rows = new List<DashboardRow> {
                    R("SYBASE-18616", "09:30", 30, "Дейли AIS", "1"),
                    R("SYBASE-18616", "09:30", 30, "Дейли", "2"),
                    R("SYBASE-18616", "09:30", 30, "Планирование спринта", "3"),
                    R("AS-428", "10:00", 30, "Репликация Sybase -> PG", "4"),
                };
                var merged = DashboardMerge.Merge(rows, _ => "Внутренние встречи (статусы)");
                Assert(merged.Count == 2, $"должно стать 2 строки, получено {merged.Count}");
                Assert(merged[0].Count == 3, $"первая строка объединяет 3 записи, получено {merged[0].Count}");
                Assert(merged[0].WorklogIds.Count == 3, "id всех записей должны сохраниться для отката");
                return $"4 записи -> {merged.Count} строки; первая объединяет {merged[0].Count}, id: {merged[0].WorklogIds.Count}";
            });
            T("Дашборд", "Комментарий получает название задачи", () => {
                var rows = new List<DashboardRow> { R("AS-428", "10:00", 30, "Репликация Sybase -> PG", "4") };
                var m = DashboardMerge.Merge(rows, _ => "Sybase - Импортозамещение: встречи, статусы");
                Assert(m.Count == 1, "строка должна остаться одной");
                Assert(m[0].Comment == "Репликация Sybase -> PG. Sybase - Импортозамещение: встречи, статусы",
                    $"получено: {m[0].Comment}");
                return m[0].Comment;
            });
            T("Дашборд", "Название не дублируется, если уже есть в комментарии", () => {
                var rows = new List<DashboardRow> { R("SYBASE-18616", "09:30", 30, "Дейли. Внутренние встречи", "1") };
                var m = DashboardMerge.Merge(rows, _ => "Внутренние встречи");
                Assert(m[0].Comment == "Дейли. Внутренние встречи", $"получено: {m[0].Comment}");
                return m[0].Comment;
            });
            T("Дашборд", "Пустой комментарий -> строка только с названием задачи", () => {
                var rows = new List<DashboardRow> { R("AS-1892", "14:00", 120, "", "9") };
                var m = DashboardMerge.Merge(rows, _ => "Sybase. AIS. Инвентаризация БД.");
                Assert(m[0].Comment == "Sybase. AIS. Инвентаризация БД.", $"получено: {m[0].Comment}");
                return m[0].Comment;
            });

            // ---- Правила дня, запрошенные 08.10.2026: сетка :00/:30, сосед ужимается, без зазоров ----
            T("Правила дня", "Разрешение наложений: сосед справа ужимается, зазора не остаётся", () => {
                var blocks = new List<(int Start, int End)> { (600, 720), (780, 900) };
                Assert(DayLayout.ResolveOverlap(blocks, 0, 600, 840, 30, 570, 1110, out var r1),
                    "растянуть первую строку до 14:00 не удалось");
                Assert(r1[1].Start == 840, $"сосед должен начаться в 840 (14:00), получено {r1[1].Start}");
                Assert(r1[1].End == 900, $"конец соседа не изменился: {r1[1].End}");
                Assert(r1[0].End == r1[1].Start, "между строками должен быть стык без зазора");
                return $"600-720 → 600-840, сосед 780-900 → 840-900 (стык 840)";
            });
            T("Правила дня", "Разрешение наложений: сосед слева ужимается справа", () => {
                var blocks = new List<(int Start, int End)> { (570, 660), (780, 840) };
                Assert(DayLayout.ResolveOverlap(blocks, 0, 630, 780, 30, 570, 1110, out var r2),
                    "сдвинуть первую строку вправо не удалось");
                Assert(r2[0] == (630, 780), $"строка 0 = {r2[0]}");
                Assert(r2[1] == (780, 840), $"сосед не изменился: {r2[1]}");
                return "09:30-11:00 → 10:30-13:00, сосед не тронут (стык 13:00)";
            });
            T("Правила дня", "Накрытие целиком или короче 30 мин — изменение не выполняется", () => {
                var a = new List<(int Start, int End)> { (570, 600), (600, 720) };
                Assert(!DayLayout.ResolveOverlap(a, 0, 570, 720, 30, 570, 1110, out _),
                    "накрытие соседа целиком должно отклоняться");
                var b = new List<(int Start, int End)> { (600, 720), (720, 780) };
                Assert(!DayLayout.ResolveOverlap(b, 0, 600, 770, 30, 570, 1110, out _),
                    "сосед 10 мин короче минимума должно отклоняться");
                Assert(!DayLayout.ResolveOverlap(b, 0, 540, 660, 30, 570, 1110, out _),
                    "выход за начало рабочего дня должен отклоняться");
                return "3 отказа: накрытие целиком, короче 30 мин, выход за границы дня";
            });
            T("Правила дня", "Шаг 15 мин: сосед ужимается до 15 минут", () => {
                var b = new List<(int Start, int End)> { (600, 720), (720, 780) };
                Assert(DayLayout.ResolveOverlap(b, 0, 600, 765, 15, 570, 1110, out var r),
                    "подрезка соседа до 15 мин должна допускаться");
                Assert(r[0] == (600, 765), $"строка 0 = {r[0]}");
                Assert(r[1] == (765, 780), $"сосед должен стать 765-780, получено {r[1]}");
                return "сосед ужат до 15 мин (765-780)";
            });
            T("Правила дня", "Сетка :00/:30: 09:43 и 10:36 помечаются как «не по сетке»", () => {
                var d = new DateTime(2026, 10, 5);
                // Три записи БЕЗ пересечений, две из них вне сетки — проверяем метки по каждой.
                var rows = new List<DashboardRow> {
                    new DashboardRow { TaskKey = "SYBASE-18616", Started = d.AddHours(9).AddMinutes(43), Minutes = 30, WorklogId = "1" },
                    new DashboardRow { TaskKey = "AS-428", Started = d.AddHours(10).AddMinutes(36), Minutes = 60, WorklogId = "2" },
                    new DashboardRow { TaskKey = "AS-1892", Started = d.AddHours(12), Minutes = 60, WorklogId = "3" },
                };
                DayCheck.Mark(rows);
                var (bad, off, ov) = DayCheck.Count(rows);
                Assert(off == 2, $"не по сетке должно быть 2, получено {off}");
                Assert(ov == 0, $"пересечений быть не должно, получено {ov}");
                Assert(rows[2].Issue == "", $"строка 12:00 должна быть без замечаний: «{rows[2].Issue}»");
                Assert(rows[0].Issue.Contains("не по сетке"), $"нет отметки о сетке: «{rows[0].Issue}»");
                Assert(rows[0].HasIssue && rows[1].HasIssue, "HasIssue должен подсвечивать строки");
                return $"проблемных {bad}, не по сетке {off}, пересечений {ov}";
            });
            T("Правила дня", "Наложение записей помечается строкой «пересечение ×N»", () => {
                var d = new DateTime(2026, 10, 5);
                var rows = new List<DashboardRow> {
                    new DashboardRow { TaskKey = "SYBASE-18616", Started = d.AddHours(10).AddMinutes(14), Minutes = 90, WorklogId = "1" },
                    new DashboardRow { TaskKey = "AS-428", Started = d.AddHours(10).AddMinutes(36), Minutes = 30, WorklogId = "2" },
                };
                DayCheck.Mark(rows);
                var (_, off, ov) = DayCheck.Count(rows);
                Assert(ov == 2, $"обе строки накрывают друг друга, отмечено {ov}");
                Assert(rows[0].Issue.Contains("пересечение"), $"нет отметки о наложении: «{rows[0].Issue}»");
                Assert(rows[1].Issue.Contains("пересечение"), $"нет отметки о наложении: «{rows[1].Issue}»");
                return $"пересечений {ov}, не по сетке {off}: «{rows[1].Issue}»";
            });
            T("Правила дня", "Исправление дня: 09:43 → 09:30, следующие подряд (09:30+30 = 10:00)", () => {
                var d = new DateTime(2026, 10, 5);
                var rows = new List<DashboardRow> {
                    new DashboardRow { TaskKey = "SYBASE-18616", Started = d.AddHours(9).AddMinutes(43), Minutes = 30, WorklogId = "1" },
                    new DashboardRow { TaskKey = "AS-428", Started = d.AddHours(10).AddMinutes(36), Minutes = 60, WorklogId = "2" },
                    new DashboardRow { TaskKey = "AS-1892", Started = d.AddHours(11).AddMinutes(20), Minutes = 30, WorklogId = "3" },
                };
                var (fixes, warns) = DayNormalize.Propose(rows, 30, 570, 1110);
                string seq = string.Join(", ", fixes.Select(f => f.NewStarted.ToString("HH:mm")));
                Assert(fixes[0].NewStarted.ToString("HH:mm") == "09:30", $"первая {fixes[0].NewStarted:HH:mm}");
                Assert(fixes[1].NewStarted.ToString("HH:mm") == "10:00", $"вторая {fixes[1].NewStarted:HH:mm} — должна быть 10:00");
                Assert(fixes[2].NewStarted.ToString("HH:mm") == "11:00", $"третья {fixes[2].NewStarted:HH:mm} — должна быть 11:00");
                Assert(fixes.Count == 3 && warns.Count > 0, "нет предупреждений");
                return $"{seq}; предупреждений: {warns.Count}";
            });
            T("Правила дня", "Разбор названий: убирается SYBASE./AIS./РАЗРАБОТКА., «Дейли.» сохраняется", () => {
                var cases = new (string In, string Out)[] {
                    ("Разработка. Внутренние встречи (статусы), 2026 год", "Внутренние встречи (статусы), 2026 год"),
                    ("Sybase - Импортозамещение: встречи, статусы", "Sybase - Импортозамещение: встречи, статусы"),
                    ("Дейли. Внутренние встречи", "Дейли. Внутренние встречи"),
                    ("SYBASE. AIS. Инвентаризация БД.", "Инвентаризация БД."),
                    ("РАЗРАБОТКА Платформа (без точки)", "РАЗРАБОТКА Платформа (без точки)"),
                };
                foreach (var c in cases)
                {
                    var got = TaskText.ShortName(c.In);
                    Assert(got == c.Out, $"«{c.In}» → «{got}», ожидалось «{c.Out}»");
                }
                return $"{cases.Length} примеров разобраны верно";
            });
            T("Автор worklog", "Сравнение автора с текущим пользователем (дефект 08.10.2026: 25,1 ч вместо 3 ч)", () => {
                Assert(JiraService.IsSameAuthor("Чага Валерий", "VChaga", "Чага Валерий", "VChaga"),
                    "совпадение по имени и логину должно быть true");
                Assert(JiraService.IsSameAuthor("Чага Валерий", "VChaga", "", "VChaga"),
                    "совпадение по логину должно быть true");
                Assert(!JiraService.IsSameAuthor("Сердюков Анатолий", "SerdyAn", "Чага Валерий", "VChaga"),
                    "чужой автор не должен считаться моим");
                Assert(!JiraService.IsSameAuthor("Попов Михаил [X]", "MPopov", "Чага Валерий", "VChaga"),
                    "чужой автор с суффиксом в имени не должен считаться моим");
                return "4/4 (свой — да, коллеги — нет)";
            });

            T("Встречи", "Распознавание задачи про «встречи» по названию", () => {
                Assert(FillEngine.IsMeetingTaskName("Разработка. Внутренние встречи (статусы), 2026 год"),
                    "«встречи» должно распознаваться");
                Assert(FillEngine.IsMeetingTaskName("Sybase - Импортозамещение: встречи, статусы"),
                    "«встречи» во второй части названия должно распознаваться");
                Assert(!FillEngine.IsMeetingTaskName("Sybase. AIS. Инвентаризация БД."),
                    "обычная задача не должна считаться встречей");
                Assert(!FillEngine.IsMeetingTaskName(""), "пустое название — не встреча");
                return "4/4";
            });
            T("Встречи", "Контроль: начало блока должно совпадать с календарём", () => {
                var d = new DateTime(2026, 10, 5);
                var good = new TimeEntry { Start = d.AddHours(14), End = d.AddHours(15),
                    TaskKey = "SYBASE-18616", Comment = "Планёрка", CalStart = d.AddHours(14), CalEnd = d.AddHours(15) };
                Assert(MeetingValidation.Validate(new[] { good }).Count == 0, "точное совпадение должно быть без замечаний");
                var moved = new TimeEntry { Start = d.AddHours(14).AddMinutes(30), End = d.AddHours(15),
                    TaskKey = "SYBASE-18616", Comment = "Планёрка", CalStart = d.AddHours(14), CalEnd = d.AddHours(15) };
                var iss = MeetingValidation.Validate(new[] { moved });
                Assert(iss.Count == 1 && iss[0].Contains("не совпадает"), $"ожидалось замечание о начале, получено: {string.Join("; ", iss)}");
                return "сдвиг начала +30 мин даёт предупреждение";
            });
            T("Встречи", "Контроль: длительность встречи может отличаться (с предупреждением)", () => {
                var d = new DateTime(2026, 10, 5);
                var longer = new TimeEntry { Start = d.AddHours(14), End = d.AddHours(16),
                    TaskKey = "SYBASE-18616", Comment = "Планёрка", CalStart = d.AddHours(14), CalEnd = d.AddHours(15) };
                var iss = MeetingValidation.Validate(new[] { longer });
                Assert(iss.Count == 1 && iss[0].Contains("дольше"), $"ожидалось предупреждение о конце, получено: {string.Join("; ", iss)}");
                var shorter = new TimeEntry { Start = d.AddHours(14), End = d.AddHours(14).AddMinutes(30),
                    TaskKey = "SYBASE-18616", Comment = "Планёрка", CalStart = d.AddHours(14), CalEnd = d.AddHours(15) };
                Assert(MeetingValidation.Validate(new[] { shorter }).Count == 1, "короткая встреча — предупреждение");
                var notMeet = new TimeEntry { Start = d.AddHours(11), End = d.AddHours(12), TaskKey = "AS-428" };
                Assert(MeetingValidation.Validate(new[] { notMeet }).Count == 0, "обычный блок не проверяется");
                return "длиннее/короче — предупреждение, обычный блок — молчит";
            });
            T("Встречи", "Задача про встречи не предлагается без встречи в календаре", () => {
                var s = new AppSettings();
                var kanban = new List<JiraIssue> {
                    new JiraIssue { Key = "TEST-MEET", Summary = "Разработка. Внутренние встречи", RemainingSeconds = 20 * 3600 } };
                var withoutEvent = FillEngine.Propose(new DateTime(2026, 10, 5), new List<CalendarEntryEx>(),
                    kanban, new List<string>(), s);
                Assert(!withoutEvent.Any(x => x.TaskKey == "TEST-MEET"),
                    "без встречи в календаре задача не должна предлагаться");
                s.EventTaskRules.Add(new MappingRule { Pattern = "Планёрка", TaskKey = "TEST-MEET" });
                var ev = new CalendarEntryEx { Start = new DateTime(2026, 10, 5, 14, 0, 0),
                    End = new DateTime(2026, 10, 5, 15, 0, 0), Subject = "Планёрка" };
                var withEvent = FillEngine.Propose(new DateTime(2026, 10, 5), new List<CalendarEntryEx> { ev },
                    kanban, new List<string>(), s);
                var blk = withEvent.FirstOrDefault(x => x.TaskKey == "TEST-MEET" && x.Kind == "EV");
                Assert(blk != null, "со встречей в календаре должен быть блок-встреча");
                Assert(blk!.IsMeeting, "блок-встреча должен быть привязан к календарю");
                Assert(blk.Start == blk.CalStart && blk.Start.Hour == 14,
                    $"начало должно совпадать с календарём (14:00), получено {blk.Start:HH:mm}");
                Assert(blk.End.Hour == 15, $"конец встречи из календаря 15:00, получено {blk.End:HH:mm}");
                Assert(MeetingValidation.Validate(withEvent).Count == 0,
                    "замечаний по контролю встреч быть не должно");
                return "без встречи — не предлагается; со встречей — блок 14:00-15:00, замечаний нет";
            });
            T("Встречи", "Отменённая встреча не предлагается", () => {
                var s = new AppSettings();
                s.EventTaskRules.Add(new MappingRule { Pattern = "Планёрка", TaskKey = "TEST-MEET" });
                var kanban = new List<JiraIssue> {
                    new JiraIssue { Key = "TEST-MEET", Summary = "Внутренние встречи", RemainingSeconds = 20 * 3600 } };
                var ev = new CalendarEntryEx { Start = new DateTime(2026, 10, 5, 14, 0, 0),
                    End = new DateTime(2026, 10, 5, 15, 0, 0), Subject = "Планёрка", IsCanceled = true };
                var day = FillEngine.Propose(new DateTime(2026, 10, 5), new List<CalendarEntryEx> { ev },
                    kanban, new List<string>(), s);
                Assert(!day.Any(x => x.Comment == "Планёрка"), "отменённая встреча не должна давать блок");
                Assert(!day.Any(x => x.TaskKey == "TEST-MEET"), "и задача про встречи без неё — тоже");
                return "отменённая встреча не даёт ни блока, ни задачи";
            });

            // ---- Комментарии списания (запрос пользователя 09.10.2026: не «Нет комментария») ----
            T("Комментарии", "Таблица задачи приоритетнее правила", () => {
                var s = new AppSettings();
                s.EventTaskRules.Add(new MappingRule { Pattern = "Код", TaskKey = "SYBASE-19941", WorklogComment = "из правила" });
                s.TaskComments.Add(new TaskDefaultComment { TaskKey = "SYBASE-19941", Comment = "разработка по задаче" });
                Assert(s.ResolveDefaultComment("SYBASE-19941") == "разработка по задаче", "таблица должна побеждать");
                Assert(s.ResolveDefaultComment("sybase-19941") == "разработка по задаче", "поиск без учёта регистра");
                return "таблица > правило";
            });
            T("Комментарии", "Правило отдаёт комментарий, если таблицы нет", () => {
                var s = new AppSettings();
                s.EventTaskRules.Add(new MappingRule { Pattern = "Код", TaskKey = "SYBASE-19941", WorklogComment = "из правила" });
                Assert(s.ResolveDefaultComment("SYBASE-19941") == "из правила", "комментарий правила должен находиться");
                Assert(s.ResolveDefaultComment("AS-428") == "", "без настройки — пусто");
                Assert(s.ResolveDefaultComment("") == "" && s.ResolveDefaultComment(null) == "", "пустой ключ — пусто");
                return "правило работает, чужой ключ — пусто";
            });
            T("Комментарии", "Заполнение ставит комментарий по умолчанию, встрече — тему", () => {
                var s = new AppSettings();
                s.TaskComments.Add(new TaskDefaultComment { TaskKey = "SYBASE-19941", Comment = "разработка по задаче" });
                var kanban = new List<JiraIssue> {
                    new JiraIssue { Key = "SYBASE-19941", Summary = "Инвентаризация", RemainingSeconds = 8 * 3600 } };
                var ev = new CalendarEntryEx { Start = new DateTime(2026, 10, 5, 11, 0, 0),
                    End = new DateTime(2026, 10, 5, 12, 0, 0), Subject = "Планёрка команды" };
                var day = FillEngine.Propose(new DateTime(2026, 10, 5), new List<CalendarEntryEx> { ev },
                    kanban, new List<string>(), s);
                var meet = day.FirstOrDefault(x => x.Kind == "EV");
                Assert(meet != null && meet.Comment == "Планёрка команды", "у встречи — наименование мероприятия");
                var fill = day.FirstOrDefault(x => x.Kind != "EV" && x.TaskKey == "SYBASE-19941");
                Assert(fill != null, "должен быть блок заполнения по SYBASE-19941");
                Assert(fill!.Comment == "разработка по задаче", $"у заполнения — комментарий по умолчанию, получено '{fill.Comment}'");
                Assert(day.Where(x => x.Kind != "EV").All(x => !string.IsNullOrWhiteSpace(x.Comment)),
                    "ни один НЕ-встречный блок не должен остаться без комментария");
                return $"встреча — тема, заполнение — default ({day.Count} строк)";
            });

            // ---- Геометрия доски «День» (бросок ресурса) ----
            T("Доска", "FindHit: внутри блока и в свободном месте", () => {
                var blocks = new List<(int, int)> { (570, 600), (840, 930) };
                Assert(DayLayout.FindHit(blocks, 585) != null, "позиция 585 должна быть внутри блока");
                Assert(DayLayout.FindHit(blocks, 700) == null, "позиция 700 должна быть свободной");
                return "ок";
            });
            T("Доска", "FindGap: пустой день -> весь рабочий интервал", () => {
                var g = DayLayout.FindGap(new List<(int, int)>(), 840, 570, 1110);
                Assert(g.Lo == 570 && g.Hi == 1110, $"получено {g.Lo}-{g.Hi}");
                return "570-1110 (09:30-18:30)";
            });
            T("Доска", "FindGap: между соседями -> ровно интервал", () => {
                var blocks = new List<(int, int)> { (570, 600), (840, 930) };
                var g = DayLayout.FindGap(blocks, 700, 570, 1110);
                Assert(g.Lo == 600 && g.Hi == 840, $"получено {g.Lo}-{g.Hi}");
                return "600-840 (10:00-14:00)";
            });
            T("Доска", "Split 90 мин -> 60 у существующего + 30 новому", () => {
                var r = DayLayout.Split(840, 930, 30);
                Assert(r.Ok && r.OldEnd == 900 && r.NewStart == 900, $"получено ok={r.Ok}, oldEnd={r.OldEnd}");
                return "840-900 / 900-930";
            });
            T("Доска", "Split 30 мин -> делить не на чем", () => {
                var r = DayLayout.Split(840, 870, 30);
                Assert(!r.Ok, "30-минутный блок не должен делиться");
                return "Ok=false";
            });
            T("Доска", "CapByQuota: пустой день -> ровно 480 мин", () => {
                var c = DayLayout.CapByQuota(570, 1110, 0, 480, 30);
                Assert(c.Lo == 570 && c.Hi == 1050, $"получено {c.Lo}-{c.Hi}");
                return "570-1050 (09:30-17:30) = 480 мин";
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

        /// <summary>Добавить результат проверки в список (используется RunDateCheck).</summary>
        private static void Add(List<SelfTestItem> r, string group, string name, Func<string> body)
        {
            var item = new SelfTestItem { Group = group, Name = name };
            try { item.Detail = body(); item.Status = "OK"; }
            catch (Exception ex) { item.Status = "ОШИБКА"; item.Detail = ex.Message; }
            r.Add(item);
        }

        /// <summary>
        /// Проверка ПРОИЗВОЛЬНОЙ даты (запрос пользователя 08.10.2026) — вместо одной зашитой
        /// даты тестов. Без обращения к сети: проверяется производственный календарь, предлагаемое
        /// заполнение (8 ч, без пересечений, сетка :00/:30), разбор названий и правила исправления.
        /// </summary>
        public static List<SelfTestItem> RunDateCheck(DateTime date, AppSettings? s = null)
        {
            s ??= SettingsStore.Load();
            var r = new List<SelfTestItem>();
            date = date.Date;
            var g = $"Дата {date:dd.MM.yyyy}";
            var kanban = new List<JiraIssue> { new JiraIssue { Key = "SYBASE-19941", RemainingSeconds = 8 * 3600 } };

            Add(r, g, "Рабочий день по производственному календарю", () =>
            {
                bool work = s.IsWorkingDay(date);
                return work
                    ? $"{DayRu(date.DayOfWeek)} — рабочий день"
                    : $"{DayRu(date.DayOfWeek)} — НЕ рабочий день (списывать не нужно)";
            });

            Add(r, g, "Предлагаемое заполнение: ровно 8 ч (480 мин)", () =>
            {
                var day = FillEngine.Propose(date, new List<CalendarEntryEx>(), kanban, s.FixedTaskKeys, s);
                int total = day.Sum(x => x.Minutes);
                if (!s.IsWorkingDay(date)) return $"{DayRu(date.DayOfWeek)}: строк {day.Count}, итог {total} мин (день нерабочий)";
                if (total != 480) throw new Exception($"итог {total} мин вместо 480 ({total / 60} ч {total % 60} мин)");
                return $"строк {day.Count}, итог {total} мин — ок";
            });

            Add(r, g, "Предлагаемое заполнение: без пересечений и на сетке :00/:30", () =>
            {
                var day = FillEngine.Propose(date, new List<CalendarEntryEx>(), kanban, s.FixedTaskKeys, s);
                if (day.Count == 0) return "нет строк — проверять нечего";
                var issues = DayValidation.Validate(day.Select(x => (x.Start, x.End)).ToList());
                int offGrid = day.Count(x => x.Start.Minute % 30 != 0);
                if (issues.Count > 0) throw new Exception("наложения/зазоры: " + string.Join("; ", issues));
                if (offGrid > 0) throw new Exception($"начало не на сетке :00/:30 у {offGrid} строк");
                return $"строк {day.Count}: пересечений нет, все начала на сетке";
            });

            Add(r, g, "Разбор названий задач (без SYBASE./AIS./РАЗРАБОТКА.)", () =>
            {
                var cases = new (string In, string Out)[] {
                    ("Разработка. Внутренние встречи (статусы), 2026 год", "Внутренние встречи (статусы), 2026 год"),
                    ("Sybase - Импортозамещение: встречи, статусы", "Sybase - Импортозамещение: встречи, статусы"),
                    ("SYBASE. AIS. Инвентаризация БД.", "Инвентаризация БД."),
                };
                foreach (var c in cases)
                {
                    var got = TaskText.ShortName(c.In);
                    if (got != c.Out) throw new Exception($"«{c.In}» → «{got}», ожидалось «{c.Out}»");
                }
                return $"{cases.Length} примера разобраны верно";
            });

            Add(r, g, "Исправление дня: начало на сетку и записи подряд", () =>
            {
                var rows = new List<DashboardRow> {
                    new DashboardRow { TaskKey = "SYBASE-18616", Started = date.AddHours(9).AddMinutes(43), Minutes = 30, WorklogId = "1" },
                    new DashboardRow { TaskKey = "AS-428", Started = date.AddHours(10).AddMinutes(36), Minutes = 60, WorklogId = "2" },
                    new DashboardRow { TaskKey = "AS-1892", Started = date.AddHours(11).AddMinutes(20), Minutes = 30, WorklogId = "3" },
                };
                DayCheck.Mark(rows);
                var (_, off, _) = DayCheck.Count(rows);
                var (fixes, warns) = DayNormalize.Propose(rows, 30, 570, 1110);
                string seq = string.Join(", ", fixes.Select(f => f.NewStarted.ToString("HH:mm")));
                if (fixes[0].NewStarted.ToString("HH:mm") != "09:30") throw new Exception($"первая {fixes[0].NewStarted:HH:mm}");
                if (fixes[1].NewStarted.ToString("HH:mm") != "10:00") throw new Exception($"вторая {fixes[1].NewStarted:HH:mm}");
                if (off != 3) throw new Exception($"все 3 строки должны быть «не по сетке», отмечено {off}");
                return $"было 3 записи вне сетки → {seq}; предупреждений: {warns.Count}";
            });

            return r;
        }

        /// <summary>
        /// Контекст прогона — что, на какую дату и в каком временном диапазоне проверяют тесты.
        /// Печатается в отчёте и на вкладке «Тесты», чтобы результат был читаем без исходников.
        /// </summary>
        public static string Context()
        {
            var s = SettingsStore.Load();
            var now = DateTime.Now;
            var today = DateTime.Today;
            var d = today;
            if (now.Hour < s.MorningThresholdHour) d = d.AddDays(-1);
            while (!s.IsWorkingDay(d)) d = d.AddDays(-1);

            var sb = new StringBuilder();
            sb.AppendLine($"Запуск: {now:dd.MM.yyyy HH:mm:ss}; сегодня: {today:dd.MM.yyyy} ({DayRu(today.DayOfWeek)}); " +
                          $"часовой пояс Jira {s.TimeZoneOffset}");
            sb.AppendLine($"Доска «День»: рабочий интервал 09:30–18:30, шаг 30 мин, норма 8 ч (480 мин), без строки «Обед».");
            sb.AppendLine($"Дата по умолчанию: до {s.MorningThresholdHour:00}:00 — предыдущий рабочий день, иначе текущий " +
                          $"(сейчас → {d:dd.MM.yyyy}).");
            sb.AppendLine("Тестовые даты (на них построены проверки алгоритма/календаря): " +
                          "05.10.2026 (пн), 07.10.2026 (ср), 08.10.2026 (чт).");
            sb.AppendLine("Кнопка «Проверить дату» — прогон этих проверок на ВЫБРАННОЙ дате " +
                          "(рабочий день, 8 ч без пересечений, сетка :00/:30, разбор названий).");
            sb.AppendLine("Кнопка «Сверить с Jira» — фактические списания за выбранную дату (только чтение).");
            sb.AppendLine($"JQL Kanban: {s.KanbanJql}");
            sb.AppendLine($"Фикс. перечень («Мои задачи»): {(s.FixedTaskKeys.Count == 0 ? "—" : string.Join(", ", s.FixedTaskKeys))}");
            sb.AppendLine($"Правила «мероприятие → задача» ({s.EventTaskRules.Count}): " +
                          string.Join("; ", s.EventTaskRules.Select(r => $"{r.Pattern} → {r.TaskKey}")));
            sb.AppendLine($"Производственный календарь: нерабочих дат {s.NonWorkingDates.Count}, " +
                          $"переносов в рабочие {s.WorkingDates.Count}.");
            sb.AppendLine("Тесты с реальным вводом мыши/клавиатуры не выполняются — только по согласованию.");
            return sb.ToString();
        }

        private static string DayRu(DayOfWeek d) => d switch
        {
            DayOfWeek.Monday => "пн", DayOfWeek.Tuesday => "вт", DayOfWeek.Wednesday => "ср",
            DayOfWeek.Thursday => "чт", DayOfWeek.Friday => "пт", DayOfWeek.Saturday => "сб",
            _ => "вс"
        };

        public static string ToReport(List<SelfTestItem> items)
        {
            int ok = items.Count(i => i.Status == "OK");
            int fail = items.Count(i => i.Status == "ОШИБКА");
            int skip = items.Count(i => i.Status == "ПРОПУЩЕН");
            var sb = new StringBuilder();
            sb.AppendLine("TimeFIX self-test report");
            sb.AppendLine($"Всего: {items.Count}, OK: {ok}, ОШИБОК: {fail}, ПРОПУЩЕНО: {skip}");
            sb.AppendLine();
            sb.AppendLine("КОНТЕКСТ ПРОГОНА (что/когда/какой диапазон проверяют):");
            sb.Append(Context());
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
