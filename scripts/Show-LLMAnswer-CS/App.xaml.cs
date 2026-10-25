using System;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Windows;

namespace ShowLlmAnswer
{
    // Контракт CLI по СТАНДАРТ3 (GOVT-02 §3).
    // Флаги --version / --help обрабатываются ДО создания окна.
    public partial class App : Application
    {
        public const string DoName = "Show-LLMAnswer";
        public const string DoVersion = "1.0.0 (2026-10-25, STANDART3)";

        [DllImport("kernel32.dll")] private static extern bool AttachConsole(int dwProcessId);
        [DllImport("kernel32.dll")] private static extern IntPtr GetStdHandle(int nStdHandle);
        private const int ATTACH_PARENT_PROCESS = -1;
        private const int STD_OUTPUT_HANDLE = -11;

        protected override void OnStartup(StartupEventArgs e)
        {
            base.OnStartup(e);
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
                Console.WriteLine($"{DoName} — ДО «ОТВЕТ LLM» (СТАНДАРТ2): показывает вывод LLM для пользователя");
                Console.WriteLine($"Использование: {DoName}.exe [--version] [--help] [--selftest] [--autotest <файл>] [--journal-dir <каталог>] [--json] [--quiet] [--no-topmost]");
                Console.WriteLine("Источник вывода: C:\\AIS\\data\\llm\\last_answer.md (и журнал C:\\AIS\\data\\llm\\last_run.log)");
                Console.WriteLine("Коды возврата: 0 успех, 1 ошибка, 2 аргументы, 3 отказ, 4 не прошёл --selftest, 5 таймаут");
                Shutdown(0); return;
            }

            var w = new MainWindow();
            if (a.Contains("--selftest")) { Shutdown(w.RunSelfTest()); return; }
            w.Show();
        }
    }
}
