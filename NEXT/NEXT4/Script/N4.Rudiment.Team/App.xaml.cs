using System;
using System.Windows;

namespace N4.Rudiment.Team
{
    public partial class App : Application
    {
        // Режим запуска (CLI):
        //  --updater <task.json>  — процесс-обновлятор (копия exe из %TEMP%\AisUpdater): окно прогресса,
        //                            ждёт закрытия основного окна, копирует файлы из сетевой папки
        //                            и запускает обновлённую программу. Место работы восстанавливает
        //                            сама программа при открытии — из секций WORKPLACE* файла param.ini.
        public static string UpdaterTask = "";

        protected override void OnStartup(StartupEventArgs e)
        {
            base.OnStartup(e);
            if (e.Args != null)
            {
                for (int i = 0; i < e.Args.Length; i++)
                {
                    if (e.Args[i] == "--updater" && i + 1 < e.Args.Length)
                        UpdaterTask = e.Args[i + 1];
                }
            }

            if (!string.IsNullOrEmpty(UpdaterTask))
            {
                // Режим обновлятора: только окно прогресса, без главного окна и подключения к БД.
                new UpdateWindow(UpdaterTask).Show();
                return;
            }

            var win = new MainWindow();
            win.Show();
        }
    }
}