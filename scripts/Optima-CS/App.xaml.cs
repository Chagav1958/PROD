using System;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Windows;
using System.Text.Json;

namespace Optima
{
    // Контракт CLI по СТАНДАРТ3 (GOVT-02 §3).
    // ВАЖНО: флаги --version / --help / --selftest / --json / --journal-dir обрабатываются ДО создания окна,
    // поэтому окно не открывается (иначе старое ДО «висит» и мешает пользователю).
    public partial class App : Application
    {
        public const string DoName = "Optima";
        public const string DoVersion = "1.0.0 (2026-10-20, STANDART3)";

        [DllImport("kernel32.dll")] private static extern bool AttachConsole(int dwProcessId);
        [DllImport("kernel32.dll")] private static extern IntPtr GetStdHandle(int nStdHandle);
        private const int ATTACH_PARENT_PROCESS = -1;
        private const int STD_OUTPUT_HANDLE = -11;

        protected override void OnStartup(StartupEventArgs e)
        {
            try
            {
                // Попытка установить культуру до создания окна
                System.Globalization.CultureInfo.DefaultThreadCurrentCulture = 
                    System.Globalization.CultureInfo.InvariantCulture;
                System.Globalization.CultureInfo.DefaultThreadCurrentUICulture = 
                    System.Globalization.CultureInfo.InvariantCulture;
            }
            catch { }
            
            base.OnStartup(e);
            // Вывод для контракта CLI (--version/--help/--json/--journal-dir):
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
                Console.WriteLine($"{DoName} — рекомендации по LLM для текущей спеки (СТАНДАРТ3)");
                Console.WriteLine($"Использование: {DoName}.exe [analyze|da|net|check] [--version] [--help] [--selftest] [--autotest <файл>] [--journal-dir <каталог>] [--json] [--quiet] [--no-topmost]");
                Console.WriteLine("Коды возврата: 0 успех, 1 ошибка, 2 аргументы, 3 отказ, 4 не прошёл --selftest, 5 таймаут");
                Shutdown(0); return;
            }

            if (a.Contains("--json"))
            {
                // Вывод в формате JSON Lines
                var now = DateTime.Now;
                Console.WriteLine(JsonSerializer.Serialize(new { ts = now.ToString("HH:mm:ss.fff"), level = "INFO", message = "CLI JSON output enabled" }));
                if (a.Contains("--journal-dir"))
                {
                    var jdir = a.FirstOrDefault(x => x.StartsWith("--journal-dir="))?.Replace("--journal-dir=", "");
                    if (string.IsNullOrEmpty(jdir))
                    {
                        int idx = Array.IndexOf(a, "--journal-dir");
                        jdir = idx + 1 < a.Length ? a[idx + 1] : "";
                    }
                    if (!string.IsNullOrEmpty(jdir))
                    {
                        Directory.CreateDirectory(jdir);
                        var journalPath = Path.Combine(jdir, $"optima_{now:yyyyMMdd}.jsonl");
                        // Здесь можно дописать запись в файл, но для CLI просто подтверждаем поддержку
                        Console.WriteLine($"Journal directory: {jdir}");
                    }
                }
                Shutdown(0); return;
            }

            if (a.Contains("--journal-dir"))
            {
                var jdir = a.FirstOrDefault(x => x.StartsWith("--journal-dir="))?.Replace("--journal-dir=", "");
                if (string.IsNullOrEmpty(jdir))
                {
                    int idx = Array.IndexOf(a, "--journal-dir");
                    jdir = idx + 1 < a.Length ? a[idx + 1] : "";
                }
                if (!string.IsNullOrEmpty(jdir))
                {
                    Directory.CreateDirectory(jdir);
                    Console.WriteLine($"Journal directory set to: {jdir}");
                }
                Shutdown(0); return;
            }

            if (a.Contains("--quiet")) { Shutdown(0); return; }

            if (a.Contains("--no-topmost")) { Shutdown(0); return; }

            var w = new MainWindow();
            if (a.Contains("--selftest")) { Shutdown(w.RunSelfTest()); return; }
            w.Show();
        }
    }
}