using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.Json;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Threading;

namespace Optima
{
    public partial class MainWindow : Window
    {
        [DllImport("user32.dll")] private static extern int SetWindowRgn(IntPtr hWnd, IntPtr hRgn, bool bRedraw);
        [DllImport("gdi32.dll")] private static extern IntPtr CreateRoundRectRgn(int nLeftRect, int nTopRect, int nRightRect, int nBottomRect, int nWidthEllipse, int nHeightEllipse);
        [DllImport("gdi32.dll")] private static extern bool DeleteObject(IntPtr hObject);

        private const int WM_NCHITTEST = 0x0084, HTLEFT = 10, HTRIGHT = 11, HTTOP = 12, HTTOPLEFT = 13, HTTOPRIGHT = 14, HTBOTTOM = 15, HTBOTTOMLEFT = 16, HTBOTTOMRIGHT = 17, HTCAPTION = 2;
        private const int RESIZE_MARGIN = 8;

        private int _tick = 0;
        private int _total = 30;
        private string _lastReport = "";

        // ---- СТАНДАРТ3: журнал, контракт, автотест ----
        private static string _journalDir = @"C:\AIS\AI\Prod\logs\do\Optima";
        private static string _logPath = "";
        private static string _jsonPath = "";
        private static bool _jsonMode = false, _quiet = false, _noTopmost = false;
        private static readonly object _logLock = new();
        private static bool _exitAfterAutoTest = false;
        private static List<string> _autoTestCommands = new();
        private static int _autoTestCmdIndex = 0;
        private static int _autoTestFailures = 0, _expectedExit = -1;
        private static readonly List<string> _trace = new();

        public MainWindow()
        {
            ParseArgs();                 // журнал должен быть готов ДО первого Log
            InitializeComponent();
            if (_noTopmost) Topmost = false;
            Log("INFO", "Window constructed");
            Log("INFO", $"EXE path: {AppContext.BaseDirectory}");
            Log("INFO", $"Args: {string.Join(" | ", Environment.GetCommandLineArgs())}");
            Log("INFO", $"Journal: {_logPath}");
            if (_autoTestCommands.Count > 0) Log("AUTOTEST", $"Loaded {_autoTestCommands.Count} commands");
        }

        private static void ParseArgs()
        {
            string[] args = Environment.GetCommandLineArgs();
            for (int i = 1; i < args.Length; i++)
            {
                switch (args[i])
                {
                    case "--journal-dir": if (i + 1 < args.Length) _journalDir = args[++i]; break;
                    case "--json": _jsonMode = true; break;
                    case "--quiet": _quiet = true; break;
                    case "--no-topmost": _noTopmost = true; break;
                    case "--autotest":
                        if (i + 1 < args.Length)
                        {
                            string f = args[++i];
                            if (File.Exists(f)) { _autoTestCommands = File.ReadAllLines(f).ToList(); _exitAfterAutoTest = true; }
                        }
                        break;
                }
            }
            try
            {
                Directory.CreateDirectory(_journalDir);
                RotateJournals();
            }
            catch { }
            string stamp = DateTime.Now.ToString("yyyyMMdd_HHmmss");
            _logPath = Path.Combine(_journalDir, $"tech_journal_{stamp}.log");
            if (_jsonMode) _jsonPath = Path.Combine(_journalDir, $"tech_journal_{stamp}.jsonl");
        }

        // Ротация: оставить последние 5 журналов (СТАНДАРТ3 §5)
        private static void RotateJournals()
        {
            try
            {
                var files = new DirectoryInfo(_journalDir).GetFiles("tech_journal_*.log")
                    .OrderByDescending(f => f.LastWriteTime).Skip(5).ToList();
                foreach (var f in files) { try { f.Delete(); } catch { } }
            }
            catch { }
        }

