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
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Media;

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
        private string _projectRoot = "";
        private string _userConfigPath = "";
        private string _projectConfigPath = "";
        private string _catalogPath = "";
        private string _cachePath = "";
        private string _currentModelId = "";
        private static readonly string _logPath = Path.Combine(
            AppContext.BaseDirectory,
            $"tech_journal_{DateTime.Now:yyyyMMdd_HHmmss}.log");

        private static readonly string[] SortFields = { "Название", "Провайдер", "Группа", "Цена", "PB", "SQL", "PROD", "Изображения", "Код", "Рассуждение", "Статус", "ID модели" };

        public MainWindow()
        {
            InitializeComponent();
            Log("INFO", "Window constructed");
            DetectPaths();
            LoadCatalog();      // сначала каталог, затем аккаунты (они проставляются в строки)
            LoadAccounts();
            LoadCurrentModel();
            LoadCache();
            LoadQuotaFromCache();
            SetupSortCombos();
            ApplyVerificationDefaults();
            BindData();
            ApplyColumnVisibility();
            UpdateAccountPanel();
        }

        // ---------- accounts (для понимания, куда добавлять деньги) ----------
        // тело метода LoadAccounts() — ниже, рядом с GetKeyFromDb

        // ---------- logging ----------
        private static void Log(string level, string msg)
        {
            try { File.AppendAllText(_logPath, $"[{DateTime.Now:HH:mm:ss}] [{level}] {msg}{Environment.NewLine}", Encoding.UTF8); } catch { }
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
                Directory.CreateDirectory(Path.GetDirectoryName(_cachePath)!);
                File.WriteAllText(_cachePath, JsonSerializer.Serialize(_cache, new JsonSerializerOptions { WriteIndented = true }), Encoding.UTF8);
            }
            catch (Exception ex) { Log("ERROR", $"SaveCache: {ex.Message}"); }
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
                default: m.Available = "Недоступна"; m.Reason = reason; m.LastTested = age; break;
            }
        }

        // ---------- UI ----------
        private void SetupSortCombos()
        {
            foreach (var cb in new[] { cmbSort1, cmbSort2, cmbSort3 })
            {
                cb.ItemsSource = SortFields;
                cb.SelectedIndex = cb == cmbSort1 ? 3 : (cb == cmbSort2 ? 4 : 5); // Цена, PB, SQL
            }
            foreach (var db in new[] { cmbDir1, cmbDir2, cmbDir3 }) { db.ItemsSource = new[] { "↑", "↓" }; db.SelectedIndex = 0; }
        }

        private static bool IsAvailable(LlmModel m) => m.Available is "Работоспособна" or "Только в OpenCode" or "До завтра";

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
            "Цена" or "Price" => m => PriceRank(m.Price),
            "PB" or "PbRating" => m => m.PbRating,
            "SQL" or "SqlRating" => m => m.SqlRating,
            "PROD" or "ProdUsage" => m => m.ProdUsage,
            "Изображения" or "HasImage" => m => m.HasImage ? 0 : 1,
            "Код" or "HasCode" => m => m.HasCode ? 0 : 1,
            "Рассуждение" or "Reasoning" => m => ReasoningRank(m.Reasoning),
            "Статус" or "Available" => m => m.Available,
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
            "Available" => "Статус", _ => path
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
            bool available = m.Available is "Работоспособна" or "Только в OpenCode" or "До завтра";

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
        private void BtnSort_Click(object sender, RoutedEventArgs e) => BindData();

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
            Log("CLICK", "test");
            btnTest.IsEnabled = false; btnSwitch.IsEnabled = false;
            btnTest.Content = "Проверка...";
            pbTest.Visibility = Visibility.Visible; pbTest.Minimum = 0; pbTest.Maximum = _models.Count; pbTest.Value = 0;
            pbTest.Maximum = _models.Count;

            // Сначала — остаток лимита (для Go /usage; Zen API лимита не даёт)
            var (qg, qgUsed, qgKnown) = await FetchQuotaAsync("opencode-go");
            var (qz, qzUsed, qzKnown) = await FetchQuotaAsync("opencode");
            if (qgKnown) { _quotaText["opencode-go"] = qg; _quotaPct["opencode-go"] = qgUsed; }
            else { _quotaText.Remove("opencode-go"); _quotaPct.Remove("opencode-go"); }
            if (qzKnown) { _quotaText["opencode"] = qz; _quotaPct["opencode"] = qzUsed; }
            else { _quotaText.Remove("opencode"); _quotaPct.Remove("opencode"); }
            Log("INFO", $"Quota go='{qg}' used={qgUsed}%");

            int done = 0;
            var sem = new System.Threading.SemaphoreSlim(6);
            var tasks = _models.Select(async m =>
            {
                await sem.WaitAsync();
                try
                {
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
                        done++; pbTest.Value = done; lblInfo.Text = $"Проверено {done}/{_models.Count}...";
                    });
                }
                finally { sem.Release(); }
            });
            await Task.WhenAll(tasks);

            SaveCache();
            BindData();
            UpdateAccountPanel();
            ApplyColumnVisibility();
            pbTest.Visibility = Visibility.Collapsed;
            btnTest.Content = "Проверить все"; btnTest.IsEnabled = true; btnSwitch.IsEnabled = true;
            Log("INFO", "Test all done");
        }

        /// <summary>Остаток лимита по провайдеру opencode-go (ответ /zen/go/v1/usage).</summary>
        /// <remarks>Возвращает текст вида «остаток: час 26% | неделя 59% | мес 30% (сброс 22.10)».
        /// Для opencode (pay-as-you-go) API лимита не отдаёт — пустой текст.</remarks>
        /// <summary>Текст остатка + израсходованный % (rolling) по провайдеру из /zen/go/v1/usage.</summary>
        private async Task<(string text, int usedPct, bool known)> FetchQuotaAsync(string provider)
        {
            try
            {
                string? key = GetKey(provider) ?? GetKey("opencode");
                if (string.IsNullOrEmpty(key)) return ("", -1, false);
                string url = provider == "opencode-go"
                    ? "https://opencode.ai/zen/go/v1/usage"
                    : "https://opencode.ai/zen/v1/usage";
                using var req = new HttpRequestMessage(HttpMethod.Get, url);
                req.Headers.Add("Authorization", "Bearer " + key);
                req.Headers.Add("User-Agent", "opencode/1.17.15");
                using var resp = await _http.SendAsync(req);
                string content = await resp.Content.ReadAsStringAsync();
                if ((int)resp.StatusCode != 200) return ("", -1, false);
                using var doc = JsonDocument.Parse(content);
                if (!doc.RootElement.TryGetProperty("usage", out var usage)) return ("", -1, false);
                var parts = new List<string>();
                int rollingUsed = -1;
                foreach (var (label, name) in new[] { ("час", "rolling"), ("неделя", "weekly"), ("месяц", "monthly") })
                {
                    if (usage.TryGetProperty(name, out var w) &&
                        w.TryGetProperty("percent", out var pct))
                    {
                        int used = pct.GetInt32();
                        if (name == "rolling") rollingUsed = used;
                        parts.Add($"{label} ост.{100 - used}%");
                        if (w.TryGetProperty("resetsAt", out var rs) && name != "rolling" &&
                            DateTime.TryParse(rs.GetString(), out var rt))
                            parts[^1] += $" (сброс {rt:dd.MM})";
                    }
                }
                return parts.Count > 0
                    ? ("остаток " + string.Join(" · ", parts), Math.Max(0, Math.Min(100, rollingUsed < 0 ? 0 : rollingUsed)), true)
                    : ("", -1, false);
            }
            catch (Exception ex) { Log("WARN", $"FetchQuota({provider}): {ex.Message[..Math.Min(80, ex.Message.Length)]}"); return ("", -1, false); }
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
                        // У free-моделей Zen API остаток лимита не сообщает (проверено 01.10.2026) —
                        // серый пустой ПБ; лимит виден внутри самого OpenCode и на console.opencode.ai
                        string freeQuota = _quotaText.TryGetValue(provider, out var fq) ? fq : "";
                        Dispatcher.Invoke(() =>
                        {
                            m.Quota = freeQuota;
                            m.QuotaKnown = false;
                            m.QuotaUsedPercent = 0;
                            m.Account = _accountText.TryGetValue(provider, out var ac) ? ac : "";
                        });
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
            if (e.ClickCount == 2) { BtnMaximize_Click(sender, e); return; }
            try { DragMove(); } catch { }
        }

        private void Window_KeyDown(object sender, KeyEventArgs e) { if (e.Key == Key.Escape) Close(); }

        private void TabControl_SelectionChanged(object sender, SelectionChangedEventArgs e) => HighlightCurrent();

        private void Window_Loaded(object sender, RoutedEventArgs e) => ApplyRoundedRegion();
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
