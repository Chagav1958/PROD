using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text.Json;
using System.Windows;

namespace Show_GovtPult
{
    /// <summary>Контракт CLI по СТАНДАРТ3 (GOVT-02 §3).
    /// Флаги --version / --help / --selftest обрабатываются ДО создания окна.</summary>
    public partial class App : Application
    {
        public const string DoName = "Show-GovtPult";
        public const string DoVersion = "2.2.0 (2026-10-24, STANDART3, C# WPF; цикл служб Разведка/Аналитика, предпросмотр md)";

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
            bool Has(string f) => a.Contains(f);
            string? Val(string f) { for (int i = 0; i < a.Length - 1; i++) if (a[i] == f) return a[i + 1]; return null; }

            if (Has("--journal-dir")) { var d = Val("--journal-dir"); if (d != null) Journal.LogDir = d; }
            if (Has("--quiet")) Journal.Quiet = true;

            if (Has("--version")) { Console.WriteLine($"{DoName} {DoVersion}"); Shutdown(0); return; }
            if (Has("--help"))
            {
                Console.WriteLine($"{DoName} — пульт GOVT (центр управления службами), СТАНДАРТ3, C# WPF");
                Console.WriteLine($"Использование: {DoName}.exe [--version] [--help] [--selftest] [--autotest <файл>] [--json] [--journal-dir <каталог>] [--quiet] [--no-topmost]");
                Console.WriteLine("Коды возврата: 0 успех, 1 ошибка, 2 аргументы, 3 отказ, 4 не прошёл --selftest, 5 таймаут");
                Shutdown(0); return;
            }
            if (Has("--selftest"))
            {
                int rc = RunSelfTest(json: Has("--json"));
                Shutdown(rc); return;
            }

            var w = new MainWindow();
            w.Show();
        }

        /// <summary>Самопроверка: карта (10 служб), хранилище, журнал, trace-файл.</summary>
        public static int RunSelfTest(bool json)
        {
            var problems = new List<string>();
            try
            {
                var svc = ServicesMap.Load();
                if (svc.Count != 10) problems.Add($"служб {svc.Count}, ожидалось 10");
            }
            catch (Exception ex) { problems.Add("services-map: " + ex.Message); }
            try { Directory.CreateDirectory(TaskStore.Dir); }
            catch (Exception ex) { problems.Add("tasks dir: " + ex.Message); }
            try { Journal.Log("INFO", "selftest"); }
            catch (Exception ex) { problems.Add("journal: " + ex.Message); }

            // Замечание id=15: контур недельного цикла служб (Разведка/Аналитика).
            try
            {
                if (!Directory.Exists(CyclePaths.ReconDir))
                    problems.Add("recon dir: " + CyclePaths.ReconDir);
                if (!File.Exists(CyclePaths.HelperClaim))
                    problems.Add("нет хелпера цикла: " + CyclePaths.HelperClaim);
                if (!File.Exists(CyclePaths.HelperReport))
                    problems.Add("нет хелпера отчёта: " + CyclePaths.HelperReport);
                var cycles = CycleStore.Load();
                if (!cycles.Cycles.ContainsKey("razvedka_weekly"))
                    problems.Add("cycle-state: нет записи razvedka_weekly");
                if (!cycles.Cycles.ContainsKey("analitika_weekly"))
                    problems.Add("cycle-state: нет записи analitika_weekly");
            }
            catch (Exception ex) { problems.Add("cycle-state: " + ex.Message); }

            var trace = new Dictionary<string, object>
            {
                ["service"] = DoName,
                ["version"] = DoVersion,
                ["status"] = problems.Count == 0 ? "ok" : "fail",
                ["problems"] = problems,
                ["ts"] = DateTime.Now.ToString("s")
            };
            try
            {
                Directory.CreateDirectory(Journal.LogDir);
                File.WriteAllText(Path.Combine(Journal.LogDir, "autotest_trace.json"),
                    JsonSerializer.Serialize(trace, JsonOpt.O));
            }
            catch { }

            if (problems.Count > 0)
            {
                foreach (var p in problems) Console.WriteLine("FAIL: " + p);
                return 4;
            }
            Console.WriteLine("selftest: OK (служб: 10, задачи, журнал, цикл Разведка/Аналитика)");
            if (json) Console.WriteLine(JsonSerializer.Serialize(trace, JsonOpt.O));
            return 0;
        }
    }
}