        public static void Log(string level, string msg)
        {
            string line = $"[{DateTime.Now:HH:mm:ss.fff}] [{level}] {msg}";
            try
            {
                lock (_logLock)
                {
                    if (_logPath.Length > 0) File.AppendAllText(_logPath, line + Environment.NewLine);
                    if (_jsonMode && _jsonPath.Length > 0)
                    {
                        File.AppendAllText(_jsonPath,
                            JsonSerializer.Serialize(new { ts = DateTime.Now.ToString("o"), level, ev = App.DoName, msg }) + Environment.NewLine);
                    }
                }
                if (!_quiet) Console.WriteLine(line);
            }
            catch { }
        }

        // ---- самопроверка: окно строится, элементы на месте (код 0 или 4) ----
        public int RunSelfTest()
        {
            Log("INFO", "SELFTEST start");
            var required = new[] { "btnRun", "btnCopy", "btnCancel", "cmbMode", "txtTask", "txtResult", "lblCounter", "pb1", "pb2" };
            var missing = required.Where(n => FindName(n) == null).ToList();
            if (missing.Count > 0)
            {
                Log("ERROR", $"SELFTEST: нет элементов: {string.Join(", ", missing)}");
                return 4;
            }
            if (cmbMode.Items.Count == 0) { Log("ERROR", "SELFTEST: cmbMode пуст"); return 4; }
            Log("INFO", "SELFTEST OK");
            return 0;
        }

        private void RunAutoTestCommand()
        {
            // Если все команды уже обработаны — вызываем FinishAutoTest явно
            if (_autoTestCmdIndex >= _autoTestCommands.Count)
            {
                FinishAutoTest();
                return;
            }
            string line = _autoTestCommands[_autoTestCmdIndex++].Trim();
            if (line.Length == 0 || line.StartsWith("#")) { Next(); return; }
            Log("AUTOTEST", $"CMD[{_autoTestCmdIndex - 1}]: {line}");
            var parts = line.Split(new[] { ' ' }, 2);
            string cmd = parts[0].ToLowerInvariant(), arg = parts.Length > 1 ? parts[1].Trim() : "";
            try
            {
                if (cmd.StartsWith("assert_")) { DoAssert(cmd, arg); }
                else
                {
                    switch (cmd)
                    {
                        case "close": // В автотесте close не закрывает окно, чтобы FinishAutoTest() сработал в конце
                            // В ручном режиме при клике на крестик — Close() вызывается из BtnClose_Click
                            Log("AUTOTEST", "close command ignored during auto-test");
                            break;
                        case "click":
                            if (arg == "run") BtnRun_Click(this, new RoutedEventArgs());
                            else if (arg == "copy") BtnCopy_Click(this, new RoutedEventArgs());
                            else if (arg == "cancel") BtnCancel_Click(this, new RoutedEventArgs());
                            Log("AUTOTEST", $"click: {arg}");
                            break;
                        case "wait": Thread.Sleep(int.Parse(arg)); break;
                        case "log": Log("AUTOTEST", arg); break;
                        case "set_mode":
                            cmbMode.SelectedIndex = int.Parse(arg);
                            Log("AUTOTEST", $"set_mode: {arg}");
                            break;
                        case "set_task":
                            txtTask.Text = arg;
                            Log("AUTOTEST", $"set_task: {arg}");
                            break;
                        case "resize":
                            var wh = arg.Split(',');
                            if (wh.Length == 2) { Width = double.Parse(wh[0]); Height = double.Parse(wh[1]); }
                            break;
                        default: _autoTestFailures++; Log("ERROR", $"неизвестная команда: {cmd}"); break;
                    }
                }
            }
            catch (Exception ex) { _autoTestFailures++; Log("ERROR", $"CMD failed: {ex.Message}"); }
            
            // После обработки команды проверяем, не достигли ли мы конца
            if (_autoTestCmdIndex >= _autoTestCommands.Count)
            {
                FinishAutoTest();
            }
            else
            {
                Next();
            }
        }

