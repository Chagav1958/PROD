using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Net.Http;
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

namespace Show_LLMs
{
    public partial class MainWindow : Window
    {
        [DllImport("user32.dll")] private static extern int SetWindowRgn(IntPtr hWnd, IntPtr hRgn, bool bRedraw);
        [DllImport("gdi32.dll")] private static extern IntPtr CreateRoundRectRgn(int l, int t, int r, int b, int we, int he);
        [DllImport("gdi32.dll")] private static extern bool DeleteObject(IntPtr hObject);

        private static readonly HttpClient _http = new() { Timeout = TimeSpan.FromSeconds(40) };

        private readonly List<LlmModel> _models = new();
        private readonly Dictionary<string, TestCacheEntry> _cache = new();
        /// <summary>Аккаунт по провайдеру: "integration · label · маска ключа" (для панели и колонки).</summary>
        private readonly Dictionary<string, string> _accountText = new();
        /// <summary>Полный ключ по провайдеру (для копирования; в лог НЕ писать).</summary>
        private readonly Dictionary<string, string> _accountKey = new();
        /// <summary>Текст остатка лимита по провайдеру (после «Проверить все»).</summary>
        private readonly Dictionary<string, string> _quotaText = new();
        /// <summary>Известен ли лимит и сколько израсходовано (rolling %), -1 = нет данных.</summary>
        private readonly Dictionary<string, int> _quotaPct = new();
        /// <summary>Статус free-моделей из журнала консоли OpenCode:
        /// model → "lastOk|lastRate|lastAny|lastCode" (unix-ms; 0 = не было).</summary>
        private readonly Dictionary<string, string> _consoleStatus = new();
        /// <summary>Идёт ли сейчас проверка всех моделей (защита от параллельного запуска).</summary>
        private bool _testRunning = false;
        private string _projectRoot = "";
        private string _userConfigPath = "";
        private string _projectConfigPath = "";
        private string _catalogPath = "";
        private string _cachePath = "";
        private string _currentModelId = "";
        // ---- СТАНДАРТ3: журнал, контракт, автотест ----
        private static string _journalDir = @"C:\AIS\AI\Prod\logs\do\Show-LLMs";
        private static string _logPath = "";
        private static string _jsonPath = "";
        private static bool _jsonMode = false, _quiet = false, _noTopmost = false;
        private static readonly object _logLock = new();
        private static bool _exitAfterAutoTest = false;
        private static List<string> _autoTestCommands = new();
        private static int _autoTestCmdIndex = 0;
        private static int _autoTestFailures = 0, _expectedExit = -1;
        private static readonly List<string> _trace = new();

        private static readonly string[] SortFields = { "Название", "Провайдер", "Группа", "Цена", "PB", "Изображения", "Код", "Рассуждение", "Статус", "ID модели", "Эффективность", "Режимы", "Запрос" };

        public MainWindow()
        {
            ParseArgs();                 // журнал должен быть готов ДО первого Log
            InitializeComponent();
            if (_noTopmost) Topmost = false;
            Log("INFO", "Window constructed");
            Log("INFO", $"EXE path: {AppContext.BaseDirectory}");
            Log("INFO", $"Args: {string.Join(" | ", Environment.GetCommandLineArgs())}");
            DetectPaths();
            Log("INFO", $"Cache path: {_cachePath}");
            LoadEfficiencyConfig();   // параметры оценки эффективности (config/llm_efficiency.json)
            LoadCatalog();      // сначала каталог, затем аккаунты (они проставляются в строки)
            Log("INFO", $"Loaded {_models.Count} rows");
            LoadReasoningModes();   // режимы LOW/HIGH/MAX из каталога models.dev (kv в opencode.db)
            LoadAccounts();
            LoadCurrentModel();
            LoadCache();
            LoadQuotaFromCache();
            SetupSortCombos();
            ApplyVerificationDefaults();
            BindData();
            ApplyColumnVisibility();
            UpdateAccountPanel();
            Log("INFO", $"Journal: {_logPath}");
            if (_autoTestCommands.Count > 0) Log("AUTOTEST", $"Loaded {_autoTestCommands.Count} commands");
        }

        // ---------- accounts (для понимания, куда добавлять деньги) ----------
        // тело метода LoadAccounts() — ниже, рядом с GetKeyFromDb

        // ---------- logging (СТАНДАРТ3 §5) ----------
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
            catch (Exception ex) { Console.WriteLine($"[LOG ERROR] {ex.Message}"); }
        }

