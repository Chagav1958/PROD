// ExportFormats.cs — форматы выгрузки ДО_NEXT (AS-1892, N4.Rudiment.Team)
// ЭКСПОРТ ВЫБРАННЫХ / ЭКСПОРТ ВСЕГО:
//   - диалог «Параметры выгрузки» (ExportOptionsWindow) формирует ExportOptions
//   - SQL INSERT / SQL UPDATE / SQL с проверкой (есть строка -> UPDATE, нет -> INSERT)
//     для таблицы AS_1892_DescribeAIS_Report (ASA/Sybase)
//   - html (18 колонок как wiki «Таблицы для системы AIS», pageId 985143066),
//     xls (SpreadsheetML 2003 XML — без внешних NuGet-пакетов)
//   - правила полей wiki применяются ТОЛЬКО к «Используется в АИС» (SQL):
//       to_postgres='DDL/Данные', described_earlier='YES',
//       master_system = 'AIS' (Db=golden) | 'SYBASE' (Db=mis)

using System;
using System.Collections.Generic;
using System.Net;
using System.Text;

namespace N4.Rudiment.Team
{
    /// <summary>Форматы файла выгрузки.</summary>
    public enum ExportFormat
    {
        Markdown,
        Csv,
        Json,
        SqlInsert,
        SqlUpdate,
        SqlCheck,
        Html,
        Xls
    }

    /// <summary>Параметры выгрузки из диалога ExportOptionsWindow.</summary>
    public class ExportOptions
    {
        public string Kind = "SQL";          // Все | PB | SQL
        public string ObjType = "Table";     // Все | Table | Procedure | ...
        public string Db = "golden";         // Все | golden | mis
        public string Status = "Все";        // Все | Используется в АИС | Островной | Не используется
        public bool ApplyWikiRules = true;   // заполнять поля wiki-реестра (для «Используется в АИС»)
        public ExportFormat Format = ExportFormat.Markdown;

        public string FormatExt()
        {
            return Format switch
            {
                ExportFormat.Markdown => "md",
                ExportFormat.Csv => "csv",
                ExportFormat.Json => "json",
                ExportFormat.Html => "html",
                ExportFormat.Xls => "xls",
                _ => "sql"
            };
        }

        public string FormatFilter()
        {
            return Format switch
            {
                ExportFormat.Markdown => "Markdown|*.md",
                ExportFormat.Csv => "CSV|*.csv",
                ExportFormat.Json => "JSON|*.json",
                ExportFormat.Html => "HTML|*.html",
                ExportFormat.Xls => "Excel 2003 XML|*.xls",
                ExportFormat.SqlInsert => "SQL INSERT (ASA)|*.sql",
                ExportFormat.SqlUpdate => "SQL UPDATE (ASA)|*.sql",
                ExportFormat.SqlCheck => "SQL с проверкой (ASA)|*.sql",
                _ => "SQL (ASA)|*.sql"
            };
        }

        public string FormatDefaultName()
        {
            return Format switch
            {
                ExportFormat.Markdown => "objects_all.md",
                ExportFormat.Csv => "objects_all.csv",
                ExportFormat.Json => "objects_all.json",
                ExportFormat.Html => "objects_all.html",
                ExportFormat.Xls => "objects_all.xls",
                ExportFormat.SqlInsert => "objects_sql_insert.sql",
                ExportFormat.SqlUpdate => "objects_sql_update.sql",
                ExportFormat.SqlCheck => "objects_sql_upsert.sql",
                _ => "objects_all.sql"
            };
        }

        public string FormatLabel()
        {
            return Format switch
            {
                ExportFormat.Markdown => "Markdown (.md)",
                ExportFormat.Csv => "CSV (.csv)",
                ExportFormat.Json => "JSON (.json)",
                ExportFormat.Html => "HTML (таблица wiki, 18 колонок)",
                ExportFormat.Xls => "XLS (Excel 2003 XML, 18 колонок)",
                ExportFormat.SqlInsert => "SQL INSERT (ASA)",
                ExportFormat.SqlUpdate => "SQL UPDATE (ASA)",
                ExportFormat.SqlCheck => "SQL с проверкой: есть строка -> UPDATE, нет -> INSERT (ASA)",
                _ => "SQL"
            };
        }
    }