        private void DoAssert(string kind, string arg)
        {
            bool ok; string detail;
            switch (kind)
            {
                case "assert_visible":
                    { var el = FindName(arg) as UIElement;
                      ok = el != null && el.Visibility == Visibility.Visible;
                      detail = $"видимость {arg}"; }
                    break;
                case "assert_text":
                    { var kv = arg.Split(new[] { '=' }, 2); string nm = kv[0].Trim(), want = kv.Length > 1 ? kv[1] : "";
                      string got = ControlText(FindName(nm));
                      ok = got == want; detail = $"текст {nm}='{got}' (ожидалось '{want}')"; }
                    break;
                case "assert_rows":
                    ok = cmbMode.Items.Count == int.Parse(arg);
                    detail = $"строк {cmbMode.Items.Count} (ожидалось {arg})";
                    break;
                case "assert_log":
                    { var kv = arg.Split(new[] { '=' }, 2); string lvl = kv[0].Trim().ToUpperInvariant(), needle = kv.Length > 1 ? kv[1] : "";
                      string txt = (_logPath.Length > 0 && File.Exists(_logPath)) ? File.ReadAllText(_logPath) : "";
                      ok = txt.Contains($"[{lvl}]") && txt.Contains(needle); detail = $"журнал {lvl}={needle}"; }
                    break;
                case "assert_file":
                    ok = File.Exists(arg); detail = $"файл {arg}";
                    break;
                case "assert_exit":
                    _expectedExit = int.Parse(arg); ok = true; detail = $"ожидаемый код выхода {_expectedExit}";
                    break;
                default:
                    ok = false; detail = "неизвестная проверка"; break;
            }
            if (!ok) _autoTestFailures++;
            _trace.Add($"{(ok ? "OK" : "FAIL")} {kind} {arg} :: {detail}");
            Log(ok ? "AUTOTEST" : "ERROR", $"{(ok ? "OK" : "FAIL")} {kind}: {detail}");
        }

        private static string ControlText(object o) => o switch
        {
            TextBlock tb => tb.Text,
            TextBox tx => tx.Text,
            ComboBox cb => cb.SelectedItem?.ToString() ?? "",
            _ => ""
        };

        private void Next()
        {
            if (_autoTestCmdIndex < _autoTestCommands.Count)
            {
                DispatcherTimer t = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(300) };
                t.Tick += (s, e) => { t.Stop(); RunAutoTestCommand(); }; t.Start();
            }
            else
            {
                FinishAutoTest();
            }
        }

