using System;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Windows;

namespace ShowAppl2Standard
{
    // Контракт CLI по СТАНДАРТ3 (GOVT-02 §3).
    // ВАЖНО: флаги --version / --help / --selftest обрабатываются ДО создания окна,
    // поэтому окно не открывается (иначе старое ДО «висит» и мешает пользователю).
    public partial class App : Application
    {
        public const string DoName = "Show-Appl2Standard";
        public const string DoVersion = "1.2.0 (2026-10-24, STANDART3)";

        [DllImport("kernel32.dll")] private static extern bool AttachConsole(int dwProcessId);
        [DllImport("kernel32.dll")] private static extern IntPtr GetStdHandle(int nStdHandle);
        private const int ATTACH_PARENT_PROCESS = -1;
        private const int STD_OUTPUT_HANDLE = -11;

        protected override void OnStartup(StartupEventArgs e)
        {
            base.OnStartup(e);
            // Вывод для контракта CLI (--version/--help):
            //  * если стандартный вывод уже валиден (перенаправление в файл или канал) — пишем прямо в него;
            //  * иначе (WinExe без консоли) — присоединяемся к консоли родителя.
            // AttachConsole НЕЛЬЗЯ вызывать при перенаправлении: он подменяет поток консолью.
            try
            {
                IntPtr h = GetStdHandle(STD_OUTPUT_HANDLE);
                if (h == IntPtr.Zero || h == new IntPtr(-1)) AttachConsole(ATTACH_PARENT_PROCESS);
                Console.SetOut(new StreamWriter(Console.OpenStandardOutput()) { AutoFlush = true });
                Console.SetError(new StreamWriter(Console.OpenStandardError()) { AutoFlush = true });
            }
            catch { }

            var a = e.Args ?? Array.Empty<string>();

            if (a.Contains("--version")) { Console.WriteLine($"{DoName} {DoVersion}"); Shutdown(0); return; }

            if (a.Contains("--help"))
            {
                Console.WriteLine($"{DoName} — эталон дизайна СТАНДАРТ2 (жизненный цикл СТАНДАРТ3)");
                Console.WriteLine($"Использование: {DoName}.exe [--version] [--help] [--selftest] [--autotest <файл>] [--journal-dir <каталог>] [--json] [--quiet] [--no-topmost]");
                Console.WriteLine("Коды возврата: 0 успех, 1 ошибка, 2 аргументы, 3 отказ, 4 не прошёл --selftest, 5 таймаут");
                Shutdown(0); return;
            }

            var w = new MainWindow();
            if (a.Contains("--selftest")) { Shutdown(w.RunSelfTest()); return; }
            w.Show();
        }
    }
}
