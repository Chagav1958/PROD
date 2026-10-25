using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.Json;
using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Media;
using System.Windows.Threading;

namespace Show_Report
{
    public partial class MainWindow : Window
    {
        [DllImport("user32.dll")] private static extern int SetWindowRgn(IntPtr hWnd, IntPtr hRgn, bool bRedraw);
        [DllImport("gdi32.dll")] private static extern IntPtr CreateRoundRectRgn(int nLeftRect, int nTopRect, int nRightRect, int nBottomRect, int nWidthEllipse, int nHeightEllipse);
        [DllImport("gdi32.dll")] private static extern bool DeleteObject(IntPtr hObject);
        private const int WM_NCHITTEST = 0x0084, HTLEFT = 10, HTRIGHT = 11, HTTOP = 12, HTTOPLEFT = 13, HTTOPRIGHT = 14, HTBOTTOM = 15, HTBOTTOMLEFT = 16, HTBOTTOMRIGHT = 17, HTCAPTION = 2;
        private const int RESIZE_MARGIN = 8;

        public class FileEntry { public string File { get; set; } = ""; public string Ext { get; set; } = ""; public string Size { get; set; } = ""; }

        private string _taskName;
        private string _projectRoot;
        private string _taskPath;
        private List<FileEntry> _changedFiles = new();
        private List<FileEntry> _structureFiles = new();
        private string _releaseRoot = @"C:\AIS\1 Release";
        private string _layoutFile;

        // ---- СТАНДАРТ3: журнал, контракт, автотест ----
        private static string _journalDir = @"C:\AIS\AI\Prod\logs\do\Show-Report";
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
            string exeDir = AppContext.BaseDirectory;
            _projectRoot = Path.GetFullPath(Path.Combine(exeDir, "..\\..\\"));
            _layoutFile = Path.Combine(_projectRoot, "config", "report_layout.json");
            ParseTaskName();
            if (!string.IsNullOrEmpty(_taskName)) FindTask();
            if (_taskPath != null) ScanTask();
            BuildTabs();
            int totalRows = _changedFiles.Count + _structureFiles.Count;
            Log("INFO", $"Loaded {totalRows} rows");
            Log("INFO", $"Journal: {_logPath}");
            if (_autoTestCommands.Count > 0) Log("AUTOTEST", $"Loaded {_autoTestCommands.Count} commands");
        }

