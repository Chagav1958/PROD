using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.Json;
using System.Threading;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Media;
using System.Windows.Threading;

namespace ShowLlmAnswer
{
    /// <summary>
    /// ДО «ОТВЕТ LLM» (СТАНДАРТ2, C# WPF).
    ///
    /// Замечание GOVT id=18 (25.10.2026): пользователь не видел результат выполнения
    /// промпта службы. Это окно показывает вывод LLM для пользователя:
    ///   * «Ответ LLM (last_answer.md)» — читаемый ответ последнего прогона
    ///     (файл пишет C:\AIS\AI\Service\services\LLMBudget\llm_runner.py);
    ///   * «Журнал LLM (last_run.log)» — полный журнал прогонов.
    /// Текст только для чтения и полностью выделяется/копируется.
    /// </summary>
    public partial class MainWindow : Window
    {
        [DllImport("user32.dll")]
        private static extern int SetWindowRgn(IntPtr hWnd, IntPtr hRgn, bool bRedraw);
        [DllImport("gdi32.dll")]
        private static extern IntPtr CreateRoundRectRgn(int nLeftRect, int nTopRect, int nRightRect, int nBottomRect, int nWidthEllipse, int nHeightEllipse);
        [DllImport("gdi32.dll")]
        private static extern bool DeleteObject(IntPtr hObject);
        [DllImport("dwmapi.dll")]
        private static extern int DwmExtendFrameIntoClientArea(IntPtr hWnd, ref MARGINS pMargins);

        [StructLayout(LayoutKind.Sequential)]
        private struct MARGINS { public int cxLeftWidth, cxRightWidth, cyTopHeight, cyBottomHeight; }

        private const int WM_NCHITTEST = 0x0084;
        private const int HTLEFT = 10, HTRIGHT = 11, HTTOP = 12, HTTOPLEFT = 13, HTTOPRIGHT = 14;
        private const int HTBOTTOM = 15, HTBOTTOMLEFT = 16, HTBOTTOMRIGHT = 17, HTCAPTION = 2;
        private const int RESIZE_MARGIN = 8;

        // Источники вывода LLM (пишет llm_runner.py)
        private static readonly string AnswerFile = @"C:\AIS\data\llm\last_answer.md";
        private static readonly string LogFile = @"C:\AIS\data\llm\last_run.log";

        private DispatcherTimer? _autoTimer;
        private DateTime _lastWrite = DateTime.MinValue;
        private string _currentSource = "answer";

