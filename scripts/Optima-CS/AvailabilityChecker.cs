using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net.Http;
using System.Text;
using System.Text.Json;
using System.Threading.Tasks;

namespace Optima
{
    /// <summary>Запись кэша результатов проверки доступности (формат DLLM).</summary>
    public class TestCacheEntry
    {
        public string Status { get; set; } = "";
        public int Code { get; set; }
        public string Reason { get; set; } = "";
        public string TestTime { get; set; } = "";
    }

    /// <summary>
    /// Переоценка доступности моделей реальными HTTP-запросами.
    /// Логика повторяет проверку DLLM (Show-LLMs): opencode → /zen/v1/chat/completions,
    /// opencode-go → /zen/go/v1/chat/completions, google → generateContent.
    /// </summary>
    public static class AvailabilityChecker
    {
        private static readonly HttpClient Http = new() { Timeout = TimeSpan.FromSeconds(40) };

        /// <summary>Кэш результатов — общий с DLLM (temp\llm_test_results.json).</summary>
        public const string CachePath = @"C:\AIS\AI\Prod\temp\llm_test_results.json";

        public static string? GetKey(string provider)
        {
            try
            {
                string auth = Path.Combine(
                    Environment.GetFolderPath(Environment.SpecialFolder.UserProfile),
                    ".local", "share", "opencode", "auth.json");
                if (File.Exists(auth))
                {
                    using var doc = JsonDocument.Parse(File.ReadAllText(auth));
                    if (doc.RootElement.TryGetProperty(provider, out var p) && p.TryGetProperty("key", out var k))
                        return k.GetString();
                }
            }
            catch { /* fallthrough */ }

            string envName = provider switch
            {
                "opencode" => "OPENCODE_API_KEY",
                "opencode-go" => "OPENCODE_GO_API_KEY",
                "google" => "GOOGLE_API_KEY",
                _ => provider.ToUpperInvariant() + "_API_KEY"
            };
            return Environment.GetEnvironmentVariable(envName) ?? Environment.GetEnvironmentVariable(envName, EnvironmentVariableTarget.User);
        }

        public static async Task<(string status, string reason)> TestModel(LlmModel m)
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
                    using var resp = await Http.SendAsync(req);
                    string content = await resp.Content.ReadAsStringAsync();
                    if (content.Contains("FreeTierError")) return ("FreeOnly", "Бесплатно только из OpenCode");
                    if ((int)resp.StatusCode == 200 && content.Contains("\"choices\"")) return ("OK", "");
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
                    using var resp = await Http.PostAsync(url, new StringContent(body, Encoding.UTF8, "application/json"));
                    string content = await resp.Content.ReadAsStringAsync();
                    if ((int)resp.StatusCode == 200 && content.Contains("\"candidates\"")) return ("OK", "");
                    if (content.Contains("FreeTierError")) return ("FreeOnly", "Только из OpenCode");
                    string err = ExtractMessage(content);
                    return ("Error", err.Length > 0 ? err : $"HTTP {(int)resp.StatusCode}");
                }

                return (m.Verified ? "OK" : "Skip", m.Verified ? "" : "Провайдер не тестируется");
            }
            catch (Exception ex)
            {
                return ("Error", ex.Message.Length > 90 ? ex.Message[..90] : ex.Message);
            }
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
            catch { /* fallthrough */ }
            return content.Length > 120 ? content[..120] : content;
        }

        /// <summary>Проверяет все модели (параллельно, до 6 одновременно) и обновляет их статусы.</summary>
        public static async Task<Dictionary<string, TestCacheEntry>> CheckAll(List<LlmModel> models)
        {
            var cache = new Dictionary<string, TestCacheEntry>();
            var sem = new System.Threading.SemaphoreSlim(6);
            var tasks = models.Select(async m =>
            {
                await sem.WaitAsync();
                try
                {
                    var (status, reason) = await TestModel(m);
                    var now = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                    lock (cache)
                    {
                        m.SetAvailability(status, reason);
                        cache[m.Id] = new TestCacheEntry { Status = status, Code = 0, Reason = reason, TestTime = now };
                    }
                }
                finally { sem.Release(); }
            });
            await Task.WhenAll(tasks);
            return cache;
        }

        public static Dictionary<string, TestCacheEntry> LoadCache()
        {
            try
            {
                if (!File.Exists(CachePath)) return new();
                var dict = JsonSerializer.Deserialize<Dictionary<string, TestCacheEntry>>(File.ReadAllText(CachePath, Encoding.UTF8));
                return dict ?? new();
            }
            catch { return new(); }
        }

        public static void SaveCache(Dictionary<string, TestCacheEntry> cache)
        {
            try
            {
                Directory.CreateDirectory(Path.GetDirectoryName(CachePath)!);
                File.WriteAllText(CachePath, JsonSerializer.Serialize(cache, new JsonSerializerOptions { WriteIndented = true }), Encoding.UTF8);
            }
            catch { /* fallthrough */ }
        }

        /// <summary>Применяет кэш к моделям (без live-проверки); для моделей без кэша — статус по verified.</summary>
        public static void ApplyCache(List<LlmModel> models, Dictionary<string, TestCacheEntry> cache)
        {
            foreach (var m in models)
            {
                if (cache.TryGetValue(m.Id, out var e) && !string.IsNullOrEmpty(e.TestTime))
                {
                    m.SetAvailability(e.Status, e.Reason);
                }
                else if (m.Verified)
                {
                    m.SetAvailability("OK", "");
                }
                else
                {
                    m.SetAvailability("Skip", "Не проверено");
                }
            }
        }
    }
}
