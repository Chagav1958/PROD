// N4.JiraAttach — разбор ВЛОЖЕНИЙ задач Jira/wiki (XLSX/XLS/PDF/DOCX) для описаний таблиц
// (AS-1892-N4-9, 05.10.2026; ускорено 05.10.2026 — см. ниже).
//
// Шаг 1 (--list):    собрать список вложений задач (из уже скачанных задач JiraTask) -> data\jira_attach\<key>\.
// Шаг 2 (--extract): извлечь текст из вложений и найти ТОЧНЫЕ совпадения имён таблиц каталога
//                    -> кандидаты kind='jira-attach'.
//
// УСКОРЕНИЕ (причина: вложения wiki ~4.5 ГБ, из них .xlsx 2.8 ГБ и .xlsm 1.2 ГБ, отдельные файлы
// до 156 МБ; старый проход читал файл целиком в строку, гонял regex по тегам и для КАЖДОГО файла
// перебирал ~1750 таблиц с построением отдельного regex -> часы и 5+ ГБ RAM). Что сделано:
//   1) ЛИМИТ РАЗМЕРА файла (по умолчанию 25 МБ; --max-mb N) — крупные выгрузки пропускаются;
//   2) ПОТОКОВЫЙ разбор XML (XmlReader) для xlsx/xlsm/docx — без чтения файла целиком и без regex по тегам;
//   3) ОДИН общий regex (альтернация всех таблиц без описания) на файл вместо ~1750 отдельных;
//   4) ИНКРЕМЕНТАЛЬНАЯ запись: commit по файлу + маркер обработанных файлов (--no-resume — пересобрать всё);
//   5) по умолчанию разбираются только .xlsx/.xlsm/.docx/.csv/.txt; .pdf/.xls — по флагам --pdf/--xls/--all.
//
// Токен Jira: %USERPROFILE%\.ais-secrets\opencode\jira_token.txt.
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using System.Xml;

namespace N4JiraAttach
{
    class Program
    {
        static readonly string LocalDb = @"C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db";
        static readonly string AttachDir = @"C:\AIS\AI\Prod\NEXT\NEXT4\data\jira_attach";
        static readonly string TempDir = @"C:\AIS\AI\Prod\NEXT\NEXT4\temp";
        static readonly string TokenFile = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.UserProfile), ".ais-secrets", "opencode", "jira_token.txt");
        static readonly string JiraBase = "https://mytask.renins.com";
        static readonly List<string> _log = new();
        static void L(string s) { Console.WriteLine(s); _log.Add(s); }

        static int Main(string[] args)
        {
            Encoding.RegisterProvider(CodePagesEncodingProvider.Instance);
            Console.OutputEncoding = Encoding.UTF8;
            bool doList = args.Contains("--list") || args.Length == 0;
            bool doExtract = args.Contains("--extract") || args.Length == 0;
            // папка для разбора (по умолчанию — Jira; можно указать wiki-вложения)
            var scanDir = AttachDir;
            for (int i = 0; i < args.Length; i++)
                if (args[i] == "--dir" && i + 1 < args.Length) scanDir = args[i + 1];
            if (doList && scanDir != AttachDir) doList = false; // для чужой папки только разбор

            // параметры разбора
            double maxMb = 25;
            for (int i = 0; i < args.Length; i++)
                if (args[i] == "--max-mb" && i + 1 < args.Length) double.TryParse(args[i + 1], out maxMb);
            bool incPdf = args.Contains("--pdf") || args.Contains("--all");
            bool incXls = args.Contains("--xls") || args.Contains("--all");
            bool resume = !args.Contains("--no-resume");

            try
            {
                L("=== N4.JiraAttach ===");
                Directory.CreateDirectory(AttachDir);
                var token = File.ReadAllText(TokenFile).Trim();
                using var http = new HttpClient { Timeout = TimeSpan.FromSeconds(90) };
                http.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", token);

                if (doList) DownloadAttachments(http);
                if (doExtract) Extract(scanDir, maxMb, incPdf, incXls, resume);
                L("=== ЗАВЕРШЕНО ===");
            }
            catch (Exception ex) { L("ОШИБКА: " + ex.Message); L(ex.StackTrace ?? ""); Console.Error.WriteLine(ex); }
            try { File.WriteAllLines(Path.Combine(TempDir, "jiraattach_log.txt"), _log, Encoding.UTF8); } catch { }
            return 0;
        }

        static Microsoft.Data.Sqlite.SqliteConnection Open()
        {
            var c = new Microsoft.Data.Sqlite.SqliteConnection($"Data Source={LocalDb}");
            c.Open();
            try { using var p = c.CreateCommand(); p.CommandText = "PRAGMA busy_timeout=20000"; p.ExecuteNonQuery(); } catch { }
            return c;
        }

        // Шаг 1: для задач с вложениями — скачать файлы
        static void DownloadAttachments(HttpClient http)
        {
            var tasks = new List<string>();
            using (var c = Open())
            {
                using var cmd = c.CreateCommand();
                cmd.CommandText = "SELECT DISTINCT task_key FROM AS_1892_DescribeAIS_JiraTask WHERE fetched=1";
                using var r = cmd.ExecuteReader();
                while (r.Read()) tasks.Add(r.GetString(0));
            }
            L($"задач: {tasks.Count}");
            int dl = 0, skip = 0;
            foreach (var key in tasks)
            {
                var dir = Path.Combine(AttachDir, key);
                try
                {
                    var json = http.GetStringAsync(JiraBase + "/rest/api/2/issue/" + key + "?fields=attachment").Result;
                    using var doc = System.Text.Json.JsonDocument.Parse(json);
                    if (!doc.RootElement.GetProperty("fields").TryGetProperty("attachment", out var arr) || arr.ValueKind != System.Text.Json.JsonValueKind.Array) continue;
                    Directory.CreateDirectory(dir);
                    foreach (var a in arr.EnumerateArray())
                    {
                        var url = a.TryGetProperty("content", out var cu) ? cu.GetString() : null;
                        if (string.IsNullOrEmpty(url) && a.TryGetProperty("url", out var uu)) url = uu.GetString();
                        var fname = a.TryGetProperty("filename", out var fn) ? fn.GetString() ?? "" : "";
                        var ct = a.TryGetProperty("content_type", out var ctv) ? ctv.GetString() ?? "" : "";
                        if (string.IsNullOrEmpty(url) || string.IsNullOrEmpty(fname)) continue;
                        // интересны только документы (xlsx/xls/pdf/docx/csv/txt)
                        var ext = Path.GetExtension(fname).ToLowerInvariant();
                        if (!(new[] { ".xlsx", ".xlsm", ".xls", ".pdf", ".docx", ".doc", ".csv", ".txt", ".rtf" }).Contains(ext)) { skip++; continue; }
                        var safe = Regex.Replace(fname, @"[^\w\-.]+", "_");
                        var path = Path.Combine(dir, safe);
                        if (File.Exists(path)) continue;
                        try
                        {
                            var bytes = http.GetByteArrayAsync(url).Result;
                            File.WriteAllBytes(path, bytes);
                            dl++;
                        }
                        catch { }
                    }
                }
                catch { }
            }
            L($"скачано вложений: {dl}; пропущено (не документы): {skip}");
        }

        // Шаг 2: извлечь текст и найти таблицы
        static void Extract(string scanDir, double maxMb, bool incPdf, bool incXls, bool resume)
        {
            var sw = Stopwatch.StartNew();
            // допустимые расширения
            var allowed = new HashSet<string>(StringComparer.OrdinalIgnoreCase) { ".xlsx", ".xlsm", ".docx", ".csv", ".txt" };
            if (incPdf) allowed.Add(".pdf");
            if (incXls) { allowed.Add(".xls"); allowed.Add(".doc"); }

            // таблицы каталога и таблицы без описания
            var known = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase); // name -> obj_db
            var noDesc = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            using (var c = Open())
            {
                using var cmd = c.CreateCommand();
                cmd.CommandText = "SELECT obj_name, IFNULL(obj_db,'') FROM AS_1892_DescribeAIS_Obj WHERE obj_type='Table'";
                using var r = cmd.ExecuteReader();
                while (r.Read()) known[r.GetString(0)] = r.GetString(1);
                using var cmd2 = c.CreateCommand();
                cmd2.CommandText = "SELECT obj_name FROM AS_1892_DescribeAIS_Obj WHERE obj_type='Table' AND IFNULL(obj_describe,'')=''";
                using var r2 = cmd2.ExecuteReader();
                while (r2.Read()) noDesc.Add(r2.GetString(0));
            }

            // ОДИН общий regex: альтернация всех имён таблиц без описания (границы слова)
            var names = noDesc.Where(n => known.ContainsKey(n)).ToList();
            var lowerToName = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
            foreach (var n in names) lowerToName[n] = n;
            Regex rx = names.Count == 0 ? new Regex("$^") :
                new Regex(@"(?<![A-Za-z0-9_])(?:" + string.Join("|", names.Select(Regex.Escape)) + @")(?![A-Za-z0-9_])",
                          RegexOptions.IgnoreCase, TimeSpan.FromSeconds(30));
            L($"таблиц без описания: {names.Count}; regex альтернация построена");

            // маркер уже обработанных файлов (для возобновления)
            var marker = Path.Combine(TempDir, "jiraattach_processed_" + StableHash(scanDir) + ".txt");
            var done = new HashSet<string>();
            if (resume && File.Exists(marker))
                foreach (var line in File.ReadAllLines(marker))
                    if (line.Length > 0) done.Add(line);

            var files = Directory.Exists(scanDir)
                ? Directory.GetFiles(scanDir, "*.*", SearchOption.AllDirectories)
                : Array.Empty<string>();
            long capBytes = (long)(maxMb * 1048576);
            int found = 0, texts = 0, skippedExt = 0, skippedBig = 0, skippedDone = 0;
            double skippedBigMb = 0;
            using (var conn = Open())
            using (var markerWriter = new StreamWriter(marker, append: true, Encoding.UTF8))
            {
                int i = 0;
                foreach (var f in files)
                {
                    i++;
                    var ext = Path.GetExtension(f).ToLowerInvariant();
                    if (!allowed.Contains(ext)) { skippedExt++; continue; }
                    FileInfo fi;
                    try { fi = new FileInfo(f); } catch { continue; }
                    var key = f + "|" + fi.Length + "|" + fi.LastWriteTimeUtc.Ticks;
                    if (done.Contains(key)) { skippedDone++; continue; }
                    if (fi.Length > capBytes) { skippedBig++; skippedBigMb += fi.Length / 1048576.0; continue; }

                    string text;
                    try { text = ExtractText(f, ext); } catch { text = ""; }
                    if (!string.IsNullOrWhiteSpace(text))
                    {
                        texts++;
                        var seen = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                        using var tx = conn.BeginTransaction();
                        try
                        {
                            foreach (Match m in rx.Matches(text))
                            {
                                if (!lowerToName.TryGetValue(m.Value, out var name)) continue;
                                if (!seen.Add(name)) continue;
                                int s = Math.Max(0, m.Index - 60), e = Math.Min(text.Length, m.Index + 160);
                                var ctx = Regex.Replace(text.Substring(s, e - s), @"\s+", " ").Trim();
                                if (!LooksReadable(ctx)) continue; // не сохранять бинарный мусор
                                using var ins = conn.CreateCommand();
                                ins.Transaction = tx;
                                ins.CommandText = "INSERT OR IGNORE INTO AS_1892_DescribeAIS_ObjDescribe " +
                                    "(obj_name, db, candidate, source_type, source_ref, kind, assumed_db, updated) " +
                                    "VALUES ($n,$d,$c,'jira',$sr,'jira-attach',1,$u)";
                                ins.Parameters.AddWithValue("$n", name);
                                ins.Parameters.AddWithValue("$d", known[name]);
                                ins.Parameters.AddWithValue("$c", ctx);
                                var refKey = Path.GetFileName(Path.GetDirectoryName(f) ?? "");
                                ins.Parameters.AddWithValue("$sr", "jira-attach:" + refKey + "/" + Path.GetFileName(f));
                                ins.Parameters.AddWithValue("$u", DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"));
                                found += ins.ExecuteNonQuery();
                            }
                            tx.Commit();
                        }
                        catch { try { tx.Rollback(); } catch { } }
                    }
                    // отметить файл обработанным (пишем сразу — возобновление)
                    markerWriter.WriteLine(key);
                    markerWriter.Flush();
                    if (i % 100 == 0) L($"   … обработано {i}/{files.Length}, кандидатов {found}, {sw.Elapsed:mm\\:ss}");
                }
            }
            L($"файлов: {files.Length}; разобрано: {texts}; кандидатов jira-attach: {found}");
            L($"пропущено: по расширению {skippedExt}, крупных (>{maxMb:0} МБ) {skippedBig} ({skippedBigMb:0} МБ), уже обработанных {skippedDone}");
            L($"время: {sw.Elapsed:mm\\:ss}");
        }

        static string ExtractText(string path, string ext)
        {
            if (ext == ".xlsx" || ext == ".xlsm" || ext == ".docx")
            {
                var sb = new StringBuilder();
                using var zip = ZipFile.OpenRead(path);
                foreach (var e in zip.Entries)
                {
                    if (e.FullName == "xl/sharedStrings.xml" || e.FullName.StartsWith("xl/worksheets/") ||
                        e.FullName == "word/document.xml" || e.FullName == "xl/workbook.xml")
                    {
                        using var st = e.Open();
                        AppendXmlText(st, sb);
                        sb.Append(' ');
                    }
                }
                return Regex.Replace(sb.ToString(), @"\s+", " ");
            }
            if (ext == ".csv" || ext == ".txt")
            {
                var raw = File.ReadAllBytes(path);
                return Decode(raw);
            }
            if (ext == ".pdf")
            {
                // эвристика: извлечь текстовые скобки из потоков (без внешних библиотек)
                var raw = File.ReadAllBytes(path);
                var s = Encoding.Latin1.GetString(raw);
                var sb = new StringBuilder();
                foreach (Match m in Regex.Matches(s, @"\(([^)]{3,})\)"))
                    sb.Append(m.Groups[1].Value).Append(' ');
                // UTF-16 (hex) фрагменты
                foreach (Match m in Regex.Matches(s, @"<([0-9A-Fa-f]{6,})>"))
                    try { var b = Convert.FromHexString(m.Groups[1].Value); if (b.Length % 2 == 0) sb.Append(Encoding.BigEndianUnicode.GetString(b)).Append(' '); } catch { }
                return Regex.Replace(sb.ToString(), @"\s+", " ");
            }
            if (ext == ".xls" || ext == ".doc")
            {
                var raw = File.ReadAllBytes(path);
                // старый бинарный OLE — грубое извлечение ASCII/UTF16 строк
                var latin = Encoding.Latin1.GetString(raw);
                var cyr = Encoding.GetEncoding(1251).GetString(raw);
                return latin + " " + cyr;
            }
            return "";
        }

        // Потоковое извлечение текстовых узлов XML (без чтения файла целиком и без regex по тегам)
        static void AppendXmlText(Stream stream, StringBuilder sb)
        {
            var settings = new XmlReaderSettings
            {
                DtdProcessing = DtdProcessing.Ignore,
                IgnoreComments = true,
                IgnoreProcessingInstructions = true,
                IgnoreWhitespace = false,
                CheckCharacters = false,
            };
            using var reader = XmlReader.Create(stream, settings);
            while (reader.Read())
            {
                if (reader.NodeType == XmlNodeType.Text || reader.NodeType == XmlNodeType.CDATA)
                {
                    if (reader.Value.Length > 0) { sb.Append(reader.Value).Append(' '); }
                }
            }
        }

        static string Decode(byte[] raw)
        {
            if (raw.Length >= 3 && raw[0] == 0xEF && raw[1] == 0xBB && raw[2] == 0xBF) return Encoding.UTF8.GetString(raw, 3, raw.Length - 3);
            bool utf8ok = true;
            try { new UTF8Encoding(false, true).GetString(raw); } catch { utf8ok = false; }
            return utf8ok ? Encoding.UTF8.GetString(raw) : Encoding.GetEncoding(1251).GetString(raw);
        }

        // Контекст читаемый (не бинарный мусор): достаточно кириллицы и нет «мусорных» символов.
        static bool LooksReadable(string s)
        {
            if (string.IsNullOrWhiteSpace(s)) return false;
            int cyr = s.Count(c => c >= 'А' && c <= 'я');
            int bad = s.Count(c => c < 32 || (c >= 0x7F && c <= 0xA0));
            return cyr >= 12 && bad <= s.Length / 20;
        }

        static string StableHash(string s)
        {
            using var sha = SHA1.Create();
            var b = sha.ComputeHash(Encoding.UTF8.GetBytes(s.ToLowerInvariant()));
            return Convert.ToHexString(b, 0, 6).ToLowerInvariant();
        }
    }
}
