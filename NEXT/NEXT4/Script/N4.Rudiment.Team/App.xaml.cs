using System;
using System.Windows;

namespace N4.Rudiment.Team
{
    public partial class App : Application
    {
        // Режимы запуска (CLI):
        //  --updater <task.json>  — процесс-обновлятор (копия exe из %TEMP%\AisUpdater): окно прогресса,
        //                            ждёт закрытия основного окна, копирует файлы из сетевой папки,
        //                            запускает обновлённую программу и восстанавливает место работы.
        //  --restore <file.json>  — основной процесс запущен обновлятором: после загрузки данных
        //                            восстанавливает место работы из файла и пишет маркер готовности.
        public static string UpdaterTask = "";
        public static string RestoreFile = "";

        protected override void OnStartup(StartupEventArgs e)
        {
            base.OnStartup(e);
            if (e.Args != null)
            {
                for (int i = 0; i < e.Args.Length; i++)
                {
                    if (e.Args[i] == "--updater" && i + 1 < e.Args.Length)
                        UpdaterTask = e.Args[i + 1];
                    else if (e.Args[i] == "--restore" && i + 1 < e.Args.Length)
                        RestoreFile = e.Args[i + 1];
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