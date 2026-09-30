// ConfluenceApi.cs — клиент Confluence REST для сервиса wiki ДО_NEXT (AS-1892)
// - GET страницы (body.storage + version + title)
// - PUT страницы (version+1, X-Atlassian-Token: nocheck)
// - парсинг HTML-таблицы (18 колонок «Таблицы для системы AIS», pageId 985143066)
// - merge: прежние строки wiki + обновлённые непустые поля наших записей + новые строки
// - бэкап/восстановление прежних данных (JSON в папке backups\ рядом с exe)

using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Text;
using System.Text.Json;
using System.Text.RegularExpressions;

namespace N4.Rudiment.Team
{
    /// <summary>Состояние страницы Confluence (для бэкапа и обновления).</summary>
    public class ConfluencePage
    {
        public string Id = "";
        public int Version;
        public string Title = "";
        public string BodyHtml = "";
        public List<WikiRec> Rows = new();           // распарсенные строки таблицы (без заголовка)
        public DateTime SavedAt = DateTime.Now;      // когда сохранён (бэкап)
        public string Note = "";

        public string ToJson()
            => JsonSerializer.Serialize(new
            {
                id = Id, version = Version, title = Title, bodyHtml = BodyHtml,
                savedAt = SavedAt.ToString("yyyy-MM-dd HH:mm:ss"), note = Note
            }, new JsonSerializerOptions { WriteIndented = true });

        public static ConfluencePage FromJson(string json)
        {
            var p = new ConfluencePage();
            using var doc = JsonDocument.Parse(json);
            var r = doc.RootElement;
            if (r.TryGetProperty("id", out var v0)) p.Id = v0.GetString() ?? "";
            if (r.TryGetProperty("version", out var v1)) p.Version = v1.GetInt32();
            if (r.TryGetProperty("title", out var v2)) p.Title = v2.GetString() ?? "";
            if (r.TryGetProperty("bodyHtml", out var v3)) p.BodyHtml = v3.GetString() ?? "";
            if (r.TryGetProperty("savedAt", out var v4)) DateTime.TryParse(v4.GetString(), out p.SavedAt);
            if (r.TryGetProperty("note", out var v5)) p.Note = v5.GetString() ?? "";
            p.Rows = ConfluenceApi.ParseTable(p.BodyHtml);
            return p;
        }
    }

    public class ConfluenceApi
    {
        readonly string _baseUrl;
        readonly string _pageId;
        readonly HttpClient _http;

        public ConfluenceApi(string baseUrl, string user, string password, string pageId, int timeoutSec = 60)
        {
            _baseUrl = (baseUrl ?? "").TrimEnd('/');
            _pageId = pageId ?? "";
            _http = new HttpClient { Timeout = TimeSpan.FromSeconds(timeoutSec) };
            if (!string.IsNullOrEmpty(user))
            {
                var token = Convert.ToBase64String(Encoding.ASCII.GetBytes(user + ":" + (password ?? "")));
                _http.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Basic", token);
            }
        }

        public ConfluencePage GetPage(string pageId = "")
        {
            var id = string.IsNullOrEmpty(pageId) ? _pageId : pageId;
            var url = _baseUrl + "/rest/api/content/" + id + "?expand=body.storage,version";
            using var resp = _http.GetAsync(url).Result;
            EnsureOk(resp, "GET страницы");
            var json = resp.Content.ReadAsStringAsync().Result;
            using var doc = JsonDocument.Parse(json);
            var root = doc.RootElement;
            var page = new ConfluencePage { Id = id };
            if (root.TryGetProperty("version", out var ver))
                page.Version = ver.TryGetProperty("number", out var n) ? n.GetInt32() : 0;
            if (root.TryGetProperty("title", out var t)) page.Title = t.GetString() ?? "";
            if (root.TryGetProperty("body", out var b) && b.TryGetProperty("storage", out var st))
                page.BodyHtml = st.TryGetProperty("value", out var val) ? val.GetString() ?? "" : "";
            page.Rows = ParseTable(page.BodyHtml);
            return page;
        }

