using System;
using System.Collections.Generic;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Text.Json;

namespace Show_TimeFIX
{
    public class JiraIssue
    {
        public string Key { get; set; } = "";
        public string Summary { get; set; } = "";
        public string StatusName { get; set; } = "";
        public string StatusCategory { get; set; } = "";
        public string PriorityName { get; set; } = "";
        public string IssueType { get; set; } = "";
        public long RemainingSeconds { get; set; } = -1;
        public long SpentSeconds { get; set; }
        public string Url { get; set; } = "";
        public double RemainingHours => RemainingSeconds >= 0 ? RemainingSeconds / 3600.0 : -1;
    }

    public class JiraWorklog
    {
        public string Id { get; set; } = "";
        public string Started { get; set; } = "";
        public long Seconds { get; set; }
        public string Comment { get; set; } = "";
        public string Author { get; set; } = "";
        /// <summary>Логин автора (author.name) — для точного сравнения с текущим пользователем.</summary>
        public string AuthorLogin { get; set; } = "";
    }

    /// <summary>Клиент Jira REST API v2 (чтение задач/worklog'ов; запись — отдельным методом).</summary>
    public class JiraService
    {
        private readonly HttpClient _http;
        public string BaseUrl { get; }
        public string LastError { get; private set; } = "";
        public bool HasToken { get; }

        public JiraService(string baseUrl, string? token)
        {
            BaseUrl = (baseUrl ?? "").TrimEnd('/');
            HasToken = !string.IsNullOrEmpty(token);
            _http = new HttpClient { Timeout = TimeSpan.FromSeconds(30) };
            if (HasToken)
                _http.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", token);
            _http.DefaultRequestHeaders.Accept.ParseAdd("application/json");
        }

        public static JiraService FromSettings(AppSettings s) => new(s.JiraUrl, SecretsStore.JiraToken());

        public List<JiraIssue> SearchIssues(string jql, int max = 50)
        {
            var url = $"{BaseUrl}/rest/api/2/search?maxResults={max}" +
                      "&fields=summary,status,priority,issuetype,project,timetracking" +
                      "&jql=" + Uri.EscapeDataString(jql);
            var doc = GetJson(url);
            var list = new List<JiraIssue>();
            if (doc.TryGetProperty("issues", out var issues))
                foreach (var it in issues.EnumerateArray())
                    list.Add(ParseIssue(it));
            return list;
        }

        public JiraIssue? GetIssue(string key)
        {
            var url = $"{BaseUrl}/rest/api/2/issue/{key}?fields=summary,status,priority,issuetype,project,timetracking";
            var doc = GetJson(url);
            var issue = ParseIssue(doc);
            return string.IsNullOrEmpty(issue.Key) ? null : issue;
        }

        public List<JiraWorklog> GetWorklogs(string key)
        {
            var url = $"{BaseUrl}/rest/api/2/issue/{key}/worklog?maxResults=1000";
            var doc = GetJson(url);
            var list = new List<JiraWorklog>();
            if (doc.TryGetProperty("worklogs", out var wls))
                foreach (var w in wls.EnumerateArray())
                    list.Add(new JiraWorklog
                    {
                        Id = GetStr(w, "id"),
                        Started = GetStr(w, "started"),
                        Seconds = GetLong(w, "timeSpentSeconds"),
                        Comment = GetStr(w, "comment"),
                        Author = w.TryGetProperty("author", out var au) ? GetStr(au, "displayName") : "",
                        AuthorLogin = w.TryGetProperty("author", out var au2) ? GetStr(au2, "name") : ""
                    });
            return list;
        }

        private string? _myDisplay;
        private string? _myLogin;
        private bool _myResolved;

        /// <summary>Текущий пользователь Jira (лениво, один запрос /rest/api/2/myself).</summary>
        public (string Display, string Login) Myself()
        {
            if (_myResolved) return (_myDisplay ?? "", _myLogin ?? "");
            _myResolved = true;
            _myDisplay = ""; _myLogin = "";
            try
            {
                var doc = GetJson($"{BaseUrl}/rest/api/2/myself");
                _myDisplay = GetStr(doc, "displayName");
                _myLogin = GetStr(doc, "name");
            }
            catch { /* останется пусто — фильтр не применяется (см. IsMine) */ }
            return (_myDisplay ?? "", _myLogin ?? "");
        }

        /// <summary>
        /// Запись принадлежит текущему пользователю — именно так считает дашборд Jira
        /// «Учет времени» («Отчёт по &lt;пользователь&gt;»). JQL worklogAuthor находит ЗАДАЧИ,
        /// где я что-то списал, но worklog'и этих задач возвращаются ВСЕМЕ; без этой проверки
        /// в итог попадало время коллег (дефект 08.10.2026: 25,1 ч вместо 3 ч за 05.10.2026).
        /// Если текущего пользователя определить не удалось — ничего не отфильтровываем
        /// (лучше показать лишнее, чем показать ноль).
        /// </summary>
        public bool IsMine(JiraWorklog w)
        {
            if (w == null) return false;
            var (display, login) = Myself();
            if (display.Length == 0 && login.Length == 0) return true;
            return IsSameAuthor(w.Author, w.AuthorLogin, display, login);
        }

        /// <summary>Чистое сравнение автора записи с текущим пользователем (совпадение по имени или логину).</summary>
        public static bool IsSameAuthor(string authorDisplay, string authorLogin,
                                       string myDisplay, string myLogin)
        {
            if (!string.IsNullOrWhiteSpace(authorDisplay) && !string.IsNullOrWhiteSpace(myDisplay) &&
                string.Equals(authorDisplay.Trim(), myDisplay.Trim(), StringComparison.OrdinalIgnoreCase))
                return true;
            if (!string.IsNullOrWhiteSpace(authorLogin) && !string.IsNullOrWhiteSpace(myLogin) &&
                string.Equals(authorLogin.Trim(), myLogin.Trim(), StringComparison.OrdinalIgnoreCase))
                return true;
            return false;
        }