        // ---- самопроверка: окно строится, элементы на месте (код 0 или 4) ----
        public int RunSelfTest()
        {
            Log("INFO", "SELFTEST start");
            var required = new[] { "btnSwitch", "btnTest", "btnCopyKey", "btnClose", "cmbSort1", "cmbSort2", "cmbSort3", "cmbDir1", "cmbDir2", "cmbDir3", "dgAvailable", "dgAll", "tabControl", "lblInfo", "lblAccounts", "lblSortHint", "pbTest" };
            var missing = required.Where(n => FindName(n) == null).ToList();
            if (missing.Count > 0)
            {
                Log("ERROR", $"SELFTEST: нет элементов: {string.Join(", ", missing)}");
                return 4;
            }
            if (_models.Count == 0) { Log("ERROR", "SELFTEST: каталог пуст"); return 4; }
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
                        case "close": Close(); return;
                        case "click":
                            if (arg == "sort") BtnSort_Click(this, new RoutedEventArgs());
                            else if (arg == "close") BtnClose_Click(this, new RoutedEventArgs());
                            else if (arg == "test") BtnTest_Click(this, new RoutedEventArgs());
                            Log("AUTOTEST", $"click: {arg}");
                            break;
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
                    ok = dgAll.Items.Count == int.Parse(arg);
                    detail = $"строк {dgAll.Items.Count} (ожидалось {arg})";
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
                File.WriteAllText(tp, JsonSerializer.Serialize(obj, new JsonSerializerOptions { WriteIndented = true }), Encoding.UTF8);
                Log("AUTOTEST", $"трасса: {tp} | провалов: {_autoTestFailures}");
            }
            catch (Exception ex) { Log("ERROR", $"trace: {ex.Message}"); }
        }

        // ---------- paths ----------
        private void DetectPaths()
        {
            _projectRoot = FindProjectRoot();
            _catalogPath = Path.Combine(_projectRoot, "config", "llm_models.json");
            _projectConfigPath = Path.Combine(_projectRoot, "opencode.jsonc");
            _userConfigPath = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.UserProfile), ".config", "opencode", "opencode.jsonc");
            _cachePath = Path.Combine(_projectRoot, "temp", "llm_test_results.json");
            Log("INFO", $"projectRoot={_projectRoot}");
        }

        private static string FindProjectRoot()
        {
            var dir = new DirectoryInfo(AppContext.BaseDirectory);
            while (dir != null)
            {
                if (File.Exists(Path.Combine(dir.FullName, "opencode.jsonc")) ||
                    Directory.Exists(Path.Combine(dir.FullName, "config")) && Directory.Exists(Path.Combine(dir.FullName, "scripts")))
                    return dir.FullName;
                dir = dir.Parent;
            }
            return AppContext.BaseDirectory;
        }

        // ---------- loading ----------
        private void LoadCatalog()
        {
            if (!File.Exists(_catalogPath)) { Log("ERROR", $"Catalog not found: {_catalogPath}"); return; }
            try
            {
                var json = File.ReadAllText(_catalogPath, Encoding.UTF8);
                var cat = JsonSerializer.Deserialize<LlmCatalog>(json);
                if (cat?.Models != null) _models.AddRange(cat.Models);
                Log("INFO", $"Catalog loaded: {_models.Count} models");
            }
            catch (Exception ex) { Log("ERROR", $"Catalog: {ex.Message}"); }
        }

        /// <summary>Режимы рассуждения (LOW/HIGH/MAX) из каталога models.dev (таблица kv в opencode.db).
        /// Сопоставление по provider + короткому id; цена у режимов одна и та же (поле cost — на модель).</summary>
        private void LoadReasoningModes()
        {
            try
            {
                string db = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.UserProfile), ".local", "share", "opencode", "opencode.db");
                if (!File.Exists(db)) { Log("WARN", "Reasoning: opencode.db не найден"); return; }
                var csb = new Microsoft.Data.Sqlite.SqliteConnectionStringBuilder
                { DataSource = db, Mode = Microsoft.Data.Sqlite.SqliteOpenMode.ReadOnly, Cache = Microsoft.Data.Sqlite.SqliteCacheMode.Shared };
                using var con = new Microsoft.Data.Sqlite.SqliteConnection(csb.ToString());
                con.Open();
                using var cmd = con.CreateCommand();
                cmd.CommandText = "SELECT value FROM kv WHERE key = 'models-dev:catalog'";
                var val = cmd.ExecuteScalar() as string;
                if (string.IsNullOrEmpty(val)) { Log("WARN", "Reasoning: каталог models.dev не найден"); return; }
                using var wrap = JsonDocument.Parse(val);
                if (!wrap.RootElement.TryGetProperty("body", out var bodyEl)) return;
                string body = bodyEl.GetString() ?? "";
                if (body.Length == 0) return;
                using var cat = JsonDocument.Parse(body);
                int n = 0;
                foreach (var m in _models)
                {
                    string mid = m.Id.Contains('/') ? m.Id[(m.Id.IndexOf('/') + 1)..] : m.Id;
                    if (cat.RootElement.TryGetProperty(m.Provider, out var p) &&
                        p.TryGetProperty("models", out var ms) &&
                        ms.TryGetProperty(mid, out var mm) &&
                        mm.TryGetProperty("reasoning_options", out var ro))
                    {
                        string s = FormatReasoningOptions(ro, out var keys);
                        if (!string.IsNullOrEmpty(s)) { m.Modes = s; m.ModeKeys = keys; n++; }
                    }
                }
                Log("INFO", $"Reasoning: режимы проставлены для {n} моделей");
            }
            catch (Exception ex) { Log("WARN", $"LoadReasoningModes: {ex.Message}"); }
        }

        private static string FormatReasoningOptions(JsonElement ro, out List<string> keys)
        {
            keys = new List<string>();
            var vals = new List<string>();
            bool toggle = false;
            if (ro.ValueKind == JsonValueKind.Array)
            {
                foreach (var e in ro.EnumerateArray())
                {
                    string t = e.TryGetProperty("type", out var tt) ? tt.GetString() ?? "" : "";
                    if (t == "toggle") toggle = true;
                    else if (t == "effort" && e.TryGetProperty("values", out var vs) && vs.ValueKind == JsonValueKind.Array)
                        foreach (var v in vs.EnumerateArray()) { string s = v.GetString() ?? ""; keys.Add(s); vals.Add(LlmModel.ModeRu(s)); }
                }
            }
            var parts = new List<string>();
            if (toggle) parts.Add("вкл/выкл");
            if (vals.Count > 0) parts.Add(string.Join("·", vals));
            return string.Join(" + ", parts);
        }

        /// <summary>Параметры оценки эффективности из config/llm_efficiency.json.</summary>
        private void LoadEfficiencyConfig()
        {
            try
            {
                string path = Path.Combine(_projectRoot, "config", "llm_efficiency.json");
                if (!File.Exists(path)) { Log("WARN", $"Efficiency config not found: {path} (значения по умолчанию)"); return; }
                using var doc = JsonDocument.Parse(File.ReadAllText(path, Encoding.UTF8));
                var r = doc.RootElement;
                if (r.TryGetProperty("typical_input_tokens", out var i) && i.TryGetInt32(out var iv) && iv > 0) LlmModel.TypicalInputTokens = iv;
                if (r.TryGetProperty("typical_output_tokens", out var o) && o.TryGetInt32(out var ov) && ov > 0) LlmModel.TypicalOutputTokens = ov;
                if (r.TryGetProperty("mode_multipliers", out var mm) && mm.ValueKind == JsonValueKind.Object)
                {
                    var d = new Dictionary<string, double>();
                    foreach (var p in mm.EnumerateObject())
                        if (p.Value.TryGetDouble(out var k) && k > 0) d[p.Name] = k;
                    if (d.Count > 0) LlmModel.ModeMultipliers = d;
                }
                Log("INFO", $"Efficiency config: in={LlmModel.TypicalInputTokens} out={LlmModel.TypicalOutputTokens} множителей={LlmModel.ModeMultipliers.Count}");
            }
            catch (Exception ex) { Log("WARN", $"LoadEfficiencyConfig: {ex.Message}"); }
        }

        private void LoadCurrentModel()
        {
            foreach (var p in new[] { _userConfigPath, _projectConfigPath })
            {
                if (!File.Exists(p)) continue;
                try
                {
                    var txt = Regex.Replace(File.ReadAllText(p, Encoding.UTF8), @"(?m)^\s*//.*$", "");
                    using var doc = JsonDocument.Parse(txt);
                    if (doc.RootElement.TryGetProperty("model", out var m)) { _currentModelId = m.GetString() ?? ""; return; }
                }
                catch (Exception ex) { Log("ERROR", $"Config {p}: {ex.Message}"); }
            }
        }

        private void LoadCache()
        {
            if (!File.Exists(_cachePath)) return;
            try
            {
                var json = File.ReadAllText(_cachePath, Encoding.UTF8);
                var dict = JsonSerializer.Deserialize<Dictionary<string, TestCacheEntry>>(json);
                if (dict != null) foreach (var kv in dict) _cache[kv.Key] = kv.Value;
                Log("INFO", $"Cache loaded: {_cache.Count}");
            }
            catch (Exception ex) { Log("ERROR", $"Cache: {ex.Message}"); }
        }

        private void SaveCache()
        {
            try
            {
                Log("INFO", $"SaveCache: path={_cachePath}, entries={_cache.Count}");
                Console.WriteLine($"[SAVECACHE] path={_cachePath}, entries={_cache.Count}");
                Directory.CreateDirectory(Path.GetDirectoryName(_cachePath)!);
                File.WriteAllText(_cachePath, JsonSerializer.Serialize(_cache, new JsonSerializerOptions { WriteIndented = true }), Encoding.UTF8);
                Log("INFO", "SaveCache: done");
                Console.WriteLine("[SAVECACHE] done");
            }
            catch (Exception ex) { Log("ERROR", $"SaveCache: {ex.Message}"); Console.WriteLine($"[SAVECACHE ERROR] {ex.Message}"); }
        }

        private void ApplyVerificationDefaults()
        {
            foreach (var m in _models)
            {
                if (_cache.TryGetValue(m.Id, out var e) && !string.IsNullOrEmpty(e.TestTime))
                {
                    ApplyStatus(m, e.Status, e.Reason, TestAge(e.TestTime));
                    continue;
                }
                if (m.Verified) { m.Available = "Работоспособна"; m.Reason = ""; }
                else { m.Available = "Не проверено"; m.Reason = "Нажмите «Проверить все»"; }
            }
        }

        private static string TestAge(string t)
        {
            if (DateTime.TryParse(t, out var dt))
            {
                var min = (DateTime.Now - dt).TotalMinutes;
                if (min < 1) return "только что";
                if (min < 60) return $"{Math.Round(min)} мин назад";
                return $"{Math.Round(min / 60)} ч назад";
            }
            return "";
        }

        private static void ApplyStatus(LlmModel m, string status, string reason, string age)
        {
            switch (status)
            {
                case "OK": m.Available = "Работоспособна"; m.Reason = ""; m.LastTested = age; break;
                case "FreeOnly": m.Available = "Только в OpenCode"; m.Reason = reason; m.LastTested = age; break;
                case "TomorrowAvail": m.Available = "До завтра"; m.Reason = reason; m.LastTested = age; break;
                case "RateLimited": m.Available = "Лимит исчерпан"; m.Reason = reason; m.LastTested = age; break;
                default: m.Available = "Недоступна"; m.Reason = reason; m.LastTested = age; break;
            }
        }

        // ---------- UI ----------
        private void SetupSortCombos()
        {
            foreach (var cb in new[] { cmbSort1, cmbSort2, cmbSort3 })
            {
                cb.ItemsSource = SortFields;
                cb.SelectedIndex = cb == cmbSort1 ? 3 : (cb == cmbSort2 ? 4 : 0); // Цена, PB, Название
            }
            foreach (var db in new[] { cmbDir1, cmbDir2, cmbDir3 }) { db.ItemsSource = new[] { "↑", "↓" }; db.SelectedIndex = 0; }
        }

        private static bool IsAvailable(LlmModel m) => m.Available is "Работоспособна" or "Только в OpenCode";

        private void BindData()
        {
            var sorted = SortModels(_models);
            var avail = sorted.Where(IsAvailable).ToList();

            dgAll.ItemsSource = null; dgAvailable.ItemsSource = null;
            dgAll.ItemsSource = sorted;
            dgAvailable.ItemsSource = avail;
            tabAvailable.Header = $"Доступные ({avail.Count})";
            tabAll.Header = $"Все модели ({sorted.Count})";

            var notAvail = sorted.Count - avail.Count;
            lblInfo.Text = $"Всего: {sorted.Count} | Работоспособно: {avail.Count} | Недоступно: {notAvail} | Текущая: {_currentModelId}";
            HighlightCurrent();
        }

        private List<LlmModel> SortModels(List<LlmModel> src)
        {
            var levels = new (string field, bool desc)[] {
                (cmbSort1.SelectedItem as string ?? "Цена", cmbDir1.SelectedIndex == 1),
                (cmbSort2.SelectedItem as string ?? "PB", cmbDir2.SelectedIndex == 1),
                (cmbSort3.SelectedItem as string ?? "SQL", cmbDir3.SelectedIndex == 1),
            };
            IOrderedEnumerable<LlmModel>? ordered = null;
            foreach (var (field, desc) in levels)
            {
                var key = KeyFor(field);
                ordered = ordered == null
                    ? (desc ? src.OrderByDescending(key) : src.OrderBy(key))
                    : (desc ? ordered.ThenByDescending(key) : ordered.ThenBy(key));
            }
            return (ordered ?? src.OrderBy(m => m.Name)).ToList();
        }

        private static List<LlmModel> SortList(IEnumerable<LlmModel> src, string field, bool desc)
        {
            var key = KeyFor(field);
            return (desc ? src.OrderByDescending(key) : src.OrderBy(key)).ToList();
        }

        /// <summary>Ключ сортировки по имени поля (принимает и русские подписи, и имена свойств).</summary>
        private static Func<LlmModel, object> KeyFor(string field) => field switch
        {
            "Название" or "Name" => m => m.Name,
            "Провайдер" or "ProviderName" => m => m.ProviderName,
            "Группа" or "Group" => m => m.Group,
            "Цена" or "Price" or "PriceText" => m => m.CostIn,
            "Запрос" or "RequestCostNeutral" => m => m.RequestCostNeutral,
            "PB" or "PbRating" => m => m.PbRating,
            "SQL" or "SqlRating" => m => m.SqlRating,
            "PROD" or "ProdUsage" => m => m.ProdUsage,
            "Изображения" or "HasImage" => m => m.HasImage ? 0 : 1,
            "Код" or "HasCode" => m => m.HasCode ? 0 : 1,
            "Рассуждение" or "Reasoning" => m => ReasoningRank(m.Reasoning),
            "Статус" or "Available" => m => m.Available,
            "Режимы" or "Modes" => m => m.Modes,
            "Эффективность" or "Efficiency" => m => m.Efficiency,
            "Остаток" or "QuotaUsedPercent" => m => m.QuotaKnown ? m.QuotaUsedPercent : 999, // без данных — в конец
            "Аккаунт" or "Account" => m => m.Account,
            "ID модели" or "Id" => m => m.Id,
            _ => m => m.Name,
        };

        /// <summary>Сортировка по клику на заголовок любой колонки (в т.ч. с пиктограммами).</summary>
        private void Dg_Sorting(object sender, DataGridSortingEventArgs e)
        {
            e.Handled = true;
            string path = e.Column.SortMemberPath;
            if (string.IsNullOrEmpty(path)) return;
            // Направление чередуется click за click; состояние своё, потому что
            // переприсвоение ItemsSource сбрасывает e.Column.SortDirection в null
            // (Bug 02.10.2026: направление не менялось — всегда возрастание).
            bool desc = path == _lastSortPath && !_lastSortDesc;
            _lastSortPath = path;
            _lastSortDesc = desc;
            var dg = (DataGrid)sender;
            foreach (var c in dg.Columns) if (!ReferenceEquals(c, e.Column)) c.SortDirection = null;
            e.Column.SortDirection = desc ? ListSortDirection.Descending : ListSortDirection.Ascending;

            var all = SortList(_models, path, desc);
            var avail = all.Where(IsAvailable).ToList();
            dgAll.ItemsSource = all; dgAvailable.ItemsSource = avail;
            tabAvailable.Header = $"Доступные ({avail.Count})";
            tabAll.Header = $"Все модели ({all.Count})";
            lblSortHint.Text = $"Сортировка: {HeaderLabel(path)} {(desc ? "↓" : "↑")}";
            HighlightCurrent();
        }

        private string _lastSortPath = "";
        private bool _lastSortDesc = false;

        private static string HeaderLabel(string path) => path switch
        {
            "Name" => "Название", "ProviderName" => "Провайдер", "Group" => "Группа",
            "HasImage" => "Изображения", "HasCode" => "Код", "PbRating" => "PB",
            "SqlRating" => "SQL", "ProdUsage" => "PROD", "Id" => "ID модели",
            "Available" => "Статус", "PriceText" => "Цена", "RequestCostNeutral" => "Запрос ($)", "Modes" => "Режимы", "Efficiency" => "Эффект.", _ => path
        };

        private static int PriceRank(string p) => p switch
        {
            "Бесплатная" => 0, "Низкая" => 1, "Средняя" => 2, "Высокая" => 3, "Очень высокая" => 4, _ => 5
        };
        private static int ReasoningRank(string r) => r switch
        {
            "Нет" => 0, "Есть" => 1, "Chain-of-Thought" => 2, "Глубокое" => 3, _ => 0
        };

        private void HighlightCurrent()
        {
            foreach (var dg in new[] { dgAvailable, dgAll })
            {
                if (dg.ItemsSource is not IEnumerable<LlmModel> items) continue;
                int i = 0;
                foreach (var m in items)
                {
                    if (m.Id == _currentModelId) { dg.SelectedIndex = i; break; }
                    i++;
                }
            }
        }

        private void Dg_LoadingRow(object sender, DataGridRowEventArgs e)
        {
            if (e.Row.DataContext is not LlmModel m) return;
            bool available = m.Available is "Работоспособна" or "Только в OpenCode";

            // Недоступна — светло-розовый
            if (!available)
            {
                e.Row.Background = RowPink;
                e.Row.Foreground = FgGray;
                e.Row.FontStyle = FontStyles.Italic;
                return;
            }

            bool free = m.Price == "Бесплатная";
            bool expensive = m.Price is "Высокая" or "Очень высокая";
            bool powerful = m.Group == 3 || m.ProdUsage >= 90;

            e.Row.Foreground = Brushes.Black;
            e.Row.FontStyle = FontStyles.Normal;

            if (free) e.Row.Background = RowGreen;               // Доступна и бесплатна — светло-зелёный
            else if (expensive && powerful) e.Row.Background = RowGray; // Доступна, дорогая и мощная — светло-серый
            else e.Row.Background = RowWhite;
        }

        private static readonly SolidColorBrush RowPink = MakeBrush("#FADBD8");
        private static readonly SolidColorBrush RowGreen = MakeBrush("#D9F2D9");
        private static readonly SolidColorBrush RowGray = MakeBrush("#E6E6E6");
        private static readonly SolidColorBrush RowWhite = MakeBrush("#FFFFFF");
        private static readonly SolidColorBrush FgGray = MakeBrush("#718096");
        private static SolidColorBrush MakeBrush(string hex)
        {
            var b = new SolidColorBrush((Color)ColorConverter.ConvertFromString(hex));
            b.Freeze();
            return b;
        }

        // ---------- buttons ----------
        private void BtnSort_Click(object sender, RoutedEventArgs e)
        {
            Log("CLICK", "sort");
            BindData();
        }

        /// <summary>Аккаунт: колонка видна, если есть хоть одна строка с данными; иначе скрыта.</summary>
        private void ApplyColumnVisibility()
        {
            try
            {
                bool anyAccount = _models.Any(m => !string.IsNullOrEmpty(m.Account));
                var vis = anyAccount ? Visibility.Visible : Visibility.Collapsed;
                if (colAccountAv != null) colAccountAv.Visibility = vis;
                if (colAccountAll != null) colAccountAll.Visibility = vis;
            }
            catch (Exception ex) { Log("WARN", $"ApplyColumnVisibility: {ex.Message}"); }
        }

        private async void BtnTest_Click(object sender, RoutedEventArgs e)
        {
            // Защита от повторного/параллельного запуска: иначе счётчик «Проверено X/Y» превышает Y,
            // а ПБ заливается на 100%, хотя работа ещё идёт (Bug 23.10.2026: «Проверено 56/41»).
            if (_testRunning) { Log("WARN", "Проверка уже идёт — повторный запуск пропущен"); return; }
            _testRunning = true;
            try
            {
                Console.WriteLine("[DEBUG] BtnTest_Click START");
                Log("CLICK", "test");
                Console.WriteLine("[DEBUG] BtnTest_Click after CLICK log");
                Log("INFO", "BtnTest_Click: after CLICK log, before UI updates");
                Console.WriteLine("[DEBUG] BtnTest_Click after INFO log");
                btnTest.IsEnabled = false; btnSwitch.IsEnabled = false;
                btnTest.Content = "Проверка...";
                pbTest.Visibility = Visibility.Visible; pbTest.Minimum = 0; pbTest.Maximum = _models.Count; pbTest.Value = 0;
                pbTest.Maximum = _models.Count;
                Log("INFO", "BtnTest_Click: UI updates done, starting quota fetch");
                Console.WriteLine("[DEBUG] BtnTest_Click UI updates done");

            // Сначала — остаток лимита по всем провайдерам (даже если API квот нет — сохраняем сообщение для tooltip)
            Log("INFO", "Starting quota fetch...");
            Console.WriteLine("[DEBUG] Starting quota fetch loop");
            var providersWithQuotaApi = new[] { "opencode-go", "opencode", "google" };
            foreach (var prov in providersWithQuotaApi)
            {
                try
                {
                    Console.WriteLine($"[DEBUG] Quota loop: fetching {prov}");
                    Log("INFO", $"Fetching quota for {prov}...");
                    var (q, qUsed, qKnown) = await FetchQuotaAsync(prov);
                    _quotaText[prov] = q; // всегда сохраняем текст (квота или сообщение об отсутствии API)
                    if (qKnown) _quotaPct[prov] = qUsed; // процент только если квота известна
                    else _quotaPct.Remove(prov);
                    Log("INFO", $"Quota {prov}='{q}' used={qUsed}% known={qKnown}");
                    Console.WriteLine($"[DEBUG] Quota loop: {prov} -> '{q}' known={qKnown}");
                }
                catch (Exception ex)
                {
                    Log("ERROR", $"Quota fetch failed for {prov}: {ex.Message}");
                    Console.WriteLine($"[DEBUG] Quota loop EXCEPTION for {prov}: {ex.Message}");
                }
            }
            Log("INFO", "Quota fetch complete");
            Console.WriteLine("[DEBUG] Quota fetch complete");

            // Free-модели: лимит не раскрывается API, но журнал консоли отдаёт фактические вызовы (200/429/...)
            Log("INFO", "Fetching console request-logs for free models...");
            await FetchConsoleModelStatusAsync();

            int done = 0;
            var sem = new System.Threading.SemaphoreSlim(6);
            var tasks = _models.Select(async m =>
            {
                Console.WriteLine($"[DEBUG] Task started for {m.Id}");
                await sem.WaitAsync();
                try
                {
                    Console.WriteLine($"[DEBUG] Task acquired semaphore for {m.Id}");
                    // колонки аккаунта и лимита ставим до теста — видны и при ошибке
                    Dispatcher.Invoke(() =>
                    {
                        m.Account = _accountText.TryGetValue(m.Provider, out var ac) ? ac : "";
                        m.Quota = _quotaText.TryGetValue(m.Provider, out var q) ? q : "";
                        int pct = _quotaPct.TryGetValue(m.Provider, out var p) ? p : -1;
                        m.QuotaKnown = pct >= 0;
                        m.QuotaUsedPercent = pct >= 0 ? pct : 0;
                    });
                    var (status, reason) = await TestModel(m);
                    Console.WriteLine($"[DEBUG] TestModel completed for {m.Id}: {status}");
                    var now = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                    Dispatcher.Invoke(() =>
                    {
                        ApplyStatus(m, status, reason, "только что");
                        _cache[m.Id] = new TestCacheEntry
                        {
                            Status = status, Code = 0, Reason = reason, TestTime = now,
                            Quota = m.Quota, Account = m.Account,
                            QuotaKnown = m.QuotaKnown, QuotaUsedPercent = m.QuotaUsedPercent
                        };
                        done++;
                        int total = _models.Count;
                        int shown = done > total ? total : done;   // счётчик не должен превышать общее число
                        pbTest.Maximum = total;
                        pbTest.Value = shown;
                        lblInfo.Text = $"Проверено {shown}/{total}...";
                    });
                }
                catch (Exception ex)
                {
                    Console.WriteLine($"[DEBUG] Task EXCEPTION for {m.Id}: {ex.Message}");
                    throw;
                }
                finally { sem.Release(); }
            });
            Log("INFO", $"Starting model tests for {tasks.Count()} models");
            Console.WriteLine($"[DEBUG] Starting Task.WhenAll for {tasks.Count()} tasks");
            await Task.WhenAll(tasks);
            Log("INFO", "All model tests completed");
            Console.WriteLine("[DEBUG] Task.WhenAll completed");

            SaveCache();
            Log("INFO", "SaveCache completed");
            BindData();
            UpdateAccountPanel();
            ApplyColumnVisibility();
            pbTest.Visibility = Visibility.Collapsed;
            btnTest.Content = "Проверить все"; btnTest.IsEnabled = true; btnSwitch.IsEnabled = true;
            Log("INFO", "Test all done");
            await Task.Delay(500); // дать время на сброс логов
            }
            catch (Exception ex)
            {
                Log("ERROR", $"BtnTest_Click exception: {ex.Message}");
                Console.WriteLine($"[DEBUG] BtnTest_Click EXCEPTION: {ex.Message}");
                throw;
            }
            finally { _testRunning = false; }
        }

        /// <summary>Остаток лимита по провайдеру opencode-go (ответ /zen/go/v1/usage).</summary>
        /// <remarks>Возвращает текст вида «остаток: час 26% | неделя 59% | мес 30% (сброс 22.10)».
        /// Для opencode (pay-as-you-go) API лимита не отдаёт — пустой текст.</remarks>
        /// <summary>Текст остатка + израсходованный % (rolling) по провайдеру из /zen/go/v1/usage или аналогов.</summary>
        private async Task<(string text, int usedPct, bool known)> FetchQuotaAsync(string provider)
        {
            try
            {
                Console.WriteLine($"[DEBUG] FetchQuotaAsync start: {provider}");
                string? key = GetKey(provider) ?? GetKey("opencode");
                if (string.IsNullOrEmpty(key)) { Console.WriteLine($"[DEBUG] FetchQuotaAsync no key: {provider}"); return ("", -1, false); }

                // Провайдеры, у которых есть endpoint квот
                if (provider is "opencode-go" or "opencode")
                {
                    Console.WriteLine($"[DEBUG] FetchQuotaAsync calling API: {provider}");
                    string url = provider == "opencode-go"
                        ? "https://opencode.ai/zen/go/v1/usage"
                        : "https://opencode.ai/zen/v1/usage";
                    using var req = new HttpRequestMessage(HttpMethod.Get, url);
                    req.Headers.Add("Authorization", "Bearer " + key);
                    req.Headers.Add("User-Agent", "opencode/1.17.15");
                    using var resp = await _http.SendAsync(req);
                    string content = await resp.Content.ReadAsStringAsync();
                    Console.WriteLine($"[DEBUG] FetchQuotaAsync response: {(int)resp.StatusCode}");
                    if ((int)resp.StatusCode != 200) return ($"квота не раскрывается API (HTTP {(int)resp.StatusCode})", -1, false);

                    using var doc = JsonDocument.Parse(content);
                    if (!doc.RootElement.TryGetProperty("usage", out var usage)) return ("", -1, false);
                    var parts = new List<string>();
                    int maxUsed = -1;   // самое израсходованное окно = реальное ограничение
                    foreach (var (label, name) in new[] { ("час", "rolling"), ("неделя", "weekly"), ("месяц", "monthly") })
                    {
                        if (usage.TryGetProperty(name, out var w) &&
                            w.TryGetProperty("percent", out var pct))
                        {
                            int used = pct.GetInt32();
                            if (used > maxUsed) maxUsed = used;
                            parts.Add($"{label} ост.{100 - used}%");
                            if (w.TryGetProperty("resetsAt", out var rs) && name != "rolling" &&
                                DateTime.TryParse(rs.GetString(), out var rt))
                                parts[^1] += $" (сброс {rt:dd.MM})";
                        }
                    }
                    var result = parts.Count > 0
                        ? ("остаток " + string.Join(" · ", parts), Math.Max(0, Math.Min(100, maxUsed < 0 ? 0 : maxUsed)), true)
                        : ("", -1, false);
                    Console.WriteLine($"[DEBUG] FetchQuotaAsync result: {provider} -> {result.Item1}");
                    return result;
                }

                // Провайдеры БЕЗ endpoint квот — возвращаем понятное сообщение, known=false
                if (provider == "google")
                {
                    Console.WriteLine($"[DEBUG] FetchQuotaAsync google: no quota API");
                    return ("Google AI: API квот не предоставляет", -1, false);
                }

                return ($"Провайдер {provider}: API квот нет", -1, false);
            }
            catch (Exception ex) { Console.WriteLine($"[DEBUG] FetchQuotaAsync EXCEPTION: {ex.Message}"); Log("WARN", $"FetchQuota({provider}): {ex.Message[..Math.Min(80, ex.Message.Length)]}"); return ("", -1, false); }
        }

        /// <summary>Учётка консоли OpenCode (OAuth) из opencode.db: access-токен и orgID.
        /// Токен пишется OpenCode при /connect (metadata.server = https://opencode.ai/console).</summary>
        private (string? token, string? orgId) GetConsoleAuth()
        {
            try
            {
                string db = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.UserProfile), ".local", "share", "opencode", "opencode.db");
                if (!File.Exists(db)) return (null, null);
                var csb = new Microsoft.Data.Sqlite.SqliteConnectionStringBuilder
                {
                    DataSource = db,
                    Mode = Microsoft.Data.Sqlite.SqliteOpenMode.ReadOnly,
                    Cache = Microsoft.Data.Sqlite.SqliteCacheMode.Shared
                };
                using var con = new Microsoft.Data.Sqlite.SqliteConnection(csb.ToString());
                con.Open();
                using var cmd = con.CreateCommand();
                cmd.CommandText = "SELECT value FROM credential WHERE integration_id = $p AND value LIKE '%\"type\":\"oauth\"%' ORDER BY time_updated DESC LIMIT 1";
                cmd.Parameters.AddWithValue("$p", "opencode");
                var val = cmd.ExecuteScalar() as string;
                if (string.IsNullOrEmpty(val)) return (null, null);
                using var doc = JsonDocument.Parse(val);
                string? access = doc.RootElement.TryGetProperty("access", out var a) ? a.GetString() : null;
                string? org = null;
                if (doc.RootElement.TryGetProperty("metadata", out var md) && md.TryGetProperty("orgID", out var o)) org = o.GetString();
                return (access, org);
            }
            catch (Exception ex) { Log("WARN", $"GetConsoleAuth: {ex.Message}"); return (null, null); }
        }

        /// <summary>Статус последних вызовов free-моделей из журнала консоли OpenCode.
        /// Free-лимит НЕ раскрывается API (issue #55816, проверено 21.10.2026: /zen/v1/usage → 404,
        /// прямой вызов free-модели → 403 FreeTierError). Но /console/api/request-logs отдаёт
        /// фактические вызовы OpenCode с кодом ответа (200/429/403/...) — это реальный источник.</summary>
        /// <summary>Список inference-записей журнала консоли по заданному query (model/statusCode/since/limit).</summary>
        private async Task<List<(string model, int code, long at)>> FetchConsoleLogsAsync(string token, string query)
        {
            var res = new List<(string, int, long)>();
            try
            {
                string url = "https://opencode.ai/console/api/request-logs?" + query;
                using var req = new HttpRequestMessage(HttpMethod.Get, url);
                req.Headers.Add("Authorization", "Bearer " + token);
                req.Headers.Add("User-Agent", "Mozilla/5.0");
                req.Headers.Add("Accept", "application/json");
                using var resp = await _http.SendAsync(req);
                if ((int)resp.StatusCode != 200) { Log("WARN", $"Console logs [{query}] HTTP {(int)resp.StatusCode}"); return res; }
                string content = await resp.Content.ReadAsStringAsync();
                using var doc = JsonDocument.Parse(content);
                if (!doc.RootElement.TryGetProperty("items", out var items)) return res;
                foreach (var it in items.EnumerateArray())
                {
                    if (!it.TryGetProperty("category", out var cat) || cat.GetString() != "inference") continue;
                    string? mid = it.TryGetProperty("model", out var mdl) ? mdl.GetString() : null;
                    if (string.IsNullOrEmpty(mid)) continue;
                    int code = it.TryGetProperty("statusCode", out var sc) ? sc.GetInt32() : 0;
                    long at = it.TryGetProperty("startedAt", out var st) ? st.GetInt64() : 0;
                    res.Add((mid!, code, at));
                }
            }
            catch (Exception ex) { Log("WARN", $"Console logs [{query}]: {ex.Message}"); }
            return res;
        }

        /// <summary>Статус последних вызовов free-моделей из журнала консоли OpenCode.
        /// Free-лимит НЕ раскрывается API (issue #55816; проверено 21.10.2026: /zen/v1/usage → 404,
        /// прямой вызов free-модели → 403 FreeTierError). Но /console/api/request-logs отдаёт
        /// фактические вызовы OpenCode с кодом ответа (200/429/...) и поддерживает фильтры
        /// model=/statusCode= — это реальный проверяемый источник.</summary>
        private async Task FetchConsoleModelStatusAsync()
        {
            _consoleStatus.Clear();
            var (token, org) = GetConsoleAuth();
            if (string.IsNullOrEmpty(token)) { Log("WARN", "Console: OAuth-токен не найден — free-модели без данных"); return; }
            try
            {
                // 1) последние отказы 429 (по всем моделям одним запросом)
                var r429 = await FetchConsoleLogsAsync(token, "statusCode=429&limit=100");
                var lastRate = new Dictionary<string, long>();
                foreach (var (m, c, at) in r429)
                    if (!lastRate.TryGetValue(m, out var pv) || at > pv) lastRate[m] = at;
                Log("INFO", $"Console: 429-записей {r429.Count}, моделей {lastRate.Count}");

                // 2) по каждой модели с отказом — история (проверка: не восстановилась ли)
                var lastOk = new Dictionary<string, long>();
                var lastAny = new Dictionary<string, long>();
                var lastCode = new Dictionary<string, int>();
                foreach (var mid in lastRate.Keys.Take(30).ToList())
                {
                    var hist = await FetchConsoleLogsAsync(token, $"model={Uri.EscapeDataString(mid)}&limit=20");
                    foreach (var (mm, c, at) in hist)
                    {
                        if (!lastAny.TryGetValue(mm, out var a) || at > a) { lastAny[mm] = at; lastCode[mm] = c; }
                        if (c == 200 && (!lastOk.TryGetValue(mm, out var o) || at > o)) lastOk[mm] = at;
                    }
                }
                // 3) свежая активность (короткое окно) — успехи после отказа гасят «лимит исчерпан»
                foreach (var (mm, c, at) in await FetchConsoleLogsAsync(token, "limit=100"))
                {
                    if (!lastAny.TryGetValue(mm, out var a) || at > a) { lastAny[mm] = at; lastCode[mm] = c; }
                    if (c == 200 && (!lastOk.TryGetValue(mm, out var o) || at > o)) lastOk[mm] = at;
                }

                foreach (var mid in lastAny.Keys.ToList())
                {
                    long ok = lastOk.TryGetValue(mid, out var o) ? o : 0;
                    long rt = lastRate.TryGetValue(mid, out var r) ? r : 0;
                    int code = lastCode.TryGetValue(mid, out var c) ? c : 0;
                    _consoleStatus[mid] = $"{ok}|{rt}|{lastAny[mid]}|{code}";
                }
                Log("INFO", $"Console: статус {_consoleStatus.Count} моделей из журнала консоли");
            }
            catch (Exception ex) { Log("WARN", $"Console status: {ex.Message}"); }
        }

        /// <summary>Время сброса free-лимита Zen. Сервер (ipRateLimiter.getRetryAfterDay) считает
        /// счётчик по UTC-дню: retry = 86400000 - (now % 86400000) → сброс ровно в 00:00 UTC.</summary>
        private static string FreeLimitResetText()
        {
            var resetUtc = DateTime.UtcNow.Date.AddDays(1);          // ближайшая полночь UTC
            var resetLocal = resetUtc.ToLocalTime();
            var left = resetLocal - DateTime.Now;
            if (left < TimeSpan.Zero) left = TimeSpan.Zero;
            int h = (int)left.TotalHours, mn = left.Minutes;
            string leftTxt = h > 0 ? $"{h} ч {mn} мин" : $"{Math.Max(1, mn)} мин";
            return $"сброс {resetLocal:dd.MM HH:mm} (00:00 UTC), через {leftTxt}";
        }

        /// <summary>Применить статус free-модели из журнала консоли. true — данные были и применены.
        /// Красный (лимит исчерпан) — если последний 429 позже последнего успеха; иначе серый «н/д».</summary>
        private bool ApplyConsoleStatus(LlmModel m)
        {
            string bare = m.Id.Contains('/') ? m.Id[(m.Id.IndexOf('/') + 1)..] : m.Id;
            if (!_consoleStatus.TryGetValue(bare, out var st)) return false;
            var p = st.Split('|');
            if (p.Length != 4) return false;
            long ok = long.TryParse(p[0], out var o) ? o : 0;
            long rt = long.TryParse(p[1], out var r) ? r : 0;
            long any = long.TryParse(p[2], out var a) ? a : 0;
            int code = int.TryParse(p[3], out var c) ? c : 0;
            if (rt > 0 && rt >= ok)
            {
                var t = DateTimeOffset.FromUnixTimeMilliseconds(rt).ToLocalTime();
                m.Quota = $"free-лимит исчерпан (отказ {t:HH:mm}); {FreeLimitResetText()}";
                m.QuotaKnown = true; m.QuotaUsedPercent = 100;
            }
            else if (ok > 0)
            {
                var t = DateTimeOffset.FromUnixTimeMilliseconds(ok).ToLocalTime();
                m.Quota = $"работает (успешный вызов {t:HH:mm}); публичный free-лимит не раскрывается";
                m.QuotaKnown = false; m.QuotaUsedPercent = 0;
            }
            else
            {
                var t = any > 0 ? DateTimeOffset.FromUnixTimeMilliseconds(any).ToLocalTime().ToString("HH:mm") : "—";
                m.Quota = $"последний вызов HTTP {code} ({t}); успешных вызовов в журнале нет";
                m.QuotaKnown = false; m.QuotaUsedPercent = 0;
            }
            return true;
        }

        private void LoadQuotaFromCache()
        {
            foreach (var kv in _cache)
            {
                var m = _models.FirstOrDefault(x => x.Id == kv.Key);
                if (m == null) continue;
                if (kv.Value.Quota.Length > 0 && !_quotaText.ContainsKey(m.Provider))
                {
                    _quotaText[m.Provider] = kv.Value.Quota;
                    _quotaPct[m.Provider] = kv.Value.QuotaKnown ? kv.Value.QuotaUsedPercent : -1;
                }
            }
            foreach (var m in _models)
            {
                m.Quota = _quotaText.TryGetValue(m.Provider, out var q) ? q : "";
                int pct = _quotaPct.TryGetValue(m.Provider, out var p) ? p : -1;
                m.QuotaKnown = pct >= 0;
                m.QuotaUsedPercent = pct >= 0 ? pct : 0;
            }
        }

        private async Task<(string status, string reason)> TestModel(LlmModel m)
        {
            try
            {
                string provider = m.Provider;
                if (provider is "opencode" or "opencode-go")
                {
                    string key = GetKey(provider) ?? GetKey("opencode") ?? "";
                    if (string.IsNullOrEmpty(key)) return ("Error", "Нет ключа OpenCode");
                    string url = provider == "opencode"
                        ? "https://opencode.ai/zen/v1/chat/completions"
                        : "https://opencode.ai/zen/go/v1/chat/completions";
                    string modelId = m.Id.Contains('/') ? m.Id[(m.Id.IndexOf('/') + 1)..] : m.Id;
                    var body = JsonSerializer.Serialize(new { model = modelId, messages = new[] { new { role = "user", content = "ok" } }, max_tokens = 8 });
                    using var req = new HttpRequestMessage(HttpMethod.Post, url) { Content = new StringContent(body, Encoding.UTF8, "application/json") };
                    req.Headers.Add("Authorization", "Bearer " + key);
                    req.Headers.Add("User-Agent", "opencode/1.17.15");
                    req.Headers.Add("x-opencode-session", Guid.NewGuid().ToString("N"));
                    using var resp = await _http.SendAsync(req);
                    string content = await resp.Content.ReadAsStringAsync();
                    if (content.Contains("FreeTierError"))
                    {
                        // Free-модель: прямой API всегда отдаёт 403 FreeTierError — остаток не узнать.
                        // Но журнал консоли содержит фактические вызовы OpenCode (200/429/...).
                        string bare = m.Id.Contains('/') ? m.Id[(m.Id.IndexOf('/') + 1)..] : m.Id;
                        bool hasConsole = _consoleStatus.ContainsKey(bare);
                        string freeQuota = _quotaText.TryGetValue(provider, out var fq) ? fq : "";
                        bool limited = false;
                        Dispatcher.Invoke(() =>
                        {
                            if (hasConsole)
                            {
                                ApplyConsoleStatus(m);
                                limited = m.QuotaKnown && m.QuotaUsedPercent >= 100;
                            }
                            else
                            {
                                m.Quota = (string.IsNullOrEmpty(freeQuota) || freeQuota.StartsWith("HTTP") || freeQuota.StartsWith("квота"))
                                    ? "Free-модель: остаток API не раскрывает — лимит виден только в OpenCode"
                                    : freeQuota;
                                m.QuotaKnown = false;
                                m.QuotaUsedPercent = 0;
                            }
                            m.Account = _accountText.TryGetValue(provider, out var ac) ? ac : "";
                        });
                        if (hasConsole && limited) return ("RateLimited", $"Бесплатный лимит исчерпан. {FreeLimitResetText()}");
                        if (hasConsole) return ("FreeOnly", "Бесплатно только из OpenCode (по журналу: работает)");
                        return ("FreeOnly", "Бесплатно только из OpenCode");
                    }
                    if ((int)resp.StatusCode == 200 && content.Contains("\"choices\""))
                    {
                        int pct = _quotaPct.TryGetValue(provider, out var p) ? p : -1;
                        Dispatcher.Invoke(() =>
                        {
                            m.Quota = _quotaText.TryGetValue(provider, out var q) ? q : "";
                            m.QuotaKnown = pct >= 0;
                            m.QuotaUsedPercent = pct >= 0 ? pct : 0;
                            m.Account = _accountText.TryGetValue(provider, out var ac) ? ac : "";
                        });
                        return ("OK", "");
                    }
                    if ((int)resp.StatusCode == 402)
                    {
                        Dispatcher.Invoke(() =>
                        {
                            m.Quota = "Баланс: 0 (исчерпан)";
                            m.QuotaKnown = true; m.QuotaUsedPercent = 100;
                            m.Account = _accountText.TryGetValue(provider, out var ac) ? ac : "";
                        });
                        return ("Error", "Баланс исчерпан — пополните аккаунт");
                    }
                    if ((int)resp.StatusCode == 429)
                    {
                        // Суточный лимит free-моделей: API не даёт процент, но сообщает факт исчерпания
                        bool hasR = TryExtractReset(content, out var rt);
                        Dispatcher.Invoke(() =>
                        {
                            m.Quota = "суточный лимит исчерпан" + (hasR ? " — восстановится " + rt : "");
                            m.QuotaKnown = true; m.QuotaUsedPercent = 100;
                            m.Account = _accountText.TryGetValue(provider, out var ac) ? ac : "";
                        });
                        return ("TomorrowAvail", "Лимит исчерпан, восстановится завтра");
                    }
                    if ((int)resp.StatusCode == 503) return ("Error", "Endpoint недоступен (503)");
                    string err = ExtractMessage(content);
                    return ("Error", err.Length > 0 ? err : $"HTTP {(int)resp.StatusCode}");
                }
                if (provider == "google")
                {
                    string key = GetKey("google") ?? "";
                    if (string.IsNullOrEmpty(key)) return ("Error", "Нет ключа Google");
                    string modelId = m.Id.Contains('/') ? m.Id[(m.Id.IndexOf('/') + 1)..] : m.Id;
                    string url = $"https://generativelanguage.googleapis.com/v1beta/models/{modelId}:generateContent?key={key}";
                    var body = JsonSerializer.Serialize(new { contents = new[] { new { parts = new[] { new { text = "ok" } } } } });
                    using var resp = await _http.PostAsync(url, new StringContent(body, Encoding.UTF8, "application/json"));
                    string content = await resp.Content.ReadAsStringAsync();
                    if ((int)resp.StatusCode == 200 && content.Contains("\"candidates\""))
                    {
                        Dispatcher.Invoke(() =>
                        {
                            m.Quota = ""; m.QuotaKnown = false; m.QuotaUsedPercent = 0;
                            m.Account = _accountText.TryGetValue("google", out var ac) ? ac : "";
                        });
                        return ("OK", "");
                    }
                    if (content.Contains("FreeTierError")) return ("FreeOnly", "Только из OpenCode");
                    string err = ExtractMessage(content);
                    return ("Error", err.Length > 0 ? err : $"HTTP {(int)resp.StatusCode}");
                }
                return (m.Verified ? "OK" : "Skip", m.Verified ? "" : "Провайдер не тестируется");
            }
            catch (Exception ex) { return ("Error", ex.Message.Length > 90 ? ex.Message[..90] : ex.Message); }
        }

        private static string ExtractMessage(string content)
        {
            try
            {
                using var doc = JsonDocument.Parse(content);
                if (doc.RootElement.TryGetProperty("error", out var e))
                {
                    if (e.ValueKind == JsonValueKind.String) return e.GetString() ?? "";
                    if (e.TryGetProperty("message", out var msg)) return msg.GetString() ?? "";
                }
            }
            catch { }
            return content.Length > 120 ? content[..120] : content;
        }

        /// <summary>Достаёт момент сброса лимита из тела ошибки (resetsAt/resets_at/resets in), если есть.</summary>
        private static bool TryExtractReset(string content, out string resetText)
        {
            resetText = "";
            try
            {
                using var doc = JsonDocument.Parse(content);
                string? msg = doc.RootElement.GetProperty("error").GetProperty("message").GetString();
                if (msg == null) return false;
                var m = Regex.Match(msg, @"resets(?:At|_at)?[""']?\s*[:=]?\s*([0-9T:\-\.Z]+|[0-9]+h ?[0-9]*m?|\d{1,2}:\d{2})", RegexOptions.IgnoreCase);
                if (m.Success)
                {
                    resetText = m.Groups[1].Value;
                    if (DateTime.TryParse(resetText, null, System.Globalization.DateTimeStyles.AssumeUniversal | System.Globalization.DateTimeStyles.AdjustToUniversal, out var dt))
                        resetText = dt.ToLocalTime().ToString("dd.MM HH:mm");
                    return true;
                }
                var rel = Regex.Match(msg, @"in\s+(\d+)\s*(hour|minute|min|сек)", RegexOptions.IgnoreCase);
                if (rel.Success) { resetText = $"+{rel.Groups[1].Value} {rel.Groups[2].Value}"; return true; }
            }
            catch { }
            return false;
        }

        /// <summary>
        /// Рабочий API-ключ провайдера.
        /// Приоритет: активный ключ из opencode.db (credential, active=1) → auth.json → переменные среды.
        /// GUI OpenCode хранит действующие ключи в opencode.db, а auth.json может содержать устаревший ключ.
        /// </summary>
        private string? GetKey(string provider)
        {
            return GetKeyFromDb(provider) ?? GetKeyFromAuthJson(provider) ?? GetKeyFromEnv(provider);
        }

        private string? GetKeyFromDb(string provider)
        {
            try
            {
                string db = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.UserProfile), ".local", "share", "opencode", "opencode.db");
                if (!File.Exists(db)) return null;
                var csb = new Microsoft.Data.Sqlite.SqliteConnectionStringBuilder
                {
                    DataSource = db,
                    Mode = Microsoft.Data.Sqlite.SqliteOpenMode.ReadOnly,
                    Cache = Microsoft.Data.Sqlite.SqliteCacheMode.Shared
                };
                using var con = new Microsoft.Data.Sqlite.SqliteConnection(csb.ToString());
                con.Open();
                using var cmd = con.CreateCommand();
                // сначала активный ключ, затем любой; значение — JSON {"type":"key","key":"..."}
                cmd.CommandText = "SELECT value FROM credential WHERE integration_id = $p AND value LIKE '%\"type\":\"key\"%' ORDER BY active DESC, time_updated DESC LIMIT 1";
                cmd.Parameters.AddWithValue("$p", provider);
                var val = cmd.ExecuteScalar() as string;
                if (string.IsNullOrEmpty(val)) return null;
                using var doc = JsonDocument.Parse(val);
                if (doc.RootElement.TryGetProperty("key", out var k)) return k.GetString();
            }
            catch (Exception ex) { Log("WARN", $"GetKeyFromDb({provider}): {ex.Message}"); }
            return null;
        }

        /// <summary>Аккаунты всех используемых провайдеров: где лежит ключ, под каким доступом.</summary>
        /// <remarks>Показывается в панели снизу и в колонке «Аккаунт», чтобы было видно,
        /// под каким доступом идёт запрос и куда добавлять деньги. Полный ключ в лог не пишется.</remarks>
        private void LoadAccounts()
        {
            foreach (var p in new[] { "opencode", "opencode-go", "google" })
            {
                string? key = GetKey(p);
                _accountKey[p] = key ?? "";
                _accountText[p] = string.IsNullOrEmpty(key)
                    ? ""   // Нет ключа → колонка «Аккаунт» скроется целиком
                    : $"{MaskKey(key)}  ·  key";
                Log("INFO", $"Account({p}): key present");
            }
            // Аккаунт применим сразу, чтобы колонка не была пустой до первого теста
            foreach (var m in _models)
                m.Account = _accountText.TryGetValue(m.Provider, out var ac) ? ac : "";
        }

        /// <summary>Маска ключа: первые 10 и последние 4 символа.</summary>
        private static string MaskKey(string key)
        {
            if (string.IsNullOrEmpty(key)) return "";
            return key.Length <= 16 ? key[..4] + "…" : key[..10] + "…" + key[^4..];
        }

        /// <summary>Панель аккаунтов под таблицей: под каким доступом идёт работа.</summary>
        private void UpdateAccountPanel()
        {
            try
            {
                var parts = new List<string>();
                foreach (var kv in _accountText)
                {
                    string name = kv.Key switch
                    {
                        "opencode" => "Personal / OpenCode",
                        "opencode-go" => "OpenCode Go",
                        "google" => "Google",
                        _ => kv.Key
                    };
                    string quota = _quotaText.TryGetValue(kv.Key, out var q) && q.Length > 0 ? " | " + q : "";
                    parts.Add($"{name}: {kv.Value}{quota}");
                }
                lblAccounts.Text = "Аккаунты: " + string.Join("   │   ", parts);
            }
            catch (Exception ex) { Log("WARN", $"UpdateAccountPanel: {ex.Message}"); }
        }

        private string? GetKeyFromAuthJson(string provider)
        {
            try
            {
                string auth = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.UserProfile), ".local", "share", "opencode", "auth.json");
                if (File.Exists(auth))
                {
                    using var doc = JsonDocument.Parse(File.ReadAllText(auth));
                    if (doc.RootElement.TryGetProperty(provider, out var p) && p.TryGetProperty("key", out var k))
                        return k.GetString();
                }
            }
            catch { }
            return null;
        }

        private static string? GetKeyFromEnv(string provider)
        {
            string envName = provider switch { "opencode" => "OPENCODE_API_KEY", "opencode-go" => "OPENCODE_GO_API_KEY", "google" => "GOOGLE_API_KEY", _ => provider.ToUpper() + "_API_KEY" };
            return Environment.GetEnvironmentVariable(envName) ?? Environment.GetEnvironmentVariable(envName, EnvironmentVariableTarget.User);
        }

        private async void BtnSwitch_Click(object sender, RoutedEventArgs e)
        {
            var dg = tabControl.SelectedIndex == 0 ? dgAvailable : dgAll;
            if (dg.SelectedItem is not LlmModel sel)
            {
                MessageBox.Show("Выберите LLM из списка.", "Нет выбора", MessageBoxButton.OK, MessageBoxImage.Information);
                return;
            }
            if (sel.Available is not ("Работоспособна" or "Только в OpenCode" or "До завтра"))
            {
                MessageBox.Show($"Модель '{sel.Name}' недоступна: {sel.Reason}", "Недоступна", MessageBoxButton.OK, MessageBoxImage.Error);
                return;
            }
            if (MessageBox.Show($"Переключиться на '{sel.Name}' ({sel.Id})?\nПотребуется перезапуск сессии в OpenCode.",
                    "Подтверждение", MessageBoxButton.YesNo, MessageBoxImage.Question) != MessageBoxResult.Yes) return;
            try
            {
                await SwitchModelAsync(sel.Id);
                _currentModelId = sel.Id;
                BindData();
                MessageBox.Show($"Модель переключена на '{sel.Name}'.\nПерезапустите OpenCode для применения.", "Готово", MessageBoxButton.OK, MessageBoxImage.Information);
            }
            catch (Exception ex)
            {
                MessageBox.Show("Ошибка: " + ex.Message, "Ошибка", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        private async Task SwitchModelAsync(string modelId)
        {
            string path = File.Exists(_userConfigPath) ? _userConfigPath : _projectConfigPath;
            string content = File.ReadAllText(path, Encoding.UTF8);
            content = Regex.Replace(content, "\"model\"\\s*:\\s*\"[^\"]*\"", $"\"model\": \"{modelId}\"");
            content = Regex.Replace(content, "\"small_model\"\\s*:\\s*\"[^\"]*\"", $"\"small_model\": \"{modelId}\"");
            await File.WriteAllTextAsync(path, content, new UTF8Encoding(false));
            Log("INFO", $"Switched model to {modelId} in {path}");
        }

        private void Dg_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            var dg = sender as System.Windows.Controls.DataGrid;
            if (dg?.SelectedItem is LlmModel sel)
            {
                // панель показывает аккаунт выбранной модели + полный ключ по кнопке ниже
                Log("INFO", $"Selected {sel.Id} provider={sel.Provider}");
            }
        }

        /// <summary>Скопировать полный API-ключ провайдера выбранной строки (или первого провайдера).</summary>
        private void BtnCopyKey_Click(object sender, RoutedEventArgs e)
        {
            var dg = tabControl.SelectedIndex == 0 ? dgAvailable : dgAll;
            string provider;
            if (dg.SelectedItem is LlmModel sel)
                provider = sel.Provider;
            else
                provider = _accountKey.ContainsKey("opencode") && _accountKey["opencode"].Length > 0 ? "opencode" : "";
            if (provider.Length > 0 && _accountKey.TryGetValue(provider, out var key) && key.Length > 0)
            {
                try { Clipboard.SetText(key); } catch { }
                // полный ключ в лог и на экран не выводим — только сообщение
                string masked = MaskKey(key);
                MessageBox.Show($"Ключ провайдера {provider} скопирован в буфер.{Environment.NewLine}Счёт/OpenAI-совместимый кабинет: {CabinetHint(provider)}",
                    "Ключ скопирован", MessageBoxButton.OK, MessageBoxImage.Information);
                Log("INFO", $"Key copied for provider={provider} masked={masked}");
            }
            else
            {
                MessageBox.Show("Ключ выбранного провайдера не найден.", "Нет ключа", MessageBoxButton.OK, MessageBoxImage.Warning);
            }
        }

        private static string CabinetHint(string p) => p switch
        {
            "opencode" => "console.opencode.ai (Zen — pay-as-you-go, деньги добавляются там)",
            "opencode-go" => "console.opencode.ai (раздел Go)",
            "google" => "aistudio.google.com",
            _ => "кабинет провайдера",
        };

        private void BtnClose_Click(object sender, RoutedEventArgs e) => Close();
        private void BtnMinimize_Click(object sender, RoutedEventArgs e) => WindowState = WindowState.Minimized;
        private void BtnMaximize_Click(object sender, RoutedEventArgs e) =>
            WindowState = WindowState == WindowState.Maximized ? WindowState.Normal : WindowState.Maximized;

        private void TitleBar_MouseLeftButtonDown(object sender, MouseButtonEventArgs e)
        {
            Log("INFO", $"TitleBar_MouseLeftButtonDown: ClickCount={e.ClickCount}, Source={e.Source?.GetType().Name}, OriginalSource={e.OriginalSource?.GetType().Name}");
            if (e.ClickCount == 2) { BtnMaximize_Click(sender, e); return; }
            try 
            { 
                Log("INFO", "Before DragMove");
                DragMove(); 
                Log("INFO", "After DragMove");
            } 
            catch (Exception ex) { Log("ERROR", $"DragMove failed: {ex.Message}"); }
        }

        private void Window_KeyDown(object sender, KeyEventArgs e) { if (e.Key == Key.Escape) Close(); }

        private void TabControl_SelectionChanged(object sender, SelectionChangedEventArgs e) => HighlightCurrent();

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
        private void Window_SizeChanged(object sender, SizeChangedEventArgs e) => ApplyRoundedRegion();

        private void ApplyRoundedRegion()
        {
            try
            {
                IntPtr hWnd = new WindowInteropHelper(this).Handle;
                if (hWnd == IntPtr.Zero) return;
                int w = (int)ActualWidth, h = (int)ActualHeight;
                if (w <= 0 || h <= 0) return;
                IntPtr hRgn = CreateRoundRectRgn(0, 0, w + 1, h + 1, 30, 30);
                SetWindowRgn(hWnd, hRgn, true);
                DeleteObject(hRgn);
            }
            catch { }
        }
    }
}