        /// <summary>Сохранить страницу (version+1). Возвращает новую версию.</summary>
        public int PutPage(ConfluencePage page)
        {
            if (string.IsNullOrEmpty(page.Id)) throw new InvalidOperationException("Пустой id страницы");
            var payload = new
            {
                id = page.Id,
                type = "page",
                title = string.IsNullOrEmpty(page.Title) ? "Страница" : page.Title,
                version = new { number = page.Version + 1 },
                body = new { storage = new { value = page.BodyHtml, representation = "storage" } }
            };
            var json = JsonSerializer.Serialize(payload);
            var req = new HttpRequestMessage(HttpMethod.Put, _baseUrl + "/rest/api/content/" + page.Id);
            req.Headers.Add("X-Atlassian-Token", "nocheck");
            req.Content = new StringContent(json, Encoding.UTF8, "application/json");
            using var resp = _http.SendAsync(req).Result;
            EnsureOk(resp, "PUT страницы");
            var result = resp.Content.ReadAsStringAsync().Result;
            using var doc = JsonDocument.Parse(result);
            var root = doc.RootElement;
            if (root.TryGetProperty("version", out var ver) && ver.TryGetProperty("number", out var n))
                return n.GetInt32();
            return page.Version + 1;
        }

        static void EnsureOk(HttpResponseMessage resp, string what)
        {
            if (resp.IsSuccessStatusCode) return;
            string body = "";
            try { body = resp.Content.ReadAsStringAsync().Result; } catch { }
            throw new Exception($"{what}: HTTP {(int)resp.StatusCode} {resp.ReasonPhrase}\n{TrimBody(body)}");
        }

        static string TrimBody(string s)
        {
            if (string.IsNullOrEmpty(s)) return "";
            var r = Regex.Replace(s, "<[^>]+>", " ");
            return r.Length > 600 ? r.Substring(0, 600) + "…" : r;
        }

        // ===================== Парсинг таблицы (18 колонок) =====================

        public static List<WikiRec> ParseTable(string html)
        {
            var rows = new List<WikiRec>();
            if (string.IsNullOrEmpty(html)) return rows;

            int idx = html.IndexOf("ИМЯ ТАБЛИЦЫ", StringComparison.OrdinalIgnoreCase);
            if (idx < 0) return rows;   // таблицы требуемой формы нет
            int start = html.LastIndexOf("<table", idx, StringComparison.OrdinalIgnoreCase);
            int end = html.IndexOf("</table>", idx, StringComparison.OrdinalIgnoreCase);
            if (start < 0 || end < 0) return rows;
            end += "</table>".Length;

            var tableHtml = html.Substring(start, end - start);
            var trs = Regex.Matches(tableHtml, "<tr[^>]*>(.*?)</tr>", RegexOptions.Singleline | RegexOptions.IgnoreCase);
            foreach (Match tr in trs)
            {
                var cells = new List<string>();
                foreach (Match td in Regex.Matches(tr.Groups[1].Value, "<t[dh][^>]*>(.*?)</t[dh]>",
                             RegexOptions.Singleline | RegexOptions.IgnoreCase))
                    cells.Add(StripTags(td.Groups[1].Value).Trim());
                if (cells.Count < 18) continue;
                var name = cells[1];
                if (string.IsNullOrEmpty(name) || string.Equals(name, "ИМЯ ТАБЛИЦЫ", StringComparison.OrdinalIgnoreCase))
                    continue;   // строка заголовка
                rows.Add(new WikiRec
                {
                    Num = cells[0], ObjName = name, DescribedEarlier = cells[2], Description = cells[3],
                    FieldsCnt = cells[4], IndexesCnt = cells[5], ReadsCnt = cells[6], SizeKb = cells[7],
                    RowsCnt = cells[8], CrudReadOnly = cells[9], MasterSystem = cells[10],
                    ToPostgres = cells[11], MovedPostgresDdl = cells[12], Replication = cells[13],
                    DataSync = cells[14], LoadTimeMin = cells[15], IsProxy = cells[16], ProxyTarget = cells[17]
                });
            }
            return rows;
        }

