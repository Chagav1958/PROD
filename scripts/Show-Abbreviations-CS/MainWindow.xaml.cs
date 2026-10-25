using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text.Json;
using System.Threading;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Threading;

namespace Show_Abbreviations
{
    public class TabData
    {
        public string Header { get; set; } = "";
        public List<string> Headers { get; set; } = new();
        public List<string> Columns { get; set; } = new();
        public List<Dictionary<string, object>> Data { get; set; } = new();
    }

    public class TreeTabInfo
    {
        public DataGrid Grid { get; set; }
        public List<string[]> Items { get; set; } = new();
        public string Name { get; set; } = "";
    }

    public partial class MainWindow : Window
    {
        [DllImport("user32.dll")] private static extern int SetWindowRgn(IntPtr hWnd, IntPtr hRgn, bool bRedraw);
        [DllImport("gdi32.dll")] private static extern IntPtr CreateRoundRectRgn(int nLeftRect, int nTopRect, int nRightRect, int nBottomRect, int nWidthEllipse, int nHeightEllipse);
        [DllImport("gdi32.dll")] private static extern bool DeleteObject(IntPtr hObject);

        private const int WM_NCHITTEST = 0x0084, HTLEFT = 10, HTRIGHT = 11, HTTOP = 12, HTTOPLEFT = 13, HTTOPRIGHT = 14, HTBOTTOM = 15, HTBOTTOMLEFT = 16, HTBOTTOMRIGHT = 17, HTCAPTION = 2, HTCLIENT = 1;
        private const int RESIZE_MARGIN = 8;

        private int HTCLIENT_OR_BUTTON(Point p)
        {
            var hit = System.Windows.Media.VisualTreeHelper.HitTest(this, p);
            System.Windows.DependencyObject d = hit != null ? hit.VisualHit : null;
            while (d != null)
            {
                if (d is Button) return HTCLIENT;
                d = System.Windows.Media.VisualTreeHelper.GetParent(d);
            }
            return HTCAPTION;
        }

        private List<TreeTabInfo> _trees = new();
        private List<TabData> _tabsData = new();
        private string _projectRoot;

        private string _searchQuery = "";
        private List<(int ti, object item)> _searchResults = new();
        private int _searchIdx = -1;