        private void FinishAutoTest()
        {
            Log("AUTOTEST", "All commands done");
            // 1. Гарантированно создадим trace файл ПЕРЕД началом shutdown sequence
            try
            {
                Directory.CreateDirectory(_journalDir);
                string tp = Path.Combine(_journalDir, "autotest_trace.json");
                var obj = new
                {
                    do_name = App.DoName,
                    journal = _logPath,
                    steps = _autoTestCommands.Count,
                    failed = _autoTestFailures,
                    at = DateTime.Now.ToString("s"),
                    results = _trace ?? new List<string>()
                };
                // Всегда перезаписываем/создаем файл — это гарантирует запись до shutter
                File.WriteAllText(tp, JsonSerializer.Serialize(obj, new JsonSerializerOptions { WriteIndented = true }));
                Log("AUTOTEST", $"TRACE guaranteed before shutdown: {tp} | провалов: {_autoTestFailures}");
            }
            catch (Exception ex) { Log("ERROR", $"trace write failed: {ex.Message}"); }
            // 2. Подготовка к выходу
            int rc = _autoTestFailures > 0 ? 1 : 0;
            if (_expectedExit >= 0 && rc != _expectedExit) { Log("ERROR", $"ожидался код выхода {_expectedExit}, получен {rc}"); rc = 1; }
            // Shutdown sequence only if auto-test requested exit
            if (_exitAfterAutoTest)
            {
                // Небольшая задержка, чтобы гарантированно записался trace перед shutter
                DispatcherTimer t = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(200) };
                t.Tick += (s, e) => { t.Stop(); Application.Current.Shutdown(rc); };
                t.Start();
            }
            // Если _exitAfterAutoTest=false — окно остается открыто (пользовательский режим),
            // trace файл уже гарантированно создан выше
        }

        private void Window_Loaded(object sender, RoutedEventArgs e)
        {
            // Устанавливаем культуру после создания окна, 
            // чтобы избежать ошибок FontCache при инициализации
            System.Globalization.CultureInfo.CurrentCulture = 
                System.Globalization.CultureInfo.InvariantCulture;
            System.Globalization.CultureInfo.CurrentUICulture = 
                System.Globalization.CultureInfo.InvariantCulture;
            Log("INFO", "Window loaded");
            ApplyRoundedRegion();
            if (_autoTestCommands.Count > 0)
            {
                // Гарантированное создание_trace файла перед стартом таймера
                try
                {
                    Directory.CreateDirectory(_journalDir);
                    string tp = Path.Combine(_journalDir, "autotest_trace.json");
                    if (!File.Exists(tp))
                    {
                        var obj = new
                        {
                            do_name = App.DoName,
                            journal = _logPath,
                            steps = _autoTestCommands.Count,
                            failed = _autoTestFailures,
                            at = DateTime.Now.ToString("s"),
                            results = _trace ?? new List<string>()
                        };
                        File.WriteAllText(tp, JsonSerializer.Serialize(obj, new JsonSerializerOptions { WriteIndented = true }));
                    }
                }
                catch { }
                DispatcherTimer t = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(500) };
                t.Tick += (s, ev) => { t.Stop(); RunAutoTestCommand(); };
                t.Start();
            }
        }

        private void Window_SizeChanged(object sender, SizeChangedEventArgs e) { ApplyRoundedRegion(); Log("INFO", $"SizeChanged: {ActualWidth}x{ActualHeight}"); }

        protected override void OnSourceInitialized(EventArgs e)
        {
            base.OnSourceInitialized(e);
            HwndSource source = PresentationSource.FromVisual(this) as HwndSource;
            if (source != null) source.AddHook(WndProc);
        }

        private IntPtr WndProc(IntPtr hwnd, int msg, IntPtr wParam, IntPtr lParam, ref bool handled)
        {
            if (msg == WM_NCHITTEST)
            {
                int x = (int)(lParam.ToInt64() & 0xFFFF), y = (int)((lParam.ToInt64() >> 16) & 0xFFFF);
                Point p = PointFromScreen(new Point(x, y));
                double w = ActualWidth, h = ActualHeight; int m = RESIZE_MARGIN;
                bool onLeft = p.X < m, onRight = p.X > w - m, onTop = p.Y < m, onBottom = p.Y > h - m;
                if (p.Y < 42 && !onTop && !onLeft && !onRight) { handled = true; return (IntPtr)HTCAPTION; }
                if (onTop && onLeft) { handled = true; return (IntPtr)HTTOPLEFT; }
                if (onTop && onRight) { handled = true; return (IntPtr)HTTOPRIGHT; }
                if (onBottom && onLeft) { handled = true; return (IntPtr)HTBOTTOMLEFT; }
                if (onBottom && onRight) { handled = true; return (IntPtr)HTBOTTOMRIGHT; }
                if (onLeft) { handled = true; return (IntPtr)HTLEFT; }
                if (onRight) { handled = true; return (IntPtr)HTRIGHT; }
                if (onTop) { handled = true; return (IntPtr)HTTOP; }
                if (onBottom) { handled = true; return (IntPtr)HTBOTTOM; }
            }
            return IntPtr.Zero;
        }

        private void ApplyRoundedRegion()
        {
            try
            {
                IntPtr hWnd = new WindowInteropHelper(this).Handle;
                if (hWnd == IntPtr.Zero) return;
                int w = (int)ActualWidth, h = (int)ActualHeight;
                if (w <= 0 || h <= 0) { w = 800; h = 640; }
                IntPtr hRgn = CreateRoundRectRgn(0, 0, w + 1, h + 1, 36, 36);
                SetWindowRgn(hWnd, hRgn, true);
                DeleteObject(hRgn);
            }
            catch (Exception ex) { Log("ERROR", $"ApplyRoundedRegion: {ex.Message}"); }
        }

        private async void BtnRun_Click(object sender, RoutedEventArgs e)
        {
            Log("CLICK", "run");
            btnRun.IsEnabled = false;
            btnCopy.IsEnabled = false;
            lblCounter.Text = "(0 из 5)";
            pb1.Value = 0;
            pb2.Value = 0;
            _tick = 0;
            txtResult.Text = "Выполнение...";
            await RunOptimaAsync();
            lblPhase.Text = "Готово";
            lblCounter.Text = "Завершено";
            pb1.Value = 100;
            pb2.Value = 100;
            btnRun.IsEnabled = true;
            btnCopy.IsEnabled = true;
            Log("INFO", "Run completed");
        }

        private async Task RunOptimaAsync()
        {
            try
            {
                // Phase 1: Загрузка каталога
                lblPhase.Text = "Фаза 1: загрузка каталога моделей";
                pb1.Value = 20;
                await Task.Delay(300);
                
                // Phase 2: Проверка доступности (если --check)
                bool liveCheck = chkLiveCheck.IsChecked == true;
                if (liveCheck)
                {
                    lblPhase.Text = "Фаза 2: live-проверка доступности моделей";
                    pb1.Value = 40;
                    await Task.Delay(500);
                }
                
                // Phase 3: Анализ и рекомендации
                lblPhase.Text = "Фаза 3: анализ и формирование рекомендаций";
                pb1.Value = 60;
                await Task.Delay(300);
                
                // Phase 4: Генерация отчёта
                lblPhase.Text = "Фаза 4: генерация отчёта";
                pb1.Value = 80;
                await Task.Delay(300);
                
                // Выполнить реальную логику Optima
                string report = await ExecuteOptimaLogicAsync(liveCheck);
                _lastReport = report;
                
                // Phase 5: Вывод
                lblPhase.Text = "Фаза 5: вывод результата";
                pb1.Value = 100;
                txtResult.Text = report;
                Log("INFO", "Optima logic executed successfully");
            }
            catch (Exception ex)
            {
                txtResult.Text = $"ОШИБКА: {ex.Message}";
                Log("ERROR", $"RunOptimaAsync: {ex.Message}");
            }
        }

        private async Task<string> ExecuteOptimaLogicAsync(bool liveCheck)
        {
            // Используем существующую логику из Program.cs, адаптированную для WPF
            var modelsPath = @"C:\AIS\AI\Prod\config\llm_models.json";
            var resumePath = @"C:\AIS\AI\docs\ai-agents\src\RESUME.md";
            var task = txtTask.Text;
            
            LlmCatalog catalog;
            try
            {
                var json = File.ReadAllText(modelsPath, Encoding.UTF8);
                catalog = JsonSerializer.Deserialize<LlmCatalog>(json) ?? new LlmCatalog();
            }
            catch (Exception ex)
            {
                return $"ОШИБКА загрузки каталога моделей {modelsPath}: {ex.Message}";
            }

            if (catalog.Models.Count == 0)
            {
                return "Каталог моделей пуст.";
            }

            // --- переоценка доступности ---
            var models = catalog.Models;
            if (liveCheck)
            {
                Log("INFO", $"Переоценка доступности {models.Count} моделей (live HTTP-проверка)...");
                var fresh = await AvailabilityChecker.CheckAll(models);
                AvailabilityChecker.SaveCache(fresh);
            }
            else
            {
                AvailabilityChecker.ApplyCache(models, AvailabilityChecker.LoadCache());
            }

            var available = models.Where(m => m.IsAvailable).ToList();
            var unavailable = models.Where(m => !m.IsAvailable).ToList();
            var forAnalyze = available.Count > 0 ? available : catalog.Models;

            var result = Recommender.Analyze(forAnalyze);
            var resume = LoadResume(resumePath);
            var availSection = BuildAvailabilitySection(models.Count, available.Count, unavailable, liveCheck);
            var report = BuildReport(catalog, result, task, availSection);

            return report;
        }

        private string LoadResume(string path)
        {
            if (File.Exists(path))
            {
                try { return File.ReadAllText(path, Encoding.UTF8); }
                catch { }
            }
            return "(Файл точки возобновления не найден. Укажите его через --resume <путь>.)";
        }

        private string BuildAvailabilitySection(int total, int availCount, List<LlmModel> unavailable, bool live)
        {
            var sb = new StringBuilder();
            var src = live ? "живая HTTP-проверка (только что)" : "кэш последней проверки (temp\\llm_test_results.json)";
            sb.AppendLine("--------------------------------------------------------------");
            sb.AppendLine($"  ДОСТУПНОСТЬ МОДЕЛЕЙ (источник: {src})");
            sb.AppendLine("--------------------------------------------------------------");
            sb.AppendLine($"  Доступно: {availCount} из {total}");
            if (unavailable.Count == 0)
            {
                sb.AppendLine("  Все модели доступны.");
            }
            else
            {
                sb.AppendLine("  Недоступны (лимит/баланс/503/нет ключа) — исключены из рекомендаций:");
                foreach (var m in unavailable)
                {
                    var reason = string.IsNullOrEmpty(m.AvailReason) ? m.AvailStatus : m.AvailReason;
                    sb.AppendLine($"    - {m.Name,-24} ({m.ProviderName}) — {reason}");
                }
            }
            sb.AppendLine();
            sb.AppendLine("  Для переоценки: Optima.exe check  (или --check к любому режиму).");
            return sb.ToString();
        }

        private string BuildReport(LlmCatalog catalog, OptimaResult r, string task, string availSection)
        {
            var sb = new StringBuilder();
            sb.AppendLine("================================================================");
            sb.AppendLine("  OPTIMA — оценка доступных LLM и рекомендации");
            sb.AppendLine("================================================================");
            sb.AppendLine($"Дата каталога: {catalog.Generated}");
            sb.AppendLine($"Всего моделей в каталоге: {catalog.Models.Count}; проверенных: {catalog.Models.Count(m => m.Verified)}");
            sb.AppendLine($"Задача (спека): {task}");
            sb.AppendLine();
            sb.AppendLine("Метрики:");
            sb.AppendLine("  Качество = (PB+SQL)/2; Цена 0-3; Контекст 1-3; Рассуждение 0-2.");
            sb.AppendLine("  ValueScore   (ДА)  = Качество*3 - Цена*4 + Контекст + Рассуждение");
            sb.AppendLine("  OvernightScore(НЕТ)= Качество*3 + Контекст*2 + Рассуждение - Цена");
            sb.AppendLine();
            sb.AppendLine(availSection);
            sb.AppendLine("--------------------------------------------------------------");
            sb.AppendLine("  ТОП-5 ПО КАЧЕСТВУ (без учёта цены, только доступные)");
            sb.AppendLine("--------------------------------------------------------------");
            foreach (var s in r.Ranked.OrderByDescending(x => x.QualityScore).Take(5))
                sb.AppendLine("  " + FormatModel(s.Model));

            sb.AppendLine();
            sb.AppendLine("--------------------------------------------------------------");
            sb.AppendLine("  ТОП-5 ПО КАЧЕСТВО/ЦЕНА (для основной работы, OPTIMA ДА)");
            sb.AppendLine("--------------------------------------------------------------");
            foreach (var s in r.Ranked.Take(5))
                sb.AppendLine($"  Value={s.ValueScore,6:F1}  " + FormatModel(s.Model));

            sb.AppendLine();
            sb.AppendLine("--------------------------------------------------------------");
            sb.AppendLine("  БЕСПЛАТНЫЙ ЭШЕЛОН (черновики, склейка, глоссарий)");
            sb.AppendLine("--------------------------------------------------------------");
            foreach (var s in r.FreeTier)
                sb.AppendLine($"  Quality={s.QualityScore,6:F1}  " + FormatModel(s.Model));

            sb.AppendLine();
            sb.AppendLine("--------------------------------------------------------------");
            sb.AppendLine("  ИТОГ");
            sb.AppendLine("--------------------------------------------------------------");
            if (r.BestValue != null)
                sb.AppendLine($"  Оптимум качество/цена (ДА): {r.BestValue.Model.Name} ({r.BestValue.Model.ProviderName}) — Value={r.BestValue.ValueScore:F1}");
            if (r.BestQuality != null)
                sb.AppendLine($"  Максимум качества       : {r.BestQuality.Model.Name} ({r.BestQuality.Model.ProviderName}) — Quality={r.BestQuality.QualityScore:F1}");
            if (r.BestOvernight != null)
                sb.AppendLine($"  Для ночного прогона (НЕТ): {r.BestOvernight.Model.Name} ({r.BestOvernight.Model.ProviderName}) — Overnight={r.BestOvernight.OvernightScore:F1}");

            // дубли моделей у разных провайдеров — показать, где дешевле
            var dups = catalog.Models
                .Where(m => m.Verified)
                .GroupBy(m => m.Name.Trim())
                .Where(g => g.Select(x => x.Provider).Distinct().Count() > 1)
                .ToList();
            if (dups.Count > 0)
            {
                sb.AppendLine();
                sb.AppendLine("--------------------------------------------------------------");
                sb.AppendLine("  ДУБЛИ МОДЕЛЕЙ У РАЗНЫХ ПРОВАЙДЕРОВ (выбирать дешевле)");
                sb.AppendLine("--------------------------------------------------------------");
                foreach (var g in dups)
                {
                    sb.AppendLine($"  {g.Key}:");
                    foreach (var m in g.OrderBy(x => x.TotalCost))
                        sb.AppendLine($"     {m.ProviderName,-20} ${m.TotalCost,6:F2}  (цена {m.Price})");
                }
            }

            return sb.ToString();
        }

        private string FormatModel(LlmModel m) =>
            $"{m.Name,-24} | {m.ProviderName,-18} | PB {m.PbRating,2} SQL {m.SqlRating,2} | цена {m.Price,-9} | ctx {m.ContextTier} | расс {m.ReasoningBonus} | {m.Id}";

        private void BtnCopy_Click(object sender, RoutedEventArgs e)
        {
            Log("CLICK", "copy");
            if (!string.IsNullOrEmpty(_lastReport))
            {
                Clipboard.SetText(_lastReport);
                Log("INFO", "Report copied to clipboard");
            }
        }

        private void CmbMode_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            // Можно добавить логику при смене режима
        }

        private void TitleBar_MouseLeftButtonDown(object sender, MouseButtonEventArgs e)
        {
            if (e.ClickCount == 2) { ToggleMaximize(); return; }
            try { DragMove(); } catch (Exception ex) { Log("ERROR", $"DragMove: {ex.Message}"); }
        }

        private void ToggleMaximize() { WindowState = WindowState == WindowState.Maximized ? WindowState.Normal : WindowState.Maximized; Log("INFO", $"Maximized: {WindowState == WindowState.Maximized}"); }
        private void BtnMinimize_Click(object sender, RoutedEventArgs e) { WindowState = WindowState.Minimized; Log("CLICK", "min"); }
        private void BtnMaximize_Click(object sender, RoutedEventArgs e) { ToggleMaximize(); Log("CLICK", "max"); }
        private void BtnClose_Click(object sender, RoutedEventArgs e) { 
    Log("CLICK", "close"); 
    // В автотесте не закрываем окно, чтобы FinishAutoTest() мог выполниться в конце
    // В ручном режиме — Close() как обычно
    if (_autoTestCmdIndex < _autoTestCommands.Count) Close(); 
}
        private void BtnCancel_Click(object sender, RoutedEventArgs e) { 
    Log("CLICK", "cancel"); 
    // В автотесте не закрываем окно, чтобы FinishAutoTest() мог выполниться в конце
    // В ручном режиме — Close() как обычно
    if (_autoTestCmdIndex < _autoTestCommands.Count) Close(); 
    // Иначе окно уже закрыто или автотест завершен
}
    }
}