        static string StripTags(string s)
        {
            if (string.IsNullOrEmpty(s)) return "";
            // конвертируем HTML-сущности обратно в текст для сравнения
            var t = Regex.Replace(s, "<[^>]+>", "");
            t = t.Replace("&nbsp;", " ").Replace("&amp;", "&").Replace("&lt;", "<")
                 .Replace("&gt;", ">").Replace("&quot;", "\"").Replace("&#39;", "'");
            return t.Trim();
        }

        // ===================== Merge (наши + wiki) =====================

        public class MergePreview
        {
            public int NewCount;
            public int ChangedCount;
            public int SameCount;
            public List<string> Details = new();
        }

        /// <summary>
        /// Объединить наши записи с текущими данными wiki:
        /// - прежние строки сохраняются (обновляются НЕпустые поля наших записей);
        /// - новых строк (нет в wiki) добавляются в конец;
        /// - возвращает новый bodyHtml + статистику расхождений.
        /// </summary>
        public static (string bodyHtml, MergePreview preview) Merge(IReadOnlyList<WikiRec> ours, ConfluencePage page)
        {
            var preview = new MergePreview();
            if (string.IsNullOrEmpty(page.Id)) throw new InvalidOperationException("Сначала скачайте текущие данные wiki (кнопка «Скачать с wiki»).");

            var oursByName = new Dictionary<string, WikiRec>(StringComparer.OrdinalIgnoreCase);
            foreach (var o in ours)
                if (!string.IsNullOrEmpty(o.ObjName) && !oursByName.ContainsKey(o.ObjName))
                    oursByName[o.ObjName] = o;

            var existingNames = new HashSet<string>(page.Rows.Select(r => r.ObjName), StringComparer.OrdinalIgnoreCase);

            var merged = new List<WikiRec>();
            int num = 0;

            // 1) прежние строки wiki (с обновлением непустых полей)
            foreach (var w in page.Rows)
            {
                var rec = CloneRec(w);
                if (oursByName.TryGetValue(w.ObjName, out var o))
                {
                    var changed = false;
                    string v;
                    if (Merge(rec.DescribedEarlier, o.DescribedEarlier, out v)) { rec.DescribedEarlier = v; changed = true; }
                    if (Merge(rec.Description, o.Description, out v)) { rec.Description = v; changed = true; }
                    if (Merge(rec.CrudReadOnly, o.CrudReadOnly, out v)) { rec.CrudReadOnly = v; changed = true; }
                    if (Merge(rec.MasterSystem, o.MasterSystem, out v)) { rec.MasterSystem = v; changed = true; }
                    if (Merge(rec.ToPostgres, o.ToPostgres, out v)) { rec.ToPostgres = v; changed = true; }
                    if (Merge(rec.Replication, o.Replication, out v)) { rec.Replication = v; changed = true; }
                    if (Merge(rec.DataSync, o.DataSync, out v)) { rec.DataSync = v; changed = true; }
                    if (Merge(rec.IsProxy, o.IsProxy, out v)) { rec.IsProxy = v; changed = true; }
                    if (Merge(rec.ProxyTarget, o.ProxyTarget, out v)) { rec.ProxyTarget = v; changed = true; }
                    if (changed)
                    {
                        preview.ChangedCount++;
                        preview.Details.Add("изменено: " + w.ObjName);
                    }
                    else preview.SameCount++;
                }
                else preview.SameCount++;
                rec.Num = (++num).ToString();
                merged.Add(rec);
            }

            // 2) новые строки (наши, которых нет в wiki)
            foreach (var o in ours)
            {
                if (string.IsNullOrEmpty(o.ObjName) || existingNames.Contains(o.ObjName)) continue;
                var rec = CloneRec(o);
                rec.Num = (++num).ToString();
                merged.Add(rec);
                preview.NewCount++;
                preview.Details.Add("новая: " + o.ObjName);
            }

            page.Rows = merged;
            var newTable = ExportFormats.BuildWikiTableHtml(merged);
            var body = ReplaceTable(page.BodyHtml, newTable);
            return (body, preview);
        }