    /// <summary>
    /// Строка wiki-реестра «Таблицы для системы AIS» (18 колонок + служебное поле BaseDb).
    /// Строится из строки ДО_NEXT; правила полей — только для «Используется в АИС».
    /// </summary>
    public class WikiRec
    {
        // 18 колонок таблицы wiki (порядок как на странице 985143066).
        // СВОЙСТВА (не поля!) — их читает WPF-биндинг колонок на вкладке «🛰 Wiki».
        public string Num { get; set; } = "";               // №№
        public string ObjName { get; set; } = "";           // ИМЯ ТАБЛИЦЫ
        public string DescribedEarlier { get; set; } = "";  // УЖЕ ОПИСАНА РАНЕЕ
        public string Description { get; set; } = "";       // ОПИСАНИЕ
        public string FieldsCnt { get; set; } = "";         // КОЛИЧЕСТВО ПОЛЕЙ
        public string IndexesCnt { get; set; } = "";        // КОЛИЧЕСТВО ИНДЕКСОВ
        public string ReadsCnt { get; set; } = "";          // КОЛИЧЕСТВО ЧТЕНИЙ
        public string SizeKb { get; set; } = "";            // РАЗМЕР ТАБЛИЦЫ (KB)
        public string RowsCnt { get; set; } = "";           // КОЛ.СТРОК В ТАБЛИЦЕ
        public string CrudReadOnly { get; set; } = "";      // CRUD/ONLY READ
        public string MasterSystem { get; set; } = "";      // Мастер система
        public string ToPostgres { get; set; } = "";        // Что переносить в PostgreSQL
        public string MovedPostgresDdl { get; set; } = "";  // Перенесено в PostgreSQL (DDL)
        public string Replication { get; set; } = "";       // Репликация
        public string DataSync { get; set; } = "";          // Синхронизация данных
        public string LoadTimeMin { get; set; } = "";       // Время выгрузки/загрузки/построение индексов (мин.)
        public string IsProxy { get; set; } = "";           // ПРИЗНАК PROXY
        public string ProxyTarget { get; set; } = "";       // КУДА СМОТРИТ PROXY

        // Служебное (НЕ входит в 18 колонок wiki): БД объекта golden/mis для колонки base_db таблицы отчёта
        public string BaseDb { get; set; } = "";

        public static readonly string[] Header =
        {
            "№№", "ИМЯ ТАБЛИЦЫ", "УЖЕ ОПИСАНА РАНЕЕ", "ОПИСАНИЕ",
            "КОЛИЧЕСТВО ПОЛЕЙ", "КОЛИЧЕСТВО ИНДЕКСОВ", "КОЛИЧЕСТВО ЧТЕНИЙ",
            "РАЗМЕР ТАБЛИЦЫ (KB)", "КОЛ.СТРОК В ТАБЛИЦЕ", "CRUD/ONLY READ",
            "Мастер система", "Что переносить в PostgreSQL", "Перенесено в PostgreSQL (DDL)",
            "Репликация", "Синхронизация данных",
            "Время выгрузки/загрузки/построение индексов (мин.)",
            "ПРИЗНАК PROXY", "КУДА СМОТРИТ PROXY"
        };

        public string[] ToArray() =>
            new[] { Num, ObjName, DescribedEarlier, Description, FieldsCnt, IndexesCnt,
                    ReadsCnt, SizeKb, RowsCnt, CrudReadOnly, MasterSystem, ToPostgres,
                    MovedPostgresDdl, Replication, DataSync, LoadTimeMin, IsProxy, ProxyTarget };

        static string Prop(object o, string name)
        {
            try
            {
                var v = o?.GetType().GetProperty(name)?.GetValue(o);
                return v?.ToString() ?? "";
            }
            catch { return ""; }
        }