        // ---- СТАНДАРТ3: журнал, контракт, автотест ----
        private static string _journalDir = @"C:\AIS\AI\Prod\logs\do\Show-Abbreviations";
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
            _projectRoot = GetProjectRoot();
            LoadData();
            BuildTabs();
            Log("INFO", $"Loaded {_tabsData.Count} tabs");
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
            var required = new[] { "btnClose", "btnRefresh", "txtSearch", "btnSearchDown", "btnSearchUp", "tabControl", "grpDetails", "lblMatch" };
            var missing = required.Where(n => FindName(n) == null).ToList();
            if (missing.Count > 0)
            {
                Log("ERROR", $"SELFTEST: нет элементов: {string.Join(", ", missing)}");
                return 4;
            }
            if (_tabsData.Count == 0) { Log("ERROR", "SELFTEST: _tabsData пуст"); return 4; }
            Log("INFO", "SELFTEST OK");
            return 0;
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
                            if (arg == "down") BtnSearchDown_Click(this, new RoutedEventArgs());
                            else if (arg == "up") BtnSearchUp_Click(this, new RoutedEventArgs());
                            else if (arg == "refresh") BtnRefresh_Click(this, new RoutedEventArgs());
                            else if (arg == "close") BtnClose_Click(this, new RoutedEventArgs());
                            Log("AUTOTEST", $"click: {arg}");
                            break;
                        case "wait": Thread.Sleep(int.Parse(arg)); break;
                        case "log": Log("AUTOTEST", arg); break;
                        case "set_text": txtSearch.Text = arg; Log("AUTOTEST", "set_text"); break;
                        case "set_search": txtSearch.Text = arg; TxtSearch_TextChanged(this, new TextChangedEventArgs(TextBox.TextChangedEvent, UndoAction.None)); Log("AUTOTEST", "set_search"); break;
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
                    { var el = FindName(arg) as System.Windows.UIElement;
                      ok = el != null && el.Visibility == Visibility.Visible;
                      detail = $"видимость {arg}"; }
                    break;
                case "assert_text":
                    { var kv = arg.Split(new[] { '=' }, 2); string nm = kv[0].Trim(), want = kv.Length > 1 ? kv[1] : "";
                      string got = ControlText(FindName(nm));
                      ok = got == want; detail = $"текст {nm}='{got}' (ожидалось '{want}')"; }
                    break;
                case "assert_rows":
                    ok = _tabsData.Sum(t => t.Data.Count) == int.Parse(arg);
                    detail = $"строк {_tabsData.Sum(t => t.Data.Count)} (ожидалось {arg})";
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
                if (p.Y < 42 && !onTop && !onLeft && !onRight) { handled = true; return (IntPtr)HTCLIENT_OR_BUTTON(p); }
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
                if (w <= 0 || h <= 0) { w = 900; h = 600; }
                IntPtr hRgn = CreateRoundRectRgn(0, 0, w + 1, h + 1, 36, 36);
                SetWindowRgn(hWnd, hRgn, true);
                DeleteObject(hRgn);
            }
            catch (Exception ex) { Log("ERROR", $"ApplyRoundedRegion: {ex.Message}"); }
        }

        private string GetProjectRoot()
        {
            string exeDir = AppContext.BaseDirectory;
            if (File.Exists(Path.Combine(exeDir, "..\\..\\..\\opencode.jsonc"))) return Path.GetFullPath(Path.Combine(exeDir, "..\\..\\..\\"));
            if (File.Exists(Path.Combine(exeDir, "..\\opencode.jsonc"))) return Path.GetFullPath(Path.Combine(exeDir, "..\\"));
            return Path.GetFullPath(Path.Combine(exeDir, "..\\..\\"));
        }

        private void LoadData()
        {
            string jp = Path.Combine(_projectRoot, "config", "abbreviations_data.json");
            if (!File.Exists(jp)) { Log("ERROR", "abbreviations_data.json not found"); return; }
            try
            {
                string json = File.ReadAllText(jp);
                _tabsData = JsonSerializer.Deserialize<List<TabData>>(json) ?? new List<TabData>();
                Log("INFO", $"Loaded {_tabsData.Count} tabs");
            }
            catch (Exception ex) { Log("ERROR", $"LoadData: {ex.Message}"); }
        }

        private void BuildTabs()
        {
            tabControl.Items.Clear();
            _trees.Clear();
            foreach (var tab in _tabsData)
            {
                var tabItem = new TabItem { Header = $"{tab.Header} ({tab.Data.Count})" };
                var grid = new DataGrid
                {
                    AutoGenerateColumns = false,
                    IsReadOnly = true,
                    HeadersVisibility = DataGridHeadersVisibility.Column,
                    RowHeaderWidth = 0,
                    AlternatingRowBackground = System.Windows.Media.Brushes.LightGray,
                    FontSize = 11,
                    VerticalScrollBarVisibility = ScrollBarVisibility.Visible,
                    HorizontalScrollBarVisibility = ScrollBarVisibility.Visible,
                    Background = System.Windows.Media.Brushes.Transparent,
                    RowBackground = System.Windows.Media.Brushes.White,
                    BorderBrush = System.Windows.Media.Brushes.Gray,
                    BorderThickness = new Thickness(1),
                    CanUserResizeRows = false,
                    GridLinesVisibility = DataGridGridLinesVisibility.None,
                    SelectionMode = DataGridSelectionMode.Single,
                    SelectionUnit = DataGridSelectionUnit.FullRow
                };
                grid.SelectionChanged += Grid_SelectionChanged;
                foreach (int ci in tab.Headers.Select((h, i) => i))
                {
                    string h = tab.Headers[ci];
                    grid.Columns.Add(new DataGridTextColumn
                    {
                        Header = h,
                        Binding = new System.Windows.Data.Binding($"[{ci}]"),
                        Width = 120
                    });
                }
                var items = new List<string[]>();
                foreach (var row in tab.Data)
                {
                    items.Add(tab.Columns.Select(c => row.TryGetValue(c, out object v) ? v?.ToString() ?? "" : "").ToArray());
                }
                PopulateGrid(grid, items);
                tabItem.Content = grid;
                tabControl.Items.Add(tabItem);
                _trees.Add(new TreeTabInfo { Grid = grid, Items = items, Name = tab.Header });
            }
        }

        private void PopulateGrid(DataGrid grid, List<string[]> items)
        {
            grid.ItemsSource = null;
            grid.ItemsSource = items.Select(arr => arr.Select(s => s as object).ToArray()).ToList();
        }

        private void Grid_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            var grid = sender as DataGrid;
            if (grid == null) return;
            var ti = _trees.FirstOrDefault(t => t.Grid == grid);
            if (ti == null) { ShowDetails(null, null); return; }
            var tab = _tabsData.FirstOrDefault(t => t.Header == ti.Name);
            var arr = grid.SelectedItem as object[];
            ShowDetails(tab != null ? tab.Headers : null,
                arr != null ? arr.Select(o => o != null ? o.ToString() ?? "" : "").ToArray() : null);
        }

        private void TabControl_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            if (tabControl.SelectedIndex < 0 || tabControl.SelectedIndex >= _trees.Count) return;
            var ti = _trees[tabControl.SelectedIndex];
            var tab = _tabsData.FirstOrDefault(t => t.Header == ti.Name);
            var arr = ti.Grid.SelectedItem as object[];
            ShowDetails(tab != null ? tab.Headers : null,
                arr != null ? arr.Select(o => o != null ? o.ToString() ?? "" : "").ToArray() : null);
        }

        private void ShowDetails(List<string>? headers, string[]? values)
        {
            pnlDetails.Children.Clear();
            if (headers == null || values == null) return;
            for (int i = 0; i < headers.Count && i < values.Length; i++)
            {
                var lbl = new TextBlock
                {
                    Text = headers[i],
                    FontWeight = FontWeights.Bold,
                    Foreground = new System.Windows.Media.SolidColorBrush(
                        (System.Windows.Media.Color)System.Windows.Media.ColorConverter.ConvertFromString("#1A3A60")),
                    FontSize = 11,
                    Margin = new Thickness(0, 4, 0, 0)
                };
                var tb = new TextBox
                {
                    Text = values[i],
                    IsReadOnly = true,
                    TextWrapping = TextWrapping.Wrap,
                    BorderThickness = new Thickness(0),
                    Background = System.Windows.Media.Brushes.Transparent,
                    FontSize = 11,
                    IsReadOnlyCaretVisible = true
                };
                pnlDetails.Children.Add(lbl);
                pnlDetails.Children.Add(tb);
            }
            string fullPath = ResolveFilePath(headers, values);
            if (!string.IsNullOrEmpty(fullPath))
            {
                var plbl = new TextBlock
                {
                    Text = "Полный путь",
                    FontWeight = FontWeights.Bold,
                    Foreground = new System.Windows.Media.SolidColorBrush(
                        (System.Windows.Media.Color)System.Windows.Media.ColorConverter.ConvertFromString("#1A3A60")),
                    FontSize = 11,
                    Margin = new Thickness(0, 4, 0, 0)
                };
                var ptb = new TextBox
                {
                    Text = fullPath,
                    IsReadOnly = true,
                    TextWrapping = TextWrapping.Wrap,
                    BorderThickness = new Thickness(0),
                    Background = System.Windows.Media.Brushes.Transparent,
                    FontSize = 11,
                    IsReadOnlyCaretVisible = true
                };
                pnlDetails.Children.Add(plbl);
                pnlDetails.Children.Add(ptb);
            }
        }

        private string? ResolveFilePath(List<string> headers, string[] values)
        {
            var row = new Dictionary<string, string>();
            for (int i = 0; i < headers.Count && i < values.Length; i++)
                row[headers[i]] = values[i];
            string f, loc;
            if (row.TryGetValue("Файл", out f) && row.TryGetValue("Расположение", out loc)
                && !string.IsNullOrWhiteSpace(f))
            {
                string full = System.IO.Path.Combine(_projectRoot,
                    (loc ?? "").Replace('/', '\\').Trim('\\'), f.Trim());
                if (System.IO.File.Exists(full)) return full;
            }
            var rx = new System.Text.RegularExpressions.Regex(
                @"[\w\-\.]+\.(ps1|exe|bat|cmd|py|pyw|dll|md|json|jsonc|txt|log|spec|csproj)",
                System.Text.RegularExpressions.RegexOptions.IgnoreCase);
            string[] dirs = { "scripts", "bin", "config", "rules", "" };
            foreach (var kv in row)
            {
                string v = kv.Value ?? "";
                foreach (System.Text.RegularExpressions.Match m in rx.Matches(v))
                {
                    string name = m.Value;
                    int at = v.IndexOf(name);
                    string prefix = v.Substring(0, at).Replace('/', '\\');
                    var pm = System.Text.RegularExpressions.Regex.Match(prefix,
                        @"(scripts|bin|config|rules|temp|services|docs|tasks|archives|state|openspec)[\\\w\-\.]*$",
                        System.Text.RegularExpressions.RegexOptions.IgnoreCase);
                    if (pm.Success)
                    {
                        string full = System.IO.Path.Combine(_projectRoot, pm.Value.Trim('\\'), name);
                        if (System.IO.File.Exists(full)) return full;
                    }
                    foreach (var d in dirs)
                    {
                        string full = System.IO.Path.Combine(_projectRoot, d, name);
                        if (System.IO.File.Exists(full)) return full;
                    }
                }
            }
            return null;
        }

        private void TxtSearch_TextChanged(object sender, TextChangedEventArgs e)
        {
            string q = txtSearch.Text.ToLower();
            _searchQuery = q;
            _searchResults.Clear();
            _searchIdx = -1;
            int total = 0;
            foreach (var ti in _trees)
            {
                if (string.IsNullOrEmpty(q))
                {
                    PopulateGrid(ti.Grid, ti.Items);
                    total += ti.Items.Count;
                }
                else
                {
                    var filtered = ti.Items.Where(r => r.Any(v => v.ToLower().Contains(q))).ToList();
                    PopulateGrid(ti.Grid, filtered);
                    total += filtered.Count;
                }
            }
            lblMatch.Text = total.ToString();
        }

        private void BtnSearchDown_Click(object sender, RoutedEventArgs e)
        {
            if (string.IsNullOrEmpty(_searchQuery)) return;
            int ti = tabControl.SelectedIndex;
            if (ti < 0) ti = 0;
            if (_searchResults.Count == 0 || _searchIdx < 0)
            {
                _searchResults.Clear();
                _searchIdx = -1;
                for (int t = 0; t < _trees.Count; t++)
                {
                    var grid = _trees[t].Grid;
                    foreach (var item in grid.ItemsSource as System.Collections.IList)
                    {
                        var arr = item as object[];
                        if (arr != null && arr.Any(v => v?.ToString()?.ToLower().Contains(_searchQuery) == true))
                        {
                            _searchResults.Add((t, item));
                        }
                    }
                }
            }
            if (_searchResults.Count == 0) return;
            _searchIdx = (_searchIdx + 1) % _searchResults.Count;
            var hit = _searchResults[_searchIdx];
            tabControl.SelectedIndex = hit.ti;
            var tgtGrid = _trees[hit.ti].Grid;
            tgtGrid.SelectedItem = hit.item;
            tgtGrid.ScrollIntoView(hit.item);
            lblMatch.Text = $"{_searchIdx + 1}/{_searchResults.Count}";
        }

        private void BtnSearchUp_Click(object sender, RoutedEventArgs e)
        {
            if (string.IsNullOrEmpty(_searchQuery) || _searchResults.Count == 0) return;
            _searchIdx = (_searchIdx - 1 + _searchResults.Count) % _searchResults.Count;
            var hit = _searchResults[_searchIdx];
            tabControl.SelectedIndex = hit.ti;
            var tgtGrid = _trees[hit.ti].Grid;
            tgtGrid.SelectedItem = hit.item;
            tgtGrid.ScrollIntoView(hit.item);
            lblMatch.Text = $"{_searchIdx + 1}/{_searchResults.Count}";
        }

        private void TitleBar_MouseLeftButtonDown(object sender, MouseButtonEventArgs e)
        {
            if (e.ClickCount == 2) { ToggleMaximize(); return; }
            try { DragMove(); } catch (Exception ex) { Log("ERROR", $"DragMove: {ex.Message}"); }
        }

        private void ToggleMaximize() { WindowState = WindowState == WindowState.Maximized ? WindowState.Normal : WindowState.Maximized; Log("INFO", $"Maximized: {WindowState == WindowState.Maximized}"); }
        private void BtnMinimize_Click(object sender, RoutedEventArgs e) { WindowState = WindowState.Minimized; Log("CLICK", "min"); }
        private void BtnMaximize_Click(object sender, RoutedEventArgs e) { ToggleMaximize(); Log("CLICK", "max"); }
        private void BtnClose_Click(object sender, RoutedEventArgs e) { Log("CLICK", "close"); Close(); }

        private void BtnRefresh_Click(object sender, RoutedEventArgs e)
        {
            Log("CLICK", "refresh");
            try
            {
                btnRefresh.IsEnabled = false;
                string script = System.IO.Path.Combine(_projectRoot, "scripts", "update_abbreviations.py");
                if (!System.IO.File.Exists(script))
                {
                    Log("ERROR", "refresh: updater not found: " + script);
                    MessageBox.Show("Не найден updater:\n" + script, "Сокращения",
                        MessageBoxButton.OK, MessageBoxImage.Warning);
                    return;
                }
                var psi = new System.Diagnostics.ProcessStartInfo
                {
                    FileName = "python",
                    Arguments = "\"" + script + "\" --no-pause",
                    UseShellExecute = false,
                    RedirectStandardOutput = true,
                    RedirectStandardError = true,
                    CreateNoWindow = true,
                    WorkingDirectory = _projectRoot
                };
                using (var p = System.Diagnostics.Process.Start(psi))
                {
                    if (p == null) { Log("ERROR", "refresh: cannot start python"); return; }
                    string stdout = p.StandardOutput.ReadToEnd();
                    string stderr = p.StandardError.ReadToEnd();
                    if (!p.WaitForExit(60000))
                    {
                        try { p.Kill(); } catch { }
                        Log("ERROR", "refresh: timeout");
                        return;
                    }
                    Log("INFO", "refresh exit=" + p.ExitCode + " out=" + stdout.Trim() + " err=" + stderr.Trim());
                    if (p.ExitCode != 0)
                    {
                        MessageBox.Show("Обновление не выполнено:\n" + stderr, "Сокращения",
                            MessageBoxButton.OK, MessageBoxImage.Warning);
                        return;
                    }
                    LoadData();
                    BuildTabs();
                    MessageBox.Show(stdout.Trim(), "Сокращения обновлены",
                        MessageBoxButton.OK, MessageBoxImage.Information);
                }
            }
            catch (Exception ex) { Log("ERROR", "refresh: " + ex.Message); }
            finally { btnRefresh.IsEnabled = true; }
        }
    }
}