        private void ParseTaskName()
        {
            string[] args = Environment.GetCommandLineArgs();
            for (int i = 1; i < args.Length; i++)
            {
                string arg = args[i];
                if (arg.StartsWith("--")) continue;
                // Skip values that follow known flags
                if (i > 1 && (args[i - 1] == "--journal-dir" || args[i - 1] == "--autotest")) continue;
                _taskName = arg;
            }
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

        // ---- самопроверка: окно строится, элементы на месте (код 0 или 4) ----
        public int RunSelfTest()
        {
            Log("INFO", "SELFTEST start");
            var required = new[] { "tabControl", "btnArchive", "btnClose", "btnMinimize", "btnMaximize", "btnCloseTitle" };
            var missing = required.Where(n => FindName(n) == null).ToList();
            if (missing.Count > 0)
            {
                Log("ERROR", $"SELFTEST: нет элементов: {string.Join(", ", missing)}");
                return 4;
            }
            Log("INFO", "SELFTEST OK");
            return 0;
        }

        private void FindTask()
        {
            if (string.IsNullOrEmpty(_taskName)) return;
            string dir = Path.Combine(_releaseRoot, _taskName);
            if (Directory.Exists(dir)) { _taskPath = dir; return; }
            if (Directory.Exists(_releaseRoot))
                _taskPath = Directory.GetDirectories(_releaseRoot)
                    .Where(d => Path.GetFileName(d).StartsWith(_taskName) || Path.GetFileName(d) == _taskName)
                    .OrderByDescending(d => Directory.GetCreationTime(d))
                    .FirstOrDefault();
        }

        private void ScanTask()
        {
            if (string.IsNullOrEmpty(_taskPath)) return;
            foreach (string f in Directory.GetFiles(_taskPath, "*", SearchOption.AllDirectories))
            {
                string rel = Path.GetRelativePath(_taskPath, f);
                string ext = Path.GetExtension(f);
                var fi = new FileInfo(f);
                var entry = new FileEntry { File = rel, Ext = ext, Size = FormatSize(fi.Length) };
                _structureFiles.Add(entry);
                if (ext == ".sr?" || f.EndsWith(".sr?")) _changedFiles.Add(entry);
            }
        }

        private string FormatSize(long bytes) => bytes < 1024 ? $"{bytes} B" : bytes < 1024 * 1024 ? $"{bytes / 1024.0:F1} KB" : $"{bytes / 1024.0 / 1024.0:F2} MB";

        private void BuildTabs()
        {
            tabControl.Items.Clear();
            if (string.IsNullOrEmpty(_taskPath))
            {
                var tb = new TextBlock { Text = $"Задача '{_taskName}' не найдена в {_releaseRoot}", FontSize = 10, Foreground = Brushes.Red };
                var ti = new TabItem { Header = "Ошибка" }; ti.Content = tb; tabControl.Items.Add(ti);
                return;
            }
            AddTab("Изменённые объекты", _changedFiles);
            AddTab("Структура задачи", _structureFiles);
            RestoreGeometry();
        }

        private void AddTab(string header, List<FileEntry> items)
        {
            var ti = new TabItem { Header = $"{header} ({items.Count})" };
            if (items.Count == 0)
            {
                ti.Content = new TextBlock { Text = "Нет данных", FontSize = 10, Foreground = Brushes.Gray, Margin = new Thickness(10) };
            }
            else
            {
                var dg = new DataGrid
                {
                    AutoGenerateColumns = false, IsReadOnly = true, RowHeaderWidth = 0,
                    AlternatingRowBackground = Brushes.LightGray,
                    FontSize = 11, VerticalScrollBarVisibility = ScrollBarVisibility.Visible,
                    Background = Brushes.Transparent,
                    RowBackground = Brushes.White,
                    BorderBrush = Brushes.Gray, BorderThickness = new Thickness(1),
                    CanUserResizeRows = false, GridLinesVisibility = DataGridGridLinesVisibility.None,
                    SelectionMode = DataGridSelectionMode.Single, SelectionUnit = DataGridSelectionUnit.FullRow
                };
                dg.Columns.Add(new DataGridTextColumn { Header = "Файл", Binding = new System.Windows.Data.Binding("File"), Width = 500 });
                dg.Columns.Add(new DataGridTextColumn { Header = "Тип", Binding = new System.Windows.Data.Binding("Ext"), Width = 60 });
                dg.Columns.Add(new DataGridTextColumn { Header = "Размер", Binding = new System.Windows.Data.Binding("Size"), Width = 100 });
                dg.ItemsSource = items;
                ti.Content = dg;
            }
            tabControl.Items.Add(ti);
        }

        private void RestoreGeometry()
        {
            if (!File.Exists(_layoutFile)) return;
            try
            {
                var json = File.ReadAllText(_layoutFile);
                using var doc = JsonDocument.Parse(json);
                var r = doc.RootElement;
                if (r.TryGetProperty("Width", out var w) && w.GetInt32() >= 400 && r.TryGetProperty("Height", out var h) && h.GetInt32() >= 300)
                {
                    Width = w.GetInt32(); Height = h.GetInt32();
                    if (r.TryGetProperty("Left", out var l) && r.TryGetProperty("Top", out var t))
                    { WindowStartupLocation = WindowStartupLocation.Manual; Left = l.GetInt32(); Top = t.GetInt32(); }
                }
            }
            catch { }
        }

        private void SaveGeometry()
        {
            try
            {
                var lay = new { Width = (int)Width, Height = (int)Height, Left = (int)Left, Top = (int)Top };
                File.WriteAllText(_layoutFile, JsonSerializer.Serialize(lay));
            }
            catch { }
        }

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
                        case "close": Close(); Next(); return;
                        case "click":
                            if (arg == "archive") BtnArchive_Click(this, new RoutedEventArgs());
                            else if (arg == "close") BtnClose_Click(this, new RoutedEventArgs());
                            Log("AUTOTEST", $"click: {arg}"); break;
                        case "wait": Thread.Sleep(int.Parse(arg)); break;
                        case "log": Log("AUTOTEST", arg); break;
                        case "resize":
                            var wh = arg.Split(',');
                            if (wh.Length == 2) { Width = double.Parse(wh[0]); Height = double.Parse(wh[1]); }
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
                case "assert_rows":
                    {
                        int expected = int.Parse(arg);
                        int actual = 0;
                        foreach (TabItem ti in tabControl.Items)
                        {
                            if (ti.Content is DataGrid dg) actual += dg.Items.Count;
                        }
                        ok = actual == expected;
                        detail = $"строк {actual} (ожидалось {expected})";
                    }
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
            PasswordBox pb => pb.Password.Length > 0 ? "***" : "",
            DataGrid dg => dg.Items.Count > 0 ? dg.Items[0].ToString() : "",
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
                File.WriteAllText(tp, JsonSerializer.Serialize(obj, new JsonSerializerOptions { WriteIndented = true }), Encoding.UTF8);
                Log("AUTOTEST", $"трасса: {tp} | провалов: {_autoTestFailures}");
            }
            catch (Exception ex) { Log("ERROR", $"trace: {ex.Message}"); }
        }

        private void Window_Loaded(object sender, RoutedEventArgs e)
        {
            Log("INFO", "Window loaded");
            ApplyRoundedRegion();
            if (_autoTestCommands.Count > 0)
            {
                DispatcherTimer t = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(500) };
                t.Tick += (s, ev) => { t.Stop(); RunAutoTestCommand(); };
                t.Start();
            }
        }

        private void Window_SizeChanged(object sender, SizeChangedEventArgs e) { ApplyRoundedRegion(); Log("INFO", $"SizeChanged: {ActualWidth}x{ActualHeight}"); }

        protected override void OnSourceInitialized(EventArgs e)
        {
            base.OnSourceInitialized(e);
            if (PresentationSource.FromVisual(this) is HwndSource hs) hs.AddHook(WndProc);
        }

        private IntPtr WndProc(IntPtr hwnd, int msg, IntPtr wParam, IntPtr lParam, ref bool handled)
        {
            if (msg == WM_NCHITTEST)
            {
                int x = (int)(lParam.ToInt64() & 0xFFFF), y = (int)((lParam.ToInt64() >> 16) & 0xFFFF);
                var p = PointFromScreen(new Point(x, y)); double w = ActualWidth, h = ActualHeight; int m = RESIZE_MARGIN;
                if (p.Y < 42 && !(p.X < m) && !(p.X > w - m) && !(p.Y < m)) { handled = true; return (IntPtr)HTCAPTION; }
                if (p.X < m && p.Y < m) { handled = true; return (IntPtr)HTTOPLEFT; }
                if (p.X > w - m && p.Y < m) { handled = true; return (IntPtr)HTTOPRIGHT; }
                if (p.X < m && p.Y > h - m) { handled = true; return (IntPtr)HTBOTTOMLEFT; }
                if (p.X > w - m && p.Y > h - m) { handled = true; return (IntPtr)HTBOTTOMRIGHT; }
                if (p.X < m) { handled = true; return (IntPtr)HTLEFT; }
                if (p.X > w - m) { handled = true; return (IntPtr)HTRIGHT; }
                if (p.Y < m) { handled = true; return (IntPtr)HTTOP; }
                if (p.Y > h - m) { handled = true; return (IntPtr)HTBOTTOM; }
            }
            return IntPtr.Zero;
        }

        private void ApplyRoundedRegion()
        {
            try
            {
                var hWnd = new WindowInteropHelper(this).Handle;
                if (hWnd == IntPtr.Zero) return;
                int w = (int)ActualWidth, h = (int)ActualHeight;
                if (w <= 0 || h <= 0) { w = 960; h = 640; }
                var rgn = CreateRoundRectRgn(0, 0, w + 1, h + 1, 36, 36);
                SetWindowRgn(hWnd, rgn, true); DeleteObject(rgn);
            }
            catch (Exception ex) { Log("ERROR", $"ApplyRoundedRegion: {ex.Message}"); }
        }

        private async void BtnArchive_Click(object sender, RoutedEventArgs e)
        {
            Log("CLICK", "archive");
            if (string.IsNullOrEmpty(_taskPath)) return;
            string ts = DateTime.Now.ToString("yyyyMMdd_HHmmss");
            string dest = Path.Combine(_projectRoot, "archives", "REPORT", $"{_taskName}_{ts}");
            try
            {
                Directory.CreateDirectory(dest);
                var psi = new ProcessStartInfo
                {
                    FileName = "powershell",
                    Arguments = $"-NoLogo -Command \"Copy-Item '{_taskPath}\\*' -Destination '{dest}' -Recurse -Force\"",
                    UseShellExecute = false,
                    CreateNoWindow = true
                };
                using var proc = Process.Start(psi);
                if (proc != null) await proc.WaitForExitAsync();
                Log("INFO", $"Archive created: {dest}");
                MessageBox.Show($"Архив создан:\n{dest}", "Архив", MessageBoxButton.OK, MessageBoxImage.Information);
            }
            catch (Exception ex) { Log("ERROR", $"Archive: {ex.Message}"); MessageBox.Show(ex.Message, "Ошибка", MessageBoxButton.OK, MessageBoxImage.Error); }
        }

        private void TitleBar_MouseLeftButtonDown(object sender, MouseButtonEventArgs e) { if (e.ClickCount == 2) { ToggleMaximize(); return; } try { DragMove(); } catch (Exception ex) { Log("ERROR", $"DragMove: {ex.Message}"); } }
        private void ToggleMaximize() { WindowState = WindowState == WindowState.Maximized ? WindowState.Normal : WindowState.Maximized; Log("INFO", $"Maximized: {WindowState == WindowState.Maximized}"); }
        private void BtnMinimize_Click(object sender, RoutedEventArgs e) { WindowState = WindowState.Minimized; Log("CLICK", "min"); }
        private void BtnMaximize_Click(object sender, RoutedEventArgs e) { ToggleMaximize(); Log("CLICK", "max"); }
        private void BtnClose_Click(object sender, RoutedEventArgs e) { SaveGeometry(); Log("CLICK", "close"); Close(); }
        private void BtnCancel_Click(object sender, RoutedEventArgs e) { Log("CLICK", "cancel"); Close(); }
        private void Window_Closing(object sender, System.ComponentModel.CancelEventArgs e) { SaveGeometry(); }
    }
}