        /// <summary>
        /// Построить запись из строки ДО_NEXT (RudimentRow/VersionedRow).
        /// proxy — справочник ProxyCatalog (ключ "db|имя"), откуда берутся
        /// «ПРИЗНАК PROXY» / «КУДА СМОТРИТ PROXY» (AS-1892, 30.09.2026).
        /// </summary>
        public static WikiRec FromRow(object item, int num, bool confirmed, bool applyRules,
                                      IReadOnlyDictionary<string, string> proxy = null)
        {
            var rec = new WikiRec
            {
                Num = num.ToString(),
                ObjName = Prop(item, "Name"),
                Description = Prop(item, "Describe"),
                BaseDb = Prop(item, "Db"),
            };
            // ПРИЗНАК PROXY / КУДА СМОТРИТ PROXY — таблицы с Proxy = Yes (sysstat2 & 2048).
            if (proxy != null && !string.IsNullOrEmpty(rec.ObjName) &&
                proxy.TryGetValue(ProxyCatalog.Key(rec.BaseDb, rec.ObjName), out var target))
            {
                rec.IsProxy = "Yes";
                rec.ProxyTarget = target ?? "";
            }
            var kind = Prop(item, "Kind");
            // Правила АНАЛИТИКА (30.09.2026): только «Используется в АИС» + SQL
            if (applyRules && confirmed && string.Equals(kind, "SQL", StringComparison.OrdinalIgnoreCase))
            {
                rec.DescribedEarlier = "YES";
                rec.ToPostgres = "DDL/Данные";
                rec.MasterSystem = string.Equals(rec.BaseDb, "golden", StringComparison.OrdinalIgnoreCase) ? "AIS" : "SYBASE";
            }
            return rec;
        }
    }

    /// <summary>Генераторы текстовых выгрузок (SQL/HTML/XLS).</summary>
    public static class ExportFormats
    {
        // .NET 6: кодировка 1251 (Windows-1251) недоступна по умолчанию —
        // регистрируем провайдер CodePages (пакет System.Text.Encoding.CodePages).
        static ExportFormats()
        {
            Encoding.RegisterProvider(CodePagesEncodingProvider.Instance);
        }

        static string SqlEsc(string s) => (s ?? "").Replace("'", "''");
        static string HtmlEsc(string s) => WebUtility.HtmlEncode(s ?? "");

        const string InsertCols = "obj_num, obj_name, described_earlier, obj_desc, fields_cnt, indexes_cnt, " +
                       "reads_cnt, size_kb, rows_cnt, crud_read_only, master_system, to_postgres, " +
                       "moved_postgres_ddl, replication_flag, data_sync, load_time_min, is_proxy, " +
                       "proxy_target, base_db, is_rudiment, changed_dt, changed_by";

        // ---------------- SQL INSERT ----------------
        public static string BuildSqlInsert(IReadOnlyList<WikiRec> recs, string table)
        {
            var sb = new StringBuilder();
            sb.AppendLine("-- ============================================================");
            sb.AppendLine("-- AS-1892 (N4.Rudiment.Team) | SQL INSERT в таблицу " + table);
            sb.AppendLine("-- Сформирован: " + DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"));
            sb.AppendLine("-- Объектов: " + recs.Count);
            sb.AppendLine("-- =====");
            sb.AppendLine("-- ВНИМАНИЕ: пустые текстовые поля выгружаются как NULL,");
            sb.AppendLine("-- чтобы не затирать данные, которые уже есть в таблице.");
            sb.AppendLine("-- =====");
            sb.AppendLine();
            foreach (var r in recs)
            {
                if (string.IsNullOrEmpty(r.ObjName)) continue;
                sb.Append("INSERT INTO ").Append(table).Append(" (").Append(InsertCols).AppendLine(")");
                sb.Append("VALUES (").Append(SqlI(r.Num)).Append(", ")   // obj_num NOT NULL
                  .Append(SqlV(r.ObjName)).Append(", ")                  // obj_name NOT NULL
                  .Append(SqlN(r.DescribedEarlier)).Append(", ")
                  .Append(SqlN(r.Description)).Append(", ")
                  .Append(SqlI(r.FieldsCnt)).Append(", ")
                  .Append(SqlI(r.IndexesCnt)).Append(", ")
                  .Append(SqlI(r.ReadsCnt)).Append(", ")
                  .Append(SqlI(r.SizeKb)).Append(", ")
                  .Append(SqlI(r.RowsCnt)).Append(", ")
                  .Append(SqlN(r.CrudReadOnly)).Append(", ")
                  .Append(SqlN(r.MasterSystem)).Append(", ")
                  .Append(SqlN(r.ToPostgres)).Append(", ")
                  .Append("NULL, ")                                     // moved_postgres_ddl (datetime)
                  .Append(SqlN(r.Replication)).Append(", ")
                  .Append(SqlN(r.DataSync)).Append(", ")
                  .Append(SqlI(r.LoadTimeMin)).Append(", ")
                  .Append(SqlN(r.IsProxy)).Append(", ")
                  .Append(SqlN(r.ProxyTarget)).Append(", ")
                  .Append(SqlN(r.BaseDb)).Append(", ")                   // base_db = БД объекта (golden/mis)
                  .Append("NULL, NULL);").AppendLine();                  // is_rudiment, changed_dt, changed_by
            }
            sb.AppendLine();
            sb.AppendLine("go");
            return sb.ToString();
        }

        // ---------------- SQL UPDATE (только НЕпустые поля) ----------------
        public static string BuildSqlUpdate(IReadOnlyList<WikiRec> recs, string table)
        {
            var sb = new StringBuilder();
            sb.AppendLine("-- ============================================================");
            sb.AppendLine("-- AS-1892 (N4.Rudiment.Team) | SQL UPDATE таблицы " + table);
            sb.AppendLine("-- Сформирован: " + DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"));
            sb.AppendLine("-- Обновляются ТОЛЬКО непустые поля (NULL/пустые НЕ затирают данные,");
            sb.AppendLine("-- которые уже есть в таблице). Ключ: obj_name.");
            sb.AppendLine("-- Строки без обновляемых полей пропущены (-- no-op).");
            sb.AppendLine("-- =====");
            sb.AppendLine();
            foreach (var r in recs)
            {
                if (string.IsNullOrEmpty(r.ObjName)) continue;
                var sets = new List<string>();
                void AddIf(string col, string value)
                {
                    if (!string.IsNullOrEmpty(value)) sets.Add(col + " = " + SqlN(value));
                }
                AddIf("described_earlier", r.DescribedEarlier);
                AddIf("obj_desc", r.Description);
                AddIf("crud_read_only", r.CrudReadOnly);
                AddIf("master_system", r.MasterSystem);
                AddIf("to_postgres", r.ToPostgres);
                AddIf("replication_flag", r.Replication);
                AddIf("data_sync", r.DataSync);
                AddIf("is_proxy", r.IsProxy);
                AddIf("proxy_target", r.ProxyTarget);
                AddIf("base_db", r.BaseDb);
                if (sets.Count == 0)
                {
                    sb.AppendLine("-- no-op: " + r.ObjName);
                    continue;
                }
                sb.Append("UPDATE ").Append(table).Append(" SET ");
                sb.Append(string.Join(", ", sets));
                sb.Append(" WHERE obj_name = '").Append(SqlEsc(r.ObjName)).AppendLine("';");
            }
            sb.AppendLine();
            sb.AppendLine("go");
            return sb.ToString();
        }

        // ---------------- SQL с проверкой (ASA): есть строка -> UPDATE, нет -> INSERT ----------------
        public static string BuildSqlCheck(IReadOnlyList<WikiRec> recs, string table)
        {
            var sb = new StringBuilder();
            sb.AppendLine("-- ============================================================");
            sb.AppendLine("-- AS-1892 (N4.Rudiment.Team) | SQL с проверкой (ASA) для таблицы " + table);
            sb.AppendLine("-- Сформирован: " + DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"));
            sb.AppendLine("-- Логика (строго ASA/Sybase): если строка с obj_name ЕСТЬ -> UPDATE,");
            sb.AppendLine("-- если НЕТ -> INSERT. UPDATE обновляет только непустые поля;");
            sb.AppendLine("-- INSERT вставляет все колонки (пустые -> NULL).");
            sb.AppendLine("-- =====");
            sb.AppendLine();
            foreach (var r in recs)
            {
                if (string.IsNullOrEmpty(r.ObjName)) continue;
                var sets = new List<string>();
                void AddIf(string col, string value)
                {
                    if (!string.IsNullOrEmpty(value)) sets.Add(col + " = " + SqlN(value));
                }
                AddIf("described_earlier", r.DescribedEarlier);
                AddIf("obj_desc", r.Description);
                AddIf("crud_read_only", r.CrudReadOnly);
                AddIf("master_system", r.MasterSystem);
                AddIf("to_postgres", r.ToPostgres);
                AddIf("replication_flag", r.Replication);
                AddIf("data_sync", r.DataSync);
                AddIf("is_proxy", r.IsProxy);
                AddIf("proxy_target", r.ProxyTarget);
                AddIf("base_db", r.BaseDb);

                sb.AppendLine("if exists (select 1 from " + table + " where obj_name = '" + SqlEsc(r.ObjName) + "')");
                sb.AppendLine("begin");
                if (sets.Count == 0)
                    sb.AppendLine("    -- обновлять нечего (все поля пустые): строка не изменяется");
                else
                {
                    sb.Append("    update ").Append(table).Append(" set ");
                    sb.Append(string.Join(", ", sets));
                    sb.Append(" where obj_name = '").Append(SqlEsc(r.ObjName)).AppendLine("';");
                }
                sb.AppendLine("end");
                sb.AppendLine("else");
                sb.AppendLine("begin");
                sb.Append("    insert into ").Append(table).Append(" (").Append(InsertCols).AppendLine(")");
                sb.Append("    values (").Append(SqlI(r.Num)).Append(", ")
                  .Append(SqlV(r.ObjName)).Append(", ")
                  .Append(SqlN(r.DescribedEarlier)).Append(", ")
                  .Append(SqlN(r.Description)).Append(", ")
                  .Append(SqlI(r.FieldsCnt)).Append(", ")
                  .Append(SqlI(r.IndexesCnt)).Append(", ")
                  .Append(SqlI(r.ReadsCnt)).Append(", ")
                  .Append(SqlI(r.SizeKb)).Append(", ")
                  .Append(SqlI(r.RowsCnt)).Append(", ")
                  .Append(SqlN(r.CrudReadOnly)).Append(", ")
                  .Append(SqlN(r.MasterSystem)).Append(", ")
                  .Append(SqlN(r.ToPostgres)).Append(", ")
                  .Append("NULL, ")                                     // moved_postgres_ddl
                  .Append(SqlN(r.Replication)).Append(", ")
                  .Append(SqlN(r.DataSync)).Append(", ")
                  .Append(SqlI(r.LoadTimeMin)).Append(", ")
                  .Append(SqlN(r.IsProxy)).Append(", ")
                  .Append(SqlN(r.ProxyTarget)).Append(", ")
                  .Append(SqlN(r.BaseDb)).Append(", ")
                  .Append("NULL, NULL);").AppendLine();
                sb.AppendLine("end");
                sb.AppendLine("go");
                sb.AppendLine();
            }
            return sb.ToString();
        }

        // ---------------- HTML (таблица wiki, 18 колонок) ----------------
        public static string BuildHtml(IReadOnlyList<WikiRec> recs, string title)
        {
            var sb = new StringBuilder();
            sb.AppendLine("<!DOCTYPE html>");
            sb.AppendLine("<html lang=\"ru\"><head><meta charset=\"utf-8\">");
            sb.AppendLine("<title>" + HtmlEsc(title) + "</title>");
            sb.AppendLine("<style>");
            sb.AppendLine("body{font-family:Segoe UI,Arial,sans-serif;font-size:12px;background:#fff;color:#1A202C}");
            sb.AppendLine("h1{color:#1A3A60;font-size:18px}");
            sb.AppendLine("table{border-collapse:collapse;width:100%;margin-top:8px}");
            sb.AppendLine("th{background:#1A3A60;color:#fff;padding:5px 6px;border:1px solid #1A3A60;text-align:left;font-weight:bold;white-space:nowrap}");
            sb.AppendLine("td{border:1px solid #C8D0DA;padding:4px 6px;vertical-align:top}");
            sb.AppendLine("tr:nth-child(even){background:#F5F7FA}");
            sb.AppendLine("</style></head><body>");
            sb.AppendLine("<h1>" + HtmlEsc(title) + "</h1>");
            sb.AppendLine("<p>Сформирован: " + DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + " — объектов: " + recs.Count + "</p>");
            sb.AppendLine(BuildWikiTableHtml(recs));
            sb.AppendLine("</body></html>");
            return sb.ToString();
        }

        /// <summary>Только HTML-таблица (18 колонок wiki) — для вставки в страницу Confluence (body.storage).</summary>
        public static string BuildWikiTableHtml(IReadOnlyList<WikiRec> recs)
        {
            var sb = new StringBuilder();
            sb.AppendLine("<table>");
            sb.Append("<tr>");
            foreach (var h in WikiRec.Header) sb.Append("<th>").Append(HtmlEsc(h)).Append("</th>");
            sb.AppendLine("</tr>");
            foreach (var r in recs)
            {
                sb.Append("<tr>");
                foreach (var cell in r.ToArray()) sb.Append("<td>").Append(HtmlEsc(cell)).Append("</td>");
                sb.AppendLine("</tr>");
            }
            sb.AppendLine("</table>");
            return sb.ToString();
        }

        // ---------------- XLS (SpreadsheetML 2003 XML) ----------------
        public static string BuildXls(IReadOnlyList<WikiRec> recs, string title)
        {
            var sb = new StringBuilder();
            sb.AppendLine("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");
            sb.AppendLine("<?mso-application progid=\"Excel.Sheet\"?>");
            sb.AppendLine("<Workbook xmlns=\"urn:schemas-microsoft-com:office:spreadsheet\"");
            sb.AppendLine(" xmlns:ss=\"urn:schemas-microsoft-com:office:spreadsheet\"");
            sb.AppendLine(" xmlns:o=\"urn:schemas-microsoft-com:office:office\">");
            sb.AppendLine("<Styles>");
            sb.AppendLine("<Style ss:ID=\"hdr\"><Font ss:Bold=\"1\" ss:Color=\"#FFFFFF\"/><Interior ss:Color=\"#1A3A60\" ss:Pattern=\"Solid\"/></Style>");
            sb.AppendLine("<Style ss:ID=\"alt\"><Interior ss:Color=\"#F5F7FA\" ss:Pattern=\"Solid\"/></Style>");
            sb.AppendLine("</Styles>");
            sb.AppendLine("<Worksheet ss:Name=\"Объекты\">");
            sb.AppendLine("<Table>");
            sb.Append("<Row>");
            foreach (var h in WikiRec.Header)
                sb.Append("<Cell ss:StyleID=\"hdr\"><Data ss:Type=\"String\">").Append(XmlEsc(h)).Append("</Data></Cell>");
            sb.AppendLine("</Row>");
            int i = 0;
            foreach (var r in recs)
            {
                var style = (i % 2 == 1) ? " ss:StyleID=\"alt\"" : "";
                sb.Append("<Row>");
                foreach (var cell in r.ToArray())
                    sb.Append("<Cell").Append(style).Append("><Data ss:Type=\"String\">").Append(XmlEsc(cell)).Append("</Data></Cell>");
                sb.AppendLine("</Row>");
                i++;
            }
            sb.AppendLine("</Table>");
            sb.AppendLine("</Worksheet>");
            sb.AppendLine("</Workbook>");
            return sb.ToString();
        }

        // ---------------- Помощники ----------------
        static string SqlN(string s) => string.IsNullOrEmpty(s) ? "NULL" : "'" + SqlEsc(s) + "'";
        static string SqlV(string s) => "'" + SqlEsc(s) + "'";
        static string SqlI(string s) => string.IsNullOrEmpty(s) ? "NULL" : s;
        static string XmlEsc(string s) => (s ?? "")
            .Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;")
            .Replace("\"", "&quot;").Replace("\n", "&#10;").Replace("\r", "");
    }
}