        // ---- СТАНДАРТ3: журнал, контракт, автотест ----
        private static string _journalDir = @"C:\AIS\AI\Prod\logs\do\Show-LLMAnswer";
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
            ParseArgs();
            InitializeComponent();
            if (_noTopmost) Topmost = false;
            Log("INFO", "Window constructed");
            Log("INFO", $"EXE path: {AppContext.BaseDirectory}");
            Log("INFO", $"Args: {string.Join(" | ", Environment.GetCommandLineArgs())}");
            cmbSource.SelectedIndex = 0;
            LoadContent("answer");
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
                    if (_logPath.Length > 0) File.AppendAllText(_logPath, line + Environment.NewLine, Encoding.UTF8);
                    if (_jsonMode && _jsonPath.Length > 0)
                    {
                        File.AppendAllText(_jsonPath,
                            JsonSerializer.Serialize(new { ts = DateTime.Now.ToString("o"), level, ev = App.DoName, msg }) + Environment.NewLine, Encoding.UTF8);
                    }
                }
                if (!_quiet) Console.WriteLine(line);
            }
            catch { }
        }

        // ---------- Загрузка вывода LLM ----------

        private void LoadContent(string source)
        {
            _currentSource = source;
            string path = source == "log" ? LogFile : AnswerFile;
            try
            {
                if (File.Exists(path))
                {
                    string text = File.ReadAllText(path, Encoding.UTF8);
                    txtAnswer.Text = text;
                    _lastWrite = File.GetLastWriteTime(path);
                    lblFileTime.Text = $"{path}  (изменён {_lastWrite:dd.MM.yyyy HH:mm:ss}, {text.Length} симв.)";
                    SetStatus($"Загружено: {Path.GetFileName(path)}");
                    Log("INFO", $"Loaded '{path}' ({text.Length} chars)");
                }
                else
                {
                    txtAnswer.Text = $"Файл ещё не создан:\n{path}\n\n" +
                        "Нажмите «ЗАПУСТИТЬ ОБРАБОТКУ» в ДО GOVT — вывод LLM появится здесь.";
                    _lastWrite = DateTime.MinValue;
                    lblFileTime.Text = $"{path}  (нет файла)";
                    SetStatus("Файл не найден");
                    Log("INFO", $"Missing '{path}'");
                }
            }
            catch (Exception ex)
            {
                Log("ERROR", $"LoadContent('{path}'): {ex.Message}");
                SetStatus("Ошибка чтения: " + ex.Message);
            }
            pbWork.IsIndeterminate = false;
            pbWork.Value = 100;
        }

        private void AutoRefresh()
        {
            string path = _currentSource == "log" ? LogFile : AnswerFile;
            try
            {
                if (!File.Exists(path)) return;
                var w = File.GetLastWriteTime(path);
                if (w > _lastWrite)
                {
                    Log("INFO", "auto-refresh: файл обновлён");
                    LoadContent(_currentSource);
                }
            }
            catch { }
        }

        // ---------- Самопроверка (СТАНДАРТ3) ----------

        public int RunSelfTest()
        {
            Log("INFO", "SELFTEST start");
            var required = new[] { "cmbSource", "txtAnswer", "txtStatus", "lblFileTime", "pbWork",
                                   "btnRefresh", "btnCopy", "btnOpenLog", "btnClose2",
                                   "btnMinimize", "btnMaximize", "btnCloseTitle" };
            var missing = required.Where(n => FindName(n) == null).ToList();
            if (missing.Count > 0)
            {
                Log("ERROR", $"SELFTEST: нет элементов: {string.Join(", ", missing)}");
                return 4;
            }
            if (cmbSource.Items.Count < 2) { Log("ERROR", "SELFTEST: cmbSource пуст"); return 4; }
            if (txtAnswer.Text == null) { Log("ERROR", "SELFTEST: txtAnswer не инициализирован"); return 4; }
            Log("INFO", "SELFTEST OK");
            return 0;
        }

        // ---------- Автотест (СТАНДАРТ2 §9) ----------

        private void RunAutoTestCommand()
        {
            if (_autoTestCmdIndex >= _autoTestCommands.Count) return;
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
                        case "close": Close(); return;
                        case "click":
                            if (arg == "refresh") BtnRefresh_Click(this, new RoutedEventArgs());
                            else if (arg == "copy") BtnCopy_Click(this, new RoutedEventArgs());
                            else if (arg == "openlog") BtnOpenLog_Click(this, new RoutedEventArgs());
                            else if (arg == "min") BtnMinimize_Click(this, new RoutedEventArgs());
                            else if (arg == "max") BtnMaximize_Click(this, new RoutedEventArgs());
                            else if (arg == "close") BtnClose_Click(this, new RoutedEventArgs());
                            Log("AUTOTEST", $"click: {arg}");
                            break;
                        case "wait": Thread.Sleep(int.Parse(arg)); break;
                        case "log": Log("AUTOTEST", arg); break;
                        case "set_source":
                            cmbSource.SelectedIndex = arg.ToLowerInvariant().StartsWith("l") ? 1 : 0;
                            Log("AUTOTEST", "set_source");
                            break;
                        case "move":
                            var p = arg.Split(',');
                            if (p.Length == 2 && int.TryParse(p[0], out int x) && int.TryParse(p[1], out int y)) { Left = x; Top = y; }
                            break;
                        case "resize":
                            var wh = arg.Split(',');
                            if (wh.Length == 2) { Width = double.Parse(wh[0]); Height = double.Parse(wh[1]); }
                            break;
                        case "scroll":
                            txtAnswer.ScrollToEnd();
                            break;
                        default: _autoTestFailures++; Log("ERROR", $"неизвестная команда: {cmd}"); break;
                    }
                }
            }
            catch (Exception ex) { _autoTestFailures++; Log("ERROR", $"CMD failed: {ex.Message}"); }
            Next();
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
                case "assert_contains":
                    { var kv = arg.Split(new[] { '=' }, 2); string nm = kv[0].Trim(), needle = kv.Length > 1 ? kv[1] : "";
                      string got = ControlText(FindName(nm));
                      ok = got.Contains(needle); detail = $"{nm} содержит '{needle}'"; }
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
            else FinishAutoTest();
        }

        private void FinishAutoTest()
        {
            Log("AUTOTEST", "All commands done");
            WriteTrace();
            int rc = _autoTestFailures > 0 ? 1 : 0;
            if (_expectedExit >= 0 && rc != _expectedExit) { Log("ERROR", $"ожидался код выхода {_expectedExit}, получен {rc}"); rc = 1; }
            if (_exitAfterAutoTest)
            {
                DispatcherTimer t = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(500) };
                t.Tick += (s, e) => { t.Stop(); Application.Current.Shutdown(rc); };
                t.Start();
            }
        }

        private void WriteTrace()
        {
            try
            {
                string tp = Path.Combine(_journalDir, "autotest_trace.json");
                var obj = new
                {
                    do_name = App.DoName,
                    journal = _logPath,
                    steps = _autoTestCommands.Count,
                    failed = _autoTestFailures,
                    at = DateTime.Now.ToString("s"),
                    results = _trace
                };
                File.WriteAllText(tp, JsonSerializer.Serialize(obj, new JsonSerializerOptions { WriteIndented = true }));
                Log("AUTOTEST", $"трасса: {tp} | провалов: {_autoTestFailures}");
            }
            catch (Exception ex) { Log("ERROR", $"trace: {ex.Message}"); }
        }

        // ---------- Жизненный цикл окна ----------

        private void Window_Loaded(object sender, RoutedEventArgs e)
        {
            Log("INFO", "Window loaded");
            ApplyRoundedRegion();
            EnableNativeShadow();
            _autoTimer = new DispatcherTimer { Interval = TimeSpan.FromSeconds(5) };
            _autoTimer.Tick += (s, ev) => AutoRefresh();
            _autoTimer.Start();
            if (_autoTestCommands.Count > 0)
            {
                DispatcherTimer t = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(500) };
                t.Tick += (s, ev) => { t.Stop(); RunAutoTestCommand(); };
                t.Start();
            }
        }

        private void Window_SizeChanged(object sender, SizeChangedEventArgs e)
        {
            ApplyRoundedRegion();
            Log("INFO", $"SizeChanged: {ActualWidth}x{ActualHeight}");
        }

        protected override void OnSourceInitialized(EventArgs e)
        {
            base.OnSourceInitialized(e);
            if (PresentationSource.FromVisual(this) is HwndSource source) source.AddHook(WndProc);
        }

        private IntPtr WndProc(IntPtr hwnd, int msg, IntPtr wParam, IntPtr lParam, ref bool handled)
        {
            if (msg == WM_NCHITTEST)
            {
                int x = (int)(lParam.ToInt64() & 0xFFFF);
                int y = (int)((lParam.ToInt64() >> 16) & 0xFFFF);
                Point p = PointFromScreen(new Point(x, y));
                double w = ActualWidth, h = ActualHeight;
                bool onLeft = p.X < RESIZE_MARGIN, onRight = p.X > w - RESIZE_MARGIN;
                bool onTop = p.Y < RESIZE_MARGIN, onBottom = p.Y > h - RESIZE_MARGIN;
                if (p.Y < 64 && !onTop && !onLeft && !onRight) { handled = true; return (IntPtr)HTCAPTION; }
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

        private void EnableNativeShadow()
        {
            try
            {
                IntPtr hWnd = new WindowInteropHelper(this).Handle;
                if (hWnd == IntPtr.Zero) return;
                MARGINS margins = new MARGINS { cxLeftWidth = 0, cxRightWidth = 0, cyTopHeight = 0, cyBottomHeight = 0 };
                DwmExtendFrameIntoClientArea(hWnd, ref margins);
            }
            catch (Exception ex) { Log("ERROR", $"EnableNativeShadow: {ex.Message}"); }
        }

        private void ApplyRoundedRegion()
        {
            try
            {
                IntPtr hWnd = new WindowInteropHelper(this).Handle;
                if (hWnd == IntPtr.Zero) return;
                int w = (int)ActualWidth, h = (int)ActualHeight;
                if (w <= 0 || h <= 0) { w = 820; h = 640; }
                IntPtr hRgn = CreateRoundRectRgn(0, 0, w + 1, h + 1, 36, 36);
                SetWindowRgn(hWnd, hRgn, true);
                DeleteObject(hRgn);
            }
            catch (Exception ex) { Log("ERROR", $"ApplyRoundedRegion: {ex.Message}"); }
        }

        // ---------- Обработчики ----------

        private void TitleBar_MouseLeftButtonDown(object sender, MouseButtonEventArgs e)
        {
            if (e.ClickCount == 2) { ToggleMaximize(); return; }
            try { DragMove(); } catch (Exception ex) { Log("ERROR", $"DragMove: {ex.Message}"); }
        }

        private void ToggleMaximize()
        {
            WindowState = WindowState == WindowState.Maximized ? WindowState.Normal : WindowState.Maximized;
            Log("INFO", $"Maximized: {WindowState == WindowState.Maximized}");
        }

        private void BtnMinimize_Click(object sender, RoutedEventArgs e) { WindowState = WindowState.Minimized; Log("CLICK", "min"); }
        private void BtnMaximize_Click(object sender, RoutedEventArgs e) { ToggleMaximize(); Log("CLICK", "max"); }
        private void BtnClose_Click(object sender, RoutedEventArgs e) { Log("CLICK", "close"); Close(); }

        private void CmbSource_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            if (txtAnswer == null) return;
            LoadContent(cmbSource.SelectedIndex == 1 ? "log" : "answer");
            Log("CLICK", $"source={(cmbSource.SelectedIndex == 1 ? "log" : "answer")}");
        }

        private void TxtAnswer_TextChanged(object sender, TextChangedEventArgs e) { }

        private void BtnRefresh_Click(object sender, RoutedEventArgs e)
        {
            Log("CLICK", "refresh");
            pbWork.IsIndeterminate = true;
            LoadContent(_currentSource);
        }

        private void BtnCopy_Click(object sender, RoutedEventArgs e)
        {
            try
            {
                if (!string.IsNullOrEmpty(txtAnswer.Text)) Clipboard.SetText(txtAnswer.Text);
                SetStatus("Скопировано в буфер обмена");
                Log("CLICK", "copy");
            }
            catch (Exception ex) { Log("ERROR", $"copy: {ex.Message}"); SetStatus("Ошибка копирования"); }
        }

        private void BtnOpenLog_Click(object sender, RoutedEventArgs e)
        {
            string path = _currentSource == "log" ? LogFile : AnswerFile;
            try
            {
                if (File.Exists(path)) Process.Start(new ProcessStartInfo(path) { UseShellExecute = true });
                else SetStatus("Файл ещё не создан");
                Log("CLICK", $"openlog {path}");
            }
            catch (Exception ex) { Log("ERROR", $"openlog: {ex.Message}"); SetStatus("Ошибка открытия"); }
        }

        private void SetStatus(string s)
        {
            if (txtStatus != null) txtStatus.Text = s;
        }
    }
}