        // Обновить поле непустым значением из записи wiki (WikiRec — свойства, ref недопустим).
        static bool Merge(string target, string value, out string result)
        {
            result = target;
            if (string.IsNullOrEmpty(value)) return false;
            if (string.Equals(target, value, StringComparison.Ordinal)) return false;
            result = value;
            return true;
        }

        static WikiRec CloneRec(WikiRec src) => new WikiRec
        {
            Num = src.Num, ObjName = src.ObjName, DescribedEarlier = src.DescribedEarlier,
            Description = src.Description, FieldsCnt = src.FieldsCnt, IndexesCnt = src.IndexesCnt,
            ReadsCnt = src.ReadsCnt, SizeKb = src.SizeKb, RowsCnt = src.RowsCnt,
            CrudReadOnly = src.CrudReadOnly, MasterSystem = src.MasterSystem, ToPostgres = src.ToPostgres,
            MovedPostgresDdl = src.MovedPostgresDdl, Replication = src.Replication, DataSync = src.DataSync,
            LoadTimeMin = src.LoadTimeMin, IsProxy = src.IsProxy, ProxyTarget = src.ProxyTarget, BaseDb = src.BaseDb
        };

        /// <summary>Заменить ТОЛЬКО таблицу «ИМЯ ТАБЛИЦЫ» в bodyHtml страницы (остальной контент сохранить).</summary>
        public static string ReplaceTable(string bodyHtml, string newTable)
        {
            if (string.IsNullOrEmpty(bodyHtml)) return newTable;
            int idx = bodyHtml.IndexOf("ИМЯ ТАБЛИЦЫ", StringComparison.OrdinalIgnoreCase);
            if (idx < 0) return bodyHtml + "\n" + newTable;
            int start = bodyHtml.LastIndexOf("<table", idx, StringComparison.OrdinalIgnoreCase);
            int end = bodyHtml.IndexOf("</table>", idx, StringComparison.OrdinalIgnoreCase);
            if (start < 0 || end < 0) return bodyHtml + "\n" + newTable;
            end += "</table>".Length;
            return bodyHtml.Substring(0, start) + newTable + bodyHtml.Substring(end);
        }

        // ===================== Бэкапы (backups\ рядом с exe) =====================

        public static string BackupDir
        {
            get
            {
                var dir = Path.Combine(AppContext.BaseDirectory, "backups");
                try { Directory.CreateDirectory(dir); } catch { }
                return dir;
            }
        }

        public static string BackupPathFor(ConfluencePage page)
            => Path.Combine(BackupDir, "wiki_" + DateTime.Now.ToString("yyyyMMdd_HHmmss") + ".json");

        public static string SaveBackup(ConfluencePage page, string note)
        {
            var clone = new ConfluencePage
            {
                Id = page.Id, Version = page.Version, Title = page.Title,
                BodyHtml = page.BodyHtml, SavedAt = DateTime.Now, Note = note
            };
            var path = BackupPathFor(clone);
            File.WriteAllText(path, clone.ToJson(), new UTF8Encoding(false));
            return path;
        }

        public static List<string> ListBackups(string dir = null)
        {
            var d = dir ?? BackupDir;
            if (!Directory.Exists(d)) return new List<string>();
            return Directory.GetFiles(d, "wiki_*.json")
                .OrderByDescending(f => f, StringComparer.OrdinalIgnoreCase).ToList();
        }

        public static ConfluencePage LoadBackup(string path)
            => ConfluencePage.FromJson(File.ReadAllText(path));
    }
}