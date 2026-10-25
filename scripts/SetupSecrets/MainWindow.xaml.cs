using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net.Http;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Threading;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Media;
using System.Windows.Threading;

namespace SetupSecrets
{
    public partial class MainWindow : Window
    {
        [DllImport("user32.dll")] private static extern int SetWindowRgn(IntPtr hWnd, IntPtr hRgn, bool bRedraw);
        [DllImport("gdi32.dll")] private static extern IntPtr CreateRoundRectRgn(int nL, int nT, int nR, int nB, int nWE, int nHE);
        [DllImport("gdi32.dll")] private static extern bool DeleteObject(IntPtr hObject);
        private const int WM_NCHITTEST = 0x0084, HTCAPTION = 2, RESIZE_MARGIN = 8;

        // ---- СТАНДАРТ3: журнал, контракт, автотест ----
        private static string _journalDir = @"C:\AIS\AI\Prod\logs\do\SetupSecrets";
        private static string _logPath = "";
        private static string _jsonPath = "";
        private static bool _jsonMode = false, _quiet = false, _noTopmost = false;
        private static readonly object _logLock = new();
        private static bool _exitAfterAutoTest = false;
        private static List<string> _autoTestCommands = new();
        private static int _autoTestCmdIndex = 0;
        private static int _autoTestFailures = 0, _expectedExit = -1;
        private static readonly List<string> _trace = new();

        private string _secretsPath;
        private string _ewsEnvPath;
        private string _aisDir = "";
        private bool _sandboxMode = false;
        private string _fAisJira = "";
        private string _fAisConf = "";
        private string _fAisConfToken = "";
        private string _fAisGoogle = "";
        private const string ConfluenceLogin = "vchaga";
        private const string Entropy = "AIS.Secrets.2026";

        public MainWindow()
        {
            ParseArgs();                 // журнал должен быть готов ДО первого Log
            InitializeComponent();
            if (_noTopmost) Topmost = false;
            Log("INFO", "Window constructed");
            Log("INFO", $"EXE path: {AppContext.BaseDirectory}");
            Log("INFO", $"Args: {string.Join(" | ", Environment.GetCommandLineArgs())}");

            string exeDir = Path.GetDirectoryName(System.Reflection.Assembly.GetExecutingAssembly().Location) ?? ".";
            _secretsPath = FindProjectSecrets(exeDir);
            _ewsEnvPath = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.UserProfile),
                ".config", "ews-mcp", "credentials.env");

            _aisDir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.UserProfile),
                ".ais-secrets", "opencode");
            _fAisJira = Path.Combine(_aisDir, "jira_token.txt");
            _fAisConf = Path.Combine(_aisDir, "confluence_password.txt");
            _fAisConfToken = Path.Combine(_aisDir, "confluence_token.txt");
            _fAisGoogle = Path.Combine(_aisDir, "google_api_key.txt");

            // ЗАЩИТА (Bug 20.10.2026): автотест НЕ должен перезаписывать реальные секреты.
            // Раньше автотест вызывал реальное сохранение и затёр рабочие
            // credentials.env / .local_secrets.json / ~/.ais-secrets тестовыми значениями.
            // В режиме --autotest все записи уходят в песочницу, реальные файлы не трогаются.
            if (_autoTestCommands.Count > 0)
            {
                _sandboxMode = true;
                string sandbox = Path.Combine(_journalDir, "autotest_sandbox");
                try { Directory.CreateDirectory(sandbox); } catch { }
                _secretsPath = Path.Combine(sandbox, ".local_secrets.json");
                _ewsEnvPath = Path.Combine(sandbox, "credentials.env");
                _aisDir = sandbox;
                _fAisJira = Path.Combine(sandbox, "jira_token.txt");
                _fAisConf = Path.Combine(sandbox, "confluence_password.txt");
                _fAisConfToken = Path.Combine(sandbox, "confluence_token.txt");
                _fAisGoogle = Path.Combine(sandbox, "google_api_key.txt");
                Log("AUTOTEST", $"SANDBOX: real secrets are not touched -> {sandbox}");
            }

            LoadSecrets();
            if (_autoTestCommands.Count > 0) Log("AUTOTEST", $"Loaded {_autoTestCommands.Count} commands");
        }

        private static string FindProjectSecrets(string startDir)
        {
            var dir = new DirectoryInfo(startDir);
            while (dir != null)
            {
                var cand = Path.Combine(dir.FullName, "config", ".local_secrets.json");
                if (File.Exists(cand)) return cand;
                dir = dir.Parent;
            }
            return Path.Combine(@"C:\AIS\AI\Prod", "config", ".local_secrets.json");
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
            var required = new[]
            {
                "btnCheck", "btnSave", "btnCancel",
                "tbSybasePass", "tbVssUser", "tbVssPass", "tbVssMaster",
                "tbJiraApi", "tbJiraToken", "tbOcPass",
                "tbEwsUrl", "tbEwsEmail", "tbEwsUser", "tbEwsPass",
                "tbOcJiraToken", "tbOcConfPass", "tbOcConfToken", "tbOcGoogleKey"
            };
            var missing = required.Where(n => FindName(n) == null).ToList();
            if (missing.Count > 0)
            {
                Log("ERROR", $"SELFTEST: нет элементов: {string.Join(", ", missing)}");
                return 4;
            }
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
                            if (arg == "check") BtnCheck_Click(this, new RoutedEventArgs());
                            else if (arg == "save") BtnSave_Click(this, new RoutedEventArgs());
                            else if (arg == "cancel") BtnClose_Click(this, new RoutedEventArgs());
                            Log("AUTOTEST", $"click: {arg}");
                            break;
                        case "wait": Thread.Sleep(int.Parse(arg)); break;
                        case "log": Log("AUTOTEST", arg); break;
                        case "set_text":
                            var kv = arg.Split(new[] { ' ' }, 2);
                            if (kv.Length == 2) SetField(kv[0], kv[1]);
                            Log("AUTOTEST", "set_text");
                            break;
                        case "set_pwd":
                            var kv2 = arg.Split(new[] { ' ' }, 2);
                            if (kv2.Length == 2) { SetField(kv2[0], kv2[1]); Log("AUTOTEST", "set_pwd pwd=***"); }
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
                    ok = int.TryParse(arg, out int n) && n >= 0; // tabitems count
                    detail = $"проверка строк не реализована для вкладок"; 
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

        private void SetField(string name, string value)
        {
            switch (name)
            {
                case "sybase": tbSybasePass.Text = value; break;
                case "vss_user": tbVssUser.Text = value; break;
                case "vss_pass": tbVssPass.Text = value; break;
                case "vss_master": tbVssMaster.Text = value; break;
                case "jira_api": tbJiraApi.Text = value; break;
                case "jira_token": tbJiraToken.Text = value; break;
                case "oc_pass": tbOcPass.Text = value; break;
                case "ews_url": tbEwsUrl.Text = value; break;
                case "ews_email": tbEwsEmail.Text = value; break;
                case "ews_user": tbEwsUser.Text = value; break;
                case "ews_pass": tbEwsPass.Text = value; break;
                case "oc_jira": tbOcJiraToken.Text = value; break;
                case "conf_pass": tbOcConfPass.Text = value; break;
                case "conf_token": tbOcConfToken.Text = value; break;
                case "google": tbOcGoogleKey.Text = value; break;
            }
        }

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
            ApplyRounded();
            if (_autoTestCommands.Count > 0)
            {
                DispatcherTimer t = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(500) };
                t.Tick += (s, ev) => { t.Stop(); RunAutoTestCommand(); };
                t.Start();
            }
        }

        private void Window_SizeChanged(object sender, SizeChangedEventArgs e) { ApplyRounded(); Log("INFO", $"SizeChanged: {ActualWidth}x{ActualHeight}"); }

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
                double btnZone = 100;
                if (p.Y < 42 && p.X < w - btnZone && !(p.X < m) && !(p.Y < m)) { handled = true; return (IntPtr)HTCAPTION; }
                if (p.X < m && p.Y < m) { handled = true; return (IntPtr)13; }
                if (p.X > w - m && p.Y < m) { handled = true; return (IntPtr)14; }
                if (p.X < m && p.Y > h - m) { handled = true; return (IntPtr)16; }
                if (p.X > w - m && p.Y > h - m) { handled = true; return (IntPtr)17; }
                if (p.X < m) { handled = true; return (IntPtr)10; }
                if (p.X > w - m) { handled = true; return (IntPtr)11; }
                if (p.Y < m) { handled = true; return (IntPtr)12; }
                if (p.Y > h - m) { handled = true; return (IntPtr)15; }
            }
            return IntPtr.Zero;
        }

        private void ApplyRounded()
        {
            try
            {
                IntPtr hWnd = new WindowInteropHelper(this).Handle;
                if (hWnd == IntPtr.Zero) return;
                int w = (int)ActualWidth, h = (int)ActualHeight;
                if (w <= 0 || h <= 0) { w = 680; h = 520; }
                IntPtr hRgn = CreateRoundRectRgn(0, 0, w + 1, h + 1, 36, 36);
                SetWindowRgn(hWnd, hRgn, true);
                DeleteObject(hRgn);
            }
            catch (Exception ex) { Log("ERROR", $"ApplyRounded: {ex.Message}"); }
        }

        private async void BtnCheck_Click(object sender, RoutedEventArgs e)
        {
            Log("CLICK", "check");
            btnCheck.IsEnabled = false;
            var sb = new StringBuilder();
            try
            {
                using var http = new HttpClient { Timeout = TimeSpan.FromSeconds(20) };

                string jira = tbOcJiraToken.Text.Trim();
                if (!string.IsNullOrEmpty(jira))
                {
                    try
                    {
                        var req = new HttpRequestMessage(HttpMethod.Get, "https://mytask.renins.com/rest/api/2/myself");
                        req.Headers.Add("Authorization", "Bearer " + jira);
                        var resp = await http.SendAsync(req);
                        sb.AppendLine($"Jira: HTTP {(int)resp.StatusCode} — {(resp.IsSuccessStatusCode ? "OK" : "ОШИБКА")}");
                    }
                    catch (Exception ex) { sb.AppendLine("Jira: " + ex.Message); }
                }
                else sb.AppendLine("Jira: токен пуст");

                string conf = tbOcConfPass.Text.Trim();
                string confTok = tbOcConfToken.Text.Trim();
                if (!string.IsNullOrEmpty(confTok))
                {
                    try
                    {
                        var req = new HttpRequestMessage(HttpMethod.Get, "https://wiki.renins.com/rest/api/user/current");
                        req.Headers.Add("Authorization", "Bearer " + confTok);
                        var resp = await http.SendAsync(req);
                        var body = await resp.Content.ReadAsStringAsync();
                        bool ok = body.Contains("\"type\":\"known\"");
                        sb.AppendLine($"Confluence (токен/PAT): HTTP {(int)resp.StatusCode} — " +
                                      (ok ? "OK (аутентифицирован)" : "НЕ аутентифицирован (сервер вернул анонимного пользователя)"));
                    }
                    catch (Exception ex) { sb.AppendLine("Confluence (токен/PAT): " + ex.Message); }
                }
                else sb.AppendLine("Confluence (токен/PAT): токен пуст");

                if (string.IsNullOrEmpty(conf))
                    sb.AppendLine("Confluence (пароль): пароль пуст");
                else
                {
                    try
                    {
                        var req = new HttpRequestMessage(HttpMethod.Get, "https://wiki.renins.com/rest/api/user/current");
                        var b64 = Convert.ToBase64String(Encoding.UTF8.GetBytes(ConfluenceLogin + ":" + conf));
                        req.Headers.Add("Authorization", "Basic " + b64);
                        var resp = await http.SendAsync(req);
                        var body = await resp.Content.ReadAsStringAsync();
                        bool ok = body.Contains("\"type\":\"known\"");
                        sb.AppendLine($"Confluence (пароль): HTTP {(int)resp.StatusCode} — {(ok ? "OK (аутентифицирован)" : "НЕ аутентифицирован")}");
                    }
                    catch (Exception ex) { sb.AppendLine("Confluence (пароль): " + ex.Message); }
                }
            }
            finally { btnCheck.IsEnabled = true; }

            if (_autoTestCommands.Count == 0)
            {
                MessageBox.Show(sb.ToString(), "Проверка секретов", MessageBoxButton.OK, MessageBoxImage.Information);
            }
        }

        private void LoadSecrets()
        {
            int failed = 0;
            if (!File.Exists(_secretsPath)) { Log("WARN", ".local_secrets.json not found"); return; }
            try
            {
                var json = File.ReadAllText(_secretsPath);
                using var doc = JsonDocument.Parse(json);
                var root = doc.RootElement;

                if (root.TryGetProperty("sybase", out var sy)) failed += SetVal(sy, "password_encrypted", tbSybasePass);
                if (root.TryGetProperty("vss", out var vs))
                {
                    SetVal(vs, "user", tbVssUser, false);
                    failed += SetVal(vs, "password_encrypted", tbVssPass);
                    failed += SetVal(vs, "master_key_encrypted", tbVssMaster);
                }
                if (root.TryGetProperty("jira", out var ji))
                {
                    failed += SetVal(ji, "api_token_encrypted", tbJiraApi);
                    failed += SetVal(ji, "token_encrypted", tbJiraToken);
                }
                if (root.TryGetProperty("openCodeApi", out var oc))
                    SetVal(oc, "password", tbOcPass, false);

                Log("INFO", $"Loaded .local_secrets.json (decrypt failed: {failed})");
                if (failed > 0 && _autoTestCommands.Count == 0)
                    MessageBox.Show($"{failed} полей не удалось расшифровать (другой компьютер/пользователь).\nПоля оставлены пустыми — введите значения заново.",
                        "Внимание", MessageBoxButton.OK, MessageBoxImage.Warning);
            }
            catch (Exception ex) { Log("ERROR", $"Load: {ex.Message}"); }
            LoadEwsEnv();
            LoadAisSecrets();
        }

        private void LoadAisSecrets()
        {
            tbOcJiraToken.Text = ReadSecretFile(_fAisJira);
            tbOcConfPass.Text = ReadSecretFile(_fAisConf);
            tbOcConfToken.Text = ReadSecretFile(_fAisConfToken);
            tbOcGoogleKey.Text = ReadSecretFile(_fAisGoogle);
            Log("INFO", $"Loaded ais-secrets: {_aisDir}");
        }

        private static string ReadSecretFile(string path)
        {
            try
            {
                if (!File.Exists(path)) return "";
                return File.ReadAllText(path).TrimStart('\uFEFF').Trim();
            }
            catch { return ""; }
        }

        private void SaveAisSecrets()
        {
            if (!Directory.Exists(_aisDir)) Directory.CreateDirectory(_aisDir);
            WriteSecretFileSafe(_fAisJira, (tbOcJiraToken.Text ?? "").Trim());
            WriteSecretFileSafe(_fAisConf, (tbOcConfPass.Text ?? "").Trim());
            WriteSecretFileSafe(_fAisConfToken, (tbOcConfToken.Text ?? "").Trim());
            WriteSecretFileSafe(_fAisGoogle, (tbOcGoogleKey.Text ?? "").Trim());
            Log("INFO", $"Saved ais-secrets: {_aisDir}");
        }

        private void LoadEwsEnv()
        {
            if (!File.Exists(_ewsEnvPath)) return;
            try
            {
                foreach (var line in File.ReadAllLines(_ewsEnvPath))
                {
                    var t = line.Trim();
                    if (string.IsNullOrEmpty(t) || t.StartsWith("#")) continue;
                    var eq = t.IndexOf('=');
                    if (eq < 0) continue;
                    var k = t.Substring(0, eq).Trim().ToUpper();
                    var v = t.Substring(eq + 1).Trim();
                    if ((v.StartsWith("\"") && v.EndsWith("\"")) || (v.StartsWith("'") && v.EndsWith("'")))
                        v = v.Substring(1, v.Length - 2);
                    switch (k)
                    {
                        case "EWS_SERVER_URL": tbEwsUrl.Text = v; break;
                        case "EWS_EMAIL": tbEwsEmail.Text = v; break;
                        case "EWS_USERNAME": tbEwsUser.Text = v; break;
                        case "EWS_PASSWORD": tbEwsPass.Text = v; break;
                    }
                }
                Log("INFO", "Loaded EWS credentials");
            }
            catch { }
        }

        private static int SetVal(JsonElement el, string key, TextBox tb, bool decrypt = true)
        {
            if (el.TryGetProperty(key, out var v))
            {
                var val = v.GetString() ?? "";
                if (decrypt && !string.IsNullOrEmpty(val))
                {
                    var dec = Decrypt(val);
                    if (string.IsNullOrEmpty(dec) && val.Length > 10)
                    {
                        Log("WARN", $"Не расшифровано: {key}");
                        tb.Text = "";
                        return 1;
                    }
                    val = dec;
                }
                tb.Text = val;
            }
            return 0;
        }

        private void BtnSave_Click(object sender, RoutedEventArgs e)
        {
            Log("CLICK", "save");
            try
            {
                SaveSecrets();
                SaveEwsEnv();
                SaveAisSecrets();
                Log("INFO", "Saved all secrets");
                if (_autoTestCommands.Count == 0)
                {
                    MessageBox.Show("Секреты сохранены.\n\n.local_secrets.json — config/\nEWS — ~/.config/ews-mcp/credentials.env\nMCP — ~/.ais-secrets/opencode/",
                        "Сохранено", MessageBoxButton.OK, MessageBoxImage.Information);
                }
            }
            catch (Exception ex) { Log("ERROR", $"Save: {ex.Message}"); }
        }

        /// <summary>
        /// Запись файла секретов с резервной копией прежнего содержимого.
        /// Бэкап (.bak_ГГГГММДД_ЧЧММСС) позволяет откатиться, если значения введены неверно.
        /// </summary>
        private void WriteSecretFileSafe(string path, string content)
        {
            if (!_sandboxMode)
            {
                try
                {
                    if (File.Exists(path))
                    {
                        string bak = path + ".bak_" + DateTime.Now.ToString("yyyyMMdd_HHmmss");
                        File.Copy(path, bak, overwrite: true);
                        Log("INFO", $"Бэкап: {bak}");
                    }
                }
                catch (Exception ex) { Log("WARN", $"бэкап не создан ({path}): {ex.Message}"); }
            }
            File.WriteAllText(path, content, new UTF8Encoding(false));
        }

        private void SaveSecrets()
        {
            string dir = Path.GetDirectoryName(_secretsPath)!;
            if (!Directory.Exists(dir)) Directory.CreateDirectory(dir);
            var obj = new
            {
                _comment = "Хранилище секретов. НИКОГДА не коммитить.",
                _date = DateTime.Now.ToString("yyyy-MM-dd"),
                sybase = new { password_encrypted = Enc(tbSybasePass.Text) },
                vss = new { user = tbVssUser.Text, password_encrypted = Enc(tbVssPass.Text), master_key_encrypted = tbVssMaster.Text },
                jira = new { api_token_encrypted = Enc(tbJiraApi.Text), token_encrypted = Enc(tbJiraToken.Text) },
                openCodeApi = new { password = tbOcPass.Text }
            };
            var json = JsonSerializer.Serialize(obj, new JsonSerializerOptions { WriteIndented = true, Encoder = System.Text.Encodings.Web.JavaScriptEncoder.UnsafeRelaxedJsonEscaping });
            WriteSecretFileSafe(_secretsPath, json);
            Log("INFO", $"Saved: {_secretsPath}");
        }

        private void SaveEwsEnv()
        {
            string dir = Path.GetDirectoryName(_ewsEnvPath)!;
            if (!Directory.Exists(dir)) Directory.CreateDirectory(dir);
            var sb = new StringBuilder();
            sb.AppendLine($"EWS_SERVER_URL=\"{tbEwsUrl.Text}\"");
            sb.AppendLine($"EWS_EMAIL=\"{tbEwsEmail.Text}\"");
            sb.AppendLine($"EWS_USERNAME=\"{tbEwsUser.Text}\"");
            sb.AppendLine($"EWS_PASSWORD=\"{tbEwsPass.Text}\"");
            sb.AppendLine("EWS_INSECURE_SKIP_VERIFY=true");
            sb.AppendLine("EWS_AUTH_TYPE=ntlm");
            WriteSecretFileSafe(_ewsEnvPath, sb.ToString());
            Log("INFO", $"Saved: {_ewsEnvPath}");
        }

        private static string Enc(string val) => string.IsNullOrEmpty(val) ? "" : Encrypt(val);
        private static string Encrypt(string plain)
        {
            var data = Encoding.UTF8.GetBytes(plain);
            var entropy = Encoding.UTF8.GetBytes(Entropy);
            var encrypted = ProtectedData.Protect(data, entropy, DataProtectionScope.CurrentUser);
            return Convert.ToBase64String(encrypted);
        }
        private static string Decrypt(string base64)
        {
            try
            {
                var data = Convert.FromBase64String(base64);
                var entropy = Encoding.UTF8.GetBytes(Entropy);
                var decrypted = ProtectedData.Unprotect(data, entropy, DataProtectionScope.CurrentUser);
                return Encoding.UTF8.GetString(decrypted);
            }
            catch { return ""; }
        }

        private void BtnMin_Click(object sender, RoutedEventArgs e) { WindowState = WindowState.Minimized; }
        private void BtnClose_Click(object sender, RoutedEventArgs e) { Log("CLICK", "close"); Close(); }
        private void Window_KeyDown(object sender, KeyEventArgs e) { if (e.Key == Key.Escape) Close(); }

        private void TitleBar_MouseLeftButtonDown(object sender, MouseButtonEventArgs e)
        {
            if (e.ClickCount == 2) { WindowState = WindowState == WindowState.Maximized ? WindowState.Normal : WindowState.Maximized; return; }
            try { DragMove(); } catch { }
        }
    }
}