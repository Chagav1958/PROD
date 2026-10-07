using System;
using System.Linq;
using System.Windows;

namespace Show_TimeFIX
{
    public partial class App : Application
    {
        protected override void OnStartup(StartupEventArgs e)
        {
            // Режим автотестов: без GUI и без ввода мыши/клавиатуры.
            // Запуск: Show-TimeFIX.exe --selftest  (отчёт: selftest_report.txt рядом с exe,
            // код возврата 0 — все тесты пройдены, 1 — есть ошибки).
            if (e.Args.Any(a => string.Equals(a, "--selftest", StringComparison.OrdinalIgnoreCase)))
            {
                var items = SelfTestRunner.RunAll(includeInput: false);
                SelfTestRunner.WriteReport(AppContext.BaseDirectory, items);
                int fail = items.Count(i => i.Status == "ОШИБКА");
                Shutdown(fail == 0 ? 0 : 1);
                return;
            }

            // Создать/перезаписать config\timefix.json значениями по умолчанию.
            if (e.Args.Any(a => string.Equals(a, "--init-settings", StringComparison.OrdinalIgnoreCase)))
            {
                SettingsStore.Save(SettingsStore.Load());
                Shutdown(0);
                return;
            }

            // Загрузить производственный календарь (isDayOff.ru) за текущий год и сохранить.
            if (e.Args.Any(a => string.Equals(a, "--load-calendar", StringComparison.OrdinalIgnoreCase)))
            {
                var res = System.IO.Path.Combine(AppContext.BaseDirectory, "calendar_load.txt");
                try
                {
                    int year = DateTime.Today.Year;
                    var s = SettingsStore.Load();
                    var (nw, w) = ProductionCalendar.Fetch(year);
                    foreach (var d in nw) if (!s.NonWorkingDates.Contains(d)) s.NonWorkingDates.Add(d);
                    foreach (var d in w) if (!s.WorkingDates.Contains(d)) s.WorkingDates.Add(d);
                    s.NonWorkingDates.Sort(); s.WorkingDates.Sort();
                    SettingsStore.Save(s);
                    System.IO.File.WriteAllText(res, $"year={year}; nonWorking={nw.Count}; working={w.Count}", System.Text.Encoding.UTF8);
                    Shutdown(0);
                }
                catch (Exception ex)
                {
                    System.IO.File.WriteAllText(res, "ERR: " + ex.Message, System.Text.Encoding.UTF8);
                    Shutdown(2);
                }
                return;
            }

            // Проверка разметки/инициализации ДО без показа окна и без ввода (ловит ошибки XAML).
            if (e.Args.Any(a => string.Equals(a, "--uicheck", StringComparison.OrdinalIgnoreCase)))
            {
                try
                {
                    Show_TimeFIX.MainWindow.UiCheckMode = true;
                    var w = new Show_TimeFIX.MainWindow();
                    w.Close();
                    System.IO.File.WriteAllText(
                        System.IO.Path.Combine(AppContext.BaseDirectory, "uicheck_result.txt"), "UI OK", System.Text.Encoding.UTF8);
                    Shutdown(0);
                }
                catch (Exception ex)
                {
                    System.IO.File.WriteAllText(
                        System.IO.Path.Combine(AppContext.BaseDirectory, "uicheck_result.txt"), ex.ToString(), System.Text.Encoding.UTF8);
                    Shutdown(2);
                }
                return;
            }

            base.OnStartup(e);
            if (e.Args.Any(a => string.Equals(a, "--skip-daily", StringComparison.OrdinalIgnoreCase)))
                Show_TimeFIX.MainWindow.SkipAutoCheck = true;
            new MainWindow().Show();
        }
    }
}