        /// <summary>Worklog'и задачи, оставленные ТОЛЬКО текущим пользователем.</summary>
        public List<JiraWorklog> GetMyWorklogs(string key)
        {
            var res = new List<JiraWorklog>();
            foreach (var w in GetWorklogs(key))
                if (IsMine(w)) res.Add(w);
            return res;
        }

        /// <summary>Создать worklog. Возвращает id созданной записи или null (ошибка в LastError).</summary>
        public string? AddWorklog(string key, DateTime started, int seconds, string comment)
        {
            LastError = "";
            try
            {
                var url = $"{BaseUrl}/rest/api/2/issue/{key}/worklog";
                var payload = JsonSerializer.Serialize(new
                {
                    comment = comment ?? "",
                    started = TimeUtil.FormatStarted(started),
                    timeSpentSeconds = seconds
                });
                using var content = new StringContent(payload, System.Text.Encoding.UTF8, "application/json");
                var resp = _http.PostAsync(url, content).GetAwaiter().GetResult();
                var text = resp.Content.ReadAsStringAsync().GetAwaiter().GetResult();
                if (!resp.IsSuccessStatusCode)
                {
                    LastError = $"HTTP {(int)resp.StatusCode}: {Trim(text)}";
                    return null;
                }
                using var doc = JsonDocument.Parse(text);
                return doc.RootElement.TryGetProperty("id", out var id) ? id.GetString() : null;
            }
            catch (Exception ex)
            {
                LastError = ex.Message;
                return null;
            }
        }

        /// <summary>Удалить worklog (для отката/исправления). true — удалено.</summary>
        public bool DeleteWorklog(string key, string worklogId)
        {
            LastError = "";
            try
            {
                var url = $"{BaseUrl}/rest/api/2/issue/{key}/worklog/{worklogId}";
                var resp = _http.DeleteAsync(url).GetAwaiter().GetResult();
                if (!resp.IsSuccessStatusCode)
                {
                    LastError = $"HTTP {(int)resp.StatusCode}";
                    return false;
                }
                return true;
            }
            catch (Exception ex) { LastError = ex.Message; return false; }
        }

        /// <summary>Изменить существующий worklog (PUT) — id сохраняется. true — обновлено.</summary>
        public bool UpdateWorklog(string key, string worklogId, DateTime started, int seconds, string comment)
        {
            LastError = "";
            try
            {
                var url = $"{BaseUrl}/rest/api/2/issue/{key}/worklog/{worklogId}";
                var payload = JsonSerializer.Serialize(new
                {
                    comment = comment ?? "",
                    started = TimeUtil.FormatStarted(started),
                    timeSpentSeconds = seconds
                });
                using var content = new StringContent(payload, System.Text.Encoding.UTF8, "application/json");
                var req = new HttpRequestMessage(HttpMethod.Put, url) { Content = content };
                var resp = _http.SendAsync(req).GetAwaiter().GetResult();
                if (!resp.IsSuccessStatusCode)
                {
                    LastError = $"HTTP {(int)resp.StatusCode}: {Trim(resp.Content.ReadAsStringAsync().GetAwaiter().GetResult())}";
                    return false;
                }
                return true;
            }
            catch (Exception ex) { LastError = ex.Message; return false; }
        }

        private static string Trim(string s) => s != null && s.Length > 300 ? s.Substring(0, 300) : (s ?? "");

        private JsonElement GetJson(string url)
        {
            LastError = "";
            var resp = _http.GetAsync(url).GetAwaiter().GetResult();
            var body = resp.Content.ReadAsStringAsync().GetAwaiter().GetResult();
            if (!resp.IsSuccessStatusCode)
                LastError = $"HTTP {(int)resp.StatusCode}";
            using var doc = JsonDocument.Parse(body);
            return doc.RootElement.Clone();
        }

        private JiraIssue ParseIssue(JsonElement it)
        {
            var key = GetStr(it, "key");
            var issue = new JiraIssue { Key = key, Url = key.Length > 0 ? $"{BaseUrl}/browse/{key}" : "" };
            if (it.TryGetProperty("fields", out var f))
            {
                issue.Summary = GetStr(f, "summary");
                if (f.TryGetProperty("status", out var st))
                {
                    issue.StatusName = GetStr(st, "name");
                    if (st.TryGetProperty("statusCategory", out var sc))
                        issue.StatusCategory = GetStr(sc, "name");
                }
                if (f.TryGetProperty("priority", out var pr)) issue.PriorityName = GetStr(pr, "name");
                if (f.TryGetProperty("issuetype", out var tp)) issue.IssueType = GetStr(tp, "name");
                if (f.TryGetProperty("timetracking", out var tt))
                {
                    if (tt.TryGetProperty("remainingEstimateSeconds", out var re) && re.ValueKind == JsonValueKind.Number)
                        issue.RemainingSeconds = re.GetInt64();
                    if (tt.TryGetProperty("timeSpentSeconds", out var ts) && ts.ValueKind == JsonValueKind.Number)
                        issue.SpentSeconds = ts.GetInt64();
                }
            }
            return issue;
        }

        private static string GetStr(JsonElement e, string name) =>
            e.TryGetProperty(name, out var v) && v.ValueKind == JsonValueKind.String ? (v.GetString() ?? "") : "";

        private static long GetLong(JsonElement e, string name) =>
            e.TryGetProperty(name, out var v) && v.ValueKind == JsonValueKind.Number ? v.GetInt64() : 0;
    }
}
