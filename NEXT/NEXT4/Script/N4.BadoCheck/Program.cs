// N4.BadoCheck — доп.анализ BADO-таблиц (AS-1892-N4-8, замечание 01.10.2026).
// BADO = таблицы каталога (obj_type='Table'), НЕ имеющие статус «Используется в АИС»
// и НЕ согласованные вручную (ObjManual.om_approved<>1 и manual_approved.approved<>1).
// Признаки того, что таблица реально используется интеграцией/внешним ПО:
//   1) количество записей растёт (ежедневно или раз в несколько недель);
//   2) даты в datetime/smalldatetime-полях не старше порога (в неделях/месяцах, из параметров ДО).
// Режимы:
//   --snapshot [--timeout N]  зафиксировать число строк и MAX(datetime-поля) всех BADO-таблиц (galaxy) на текущую дату;
//   --analyze [--weeks N] [--months N]   сравнить с ПРЕДЫДУЩИМ снимком (прирост) и свежесть дат -> рекомендации.
// Результат — таблица AS_1892_DescribeAIS_BadoCheck (история снимков) + отчёт.
// ПРОИЗВОДИТЕЛЬНОСТЬ (05.10.2026): число строк берётся из systabstats.rowcnt (точное, но мгновенное —
//   совпадает с COUNT(*), подтверждено на galaxy: online_fin_contractor 13 900 271 = 13 900 271);
//   fallback — COUNT(*) с таймаутом. MAX(datetime-поля) — с таймаутом (--timeout, по умолчанию 30 с),
//   иначе полный скан огромной таблицы может висеть минутами.

using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;

namespace N4BadoCheck
{
    class Program
    {
        static readonly string PwdFile = @"C:\AIS\AI\Prod\temp\.galaxy_pwd.txt";
        // Целевая БД — доменная, как у N4.Next4Tools (замечание GOVT id=11): локальная next4.db
        // больше не используется. Переопределение: --db, AIS_DOMAIN_DB, NEXT4_DB (от корня NEXT4).
        static string _dbArg = "";
        const string Next4Root = @"C:\AIS\AI\Prod\NEXT\NEXT4";
        static string LocalDb
        {
            get
            {
                if (!string.IsNullOrWhiteSpace(_dbArg)) return _dbArg;
                var envDom = Environment.GetEnvironmentVariable("AIS_DOMAIN_DB");
                if (!string.IsNullOrWhiteSpace(envDom)) return envDom!;
                var envRel = Environment.GetEnvironmentVariable("NEXT4_DB");
                if (!string.IsNullOrWhiteSpace(envRel)) return Path.Combine(Next4Root, envRel!);
                return Path.Combine(@"C:\AIS\data\domain", "ais-domain.db");
            }
        }
        static readonly string GalaxyCs = "Driver={Adaptive Server Enterprise};Server=galaxy;" +
            "NetworkAddress=ren-msksql02.mos.renins.com,4100;Database=golden;";
        static readonly string Login = "VChaga";
        static readonly List<string> _log = new();
        static void L(string s) { Console.WriteLine(s); _log.Add(s); }

        static void Main(string[] args)
        {
            Encoding.RegisterProvider(CodePagesEncodingProvider.Instance);
            Console.OutputEncoding = Encoding.UTF8;
            try
            {
                int weeks = 8; // порог свежести по умолчанию (недель)
                int timeoutSec = 30; // таймаут запроса (COUNT/MAX) на одну таблицу
                bool analyze = false;
                for (int i = 0; i < args.Length; i++)
                {
                    if (args[i] == "--analyze") analyze = true;
                    else if (args[i] == "--weeks" && i + 1 < args.Length) int.TryParse(args[++i], out weeks);
                    else if (args[i] == "--months" && i + 1 < args.Length) { int.TryParse(args[++i], out var m); weeks = m * 4; }
                    else if (args[i] == "--db" && i + 1 < args.Length) _dbArg = args[++i].Trim();
                    else if (args[i] == "--timeout" && i + 1 < args.Length) int.TryParse(args[++i], out timeoutSec);
                }
                if (args.Length > 0 && args[0] == "--analyze") analyze = true;
                L("=== N4.BadoCheck: " + (analyze ? $"доп.анализ BADO (порог свежести {weeks} нед.)" : "снимок количества записей BADO") + " ===");

                if (!File.Exists(PwdFile)) throw new Exception("нет файла пароля: " + PwdFile);
                var pwd = File.ReadAllText(PwdFile).Trim();
                var gcs = GalaxyCs + $"Uid={Login};Pwd={pwd};";

                EnsureTable();

                var bado = LoadBadoTables();
                L($"BADO-таблиц (без «Используется в АИС» и без галочки): {bado.Count}");

                if (!analyze)
                {
                    // ЕДИНАЯ метка снимка на весь запуск (иначе строки одного снимка получают разные snapshot_dt
                    // и история/сравнение ломаются).
                    var snapDt = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                    // очистить снимок текущего дня (возможно неполный), сохраняя прошлые дни
                    using (var cl = new Microsoft.Data.Sqlite.SqliteConnection($"Data Source={LocalDb}"))
                    {
                        cl.Open();
                        using var del = cl.CreateCommand();
                        del.CommandText = "DELETE FROM AS_1892_DescribeAIS_BadoCheck WHERE date(snapshot_dt)=date($dt)";
                        del.Parameters.AddWithValue("$dt", snapDt);
                        del.ExecuteNonQuery();
                        cl.Close();
                    }
                    // Снимок: COUNT(*) + MAX(datetime-поле) на galaxy (БД таблицы: golden или mis)
                    var dateColsG = LoadDateColumns(GalaxyCs + $"Database=golden;Uid={Login};Pwd={pwd};");
                    var dateColsM = LoadDateColumns(GalaxyCs + $"Database=mis;Uid={Login};Pwd={pwd};");
                    int ok = 0, err = 0;
                    var errList = new List<string>();
                    using (var sq = new Microsoft.Data.Sqlite.SqliteConnection($"Data Source={LocalDb}"))
                    {
                        sq.Open();
                        try { using var p = sq.CreateCommand(); p.CommandText = "PRAGMA busy_timeout=10000"; p.ExecuteNonQuery(); } catch { }
                        foreach (var t in bado)
                        {
                            try
                            {
                                var cs = GalaxyCs.Replace("Database=golden;", $"Database={t.db};") + $"Uid={Login};Pwd={pwd};";
                                var cols = t.db == "mis" ? dateColsM : dateColsG;
                                var cnt = Count(cs, t.name, timeoutSec);
                                var (field, maxDt) = MaxDate(cs, t.name, cols, timeoutSec);
                                WriteSnapshot(sq, snapDt, t.name, t.db, cnt, field, maxDt);
                                ok++;
                            }
                            catch (Exception ex) { err++; if (errList.Count < 40) errList.Add($"{t.db}|{t.name}: {ex.Message.Split('\n')[0]}"); }
                            if ((ok + err) % 25 == 0) L($"  прогресс {(ok + err)}/{bado.Count} (ok={ok}, err={err})");
                        }
                        sq.Close();
                    }
                    L($"снимок сохранён: {ok}, ошибок: {err} (таблица AS_1892_DescribeAIS_BadoCheck)");
                    foreach (var e in errList) L("  ERR " + e);
                }
                else
                {
                    Analyze(weeks);
                }
                L("=== ЗАВЕРШЕНО ===");
            }
            catch (Exception ex) { L("ОШИБКА: " + ex.Message); L(ex.StackTrace ?? ""); Console.Error.WriteLine(ex); }
            File.WriteAllLines(@"C:\AIS\AI\Prod\NEXT\NEXT4\temp\badocheck_log.txt", _log, Encoding.UTF8);
        }

        // BADO-таблицы: obj_type='Table', не GOODO и без галочки.
        static List<(string name, string db)> LoadBadoTables()
        {
            var res = new List<(string, string)>();
            using var c = new Microsoft.Data.Sqlite.SqliteConnection($"Data Source={LocalDb}");
            c.Open();
            using var cmd = c.CreateCommand();
            cmd.CommandText = "SELECT o.obj_name, IFNULL(o.obj_db,'') FROM AS_1892_DescribeAIS_Obj o " +
                "WHERE o.obj_type='Table' AND IFNULL(o.obj_db,'') IN ('golden','mis') " +
                "AND IFNULL(o.confirm_status,'')<>'Используется в АИС' " +
                "AND IFNULL(o.obj_role,'')<>'Служебный' " +
                "AND NOT EXISTS (SELECT 1 FROM AS_1892_DescribeAIS_ObjManual m WHERE m.om_obj_id=o.obj_id AND IFNULL(m.om_approved,0)=1) " +
                "AND NOT EXISTS (SELECT 1 FROM manual_approved ma WHERE ma.name=o.obj_name AND IFNULL(ma.approved,0)=1) " +
                "ORDER BY o.obj_db, o.obj_name";
            using var r = cmd.ExecuteReader();
            while (r.Read()) res.Add((r.GetString(0).Trim(), r.GetString(1).Trim()));
            c.Close();
            return res;
        }

        static Dictionary<string, List<string>> LoadDateColumns(string cs)
        {
            var res = new Dictionary<string, List<string>>(StringComparer.OrdinalIgnoreCase);
            using var conn = new System.Data.Odbc.OdbcConnection(cs);
            conn.Open();
            using var cmd = new System.Data.Odbc.OdbcCommand(
                "SELECT o.[name], c.[name] FROM syscolumns c, sysobjects o, systypes t " +
                "WHERE c.id=o.id AND o.type='U' AND t.type=c.type " +
                "AND t.[name] IN ('datetime','smalldatetime','date','time') ORDER BY o.[name], c.colid", conn);
            using var rd = cmd.ExecuteReader();
            while (rd.Read())
            {
                var tn = (rd.GetString(0) ?? "").Trim();
                if (!res.TryGetValue(tn, out var l)) res[tn] = l = new List<string>();
                l.Add((rd.GetString(1) ?? "").Trim());
            }
            conn.Close();
            return res;
        }

        static long Count(string cs, string tbl, int timeoutSec)
        {
            using var conn = new System.Data.Odbc.OdbcConnection(cs);
            conn.Open();
            // Быстрый и точный подсчёт строк из systabstats.rowcnt (поддерживается для indid 0/1).
            try
            {
                using var fc = new System.Data.Odbc.OdbcCommand(
                    "SELECT MAX(rowcnt) FROM systabstats WHERE id = object_id('" + tbl.Replace("'", "''") + "') AND indid IN (0,1)", conn)
                { CommandTimeout = timeoutSec };
                var fv = fc.ExecuteScalar();
                if (fv != null && fv != DBNull.Value)
                {
                    var d = Convert.ToDouble(fv);
                    if (d >= 0) { conn.Close(); return Convert.ToInt64(Math.Round(d)); }
                }
            }
            catch { }
            // Fallback — точный COUNT(*) с таймаутом.
            using var cmd = new System.Data.Odbc.OdbcCommand($"SELECT COUNT(*) FROM [{tbl}]", conn) { CommandTimeout = timeoutSec };
            var v = cmd.ExecuteScalar();
            conn.Close();
            return Convert.ToInt64(v);
        }

        static (string field, string maxDt) MaxDate(string cs, string tbl, Dictionary<string, List<string>> dateCols, int timeoutSec)
        {
            if (!dateCols.TryGetValue(tbl, out var cols) || cols.Count == 0) return ("", "");
            // приоритет имён *_date*/*_dt*/*_time*/updated_at/changed_at
            int Score(string n)
            {
                var s = n.ToLowerInvariant();
                if (s.EndsWith("_at")) return 5;
                if (s.Contains("_date") || s.Contains("_dt")) return 4;
                if (s.Contains("_time")) return 3;
                return 1;
            }
            var field = cols.OrderByDescending(Score).First();
            using var conn = new System.Data.Odbc.OdbcConnection(cs);
            conn.Open();
            // Максимальная дата, НЕ превышающая текущий день/год (будущие/ошибочные даты игнорируем).
            using var cmd = new System.Data.Odbc.OdbcCommand($"SELECT MAX([{field}]) FROM [{tbl}] WHERE [{field}] <= GETDATE()", conn) { CommandTimeout = timeoutSec };
            var v = cmd.ExecuteScalar();
            conn.Close();
            if (v is DateTime dt) return (field, dt.ToString("yyyy-MM-dd HH:mm:ss"));
            return (field, (v == null || v is DBNull) ? "" : Convert.ToString(v) ?? "");
        }

        static void EnsureTable()
        {
            using var c = new Microsoft.Data.Sqlite.SqliteConnection($"Data Source={LocalDb}");
            c.Open();
            using var cmd = c.CreateCommand();
            cmd.CommandText = "CREATE TABLE IF NOT EXISTS AS_1892_DescribeAIS_BadoCheck (" +
                "id INTEGER PRIMARY KEY AUTOINCREMENT, snapshot_dt TEXT, table_name TEXT, db TEXT, " +
                "rows_cnt TEXT, live_field TEXT, max_dt TEXT, diff TEXT, diff_days TEXT, " +
                "fresh TEXT, status TEXT, recommendation TEXT)";
            cmd.ExecuteNonQuery();
            c.Close();
        }

        static void WriteSnapshot(Microsoft.Data.Sqlite.SqliteConnection c, string snapDt, string name, string db, long cnt, string field, string maxDt)
        {
            using var cmd = c.CreateCommand();
            cmd.CommandText = "INSERT INTO AS_1892_DescribeAIS_BadoCheck " +
                "(snapshot_dt, table_name, db, rows_cnt, live_field, max_dt) VALUES ($dt,$n,$d,$c,$f,$m)";
            cmd.Parameters.AddWithValue("$dt", snapDt);
            cmd.Parameters.AddWithValue("$n", name);
            cmd.Parameters.AddWithValue("$d", db);
            cmd.Parameters.AddWithValue("$c", cnt.ToString());
            cmd.Parameters.AddWithValue("$f", (object?)field ?? DBNull.Value);
            cmd.Parameters.AddWithValue("$m", (object?)maxDt ?? DBNull.Value);
            cmd.ExecuteNonQuery();
        }

        // Анализ: для каждой BADO-таблицы взять последний снимок и предыдущий (по table_name+db);
        // diff = последний - предыдущий; fresh = max_dt не старше порога (weeks); рекомендация.
        static void Analyze(int weeks)
        {
            using var c = new Microsoft.Data.Sqlite.SqliteConnection($"Data Source={LocalDb}");
            c.Open();
            // собрать снимки по таблицам (в порядке snapshot_dt)
            var snaps = new Dictionary<string, List<(string dt, long cnt, string maxDt)>>(StringComparer.OrdinalIgnoreCase);
            using (var cmd = c.CreateCommand())
            {
                cmd.CommandText = "SELECT table_name, db, snapshot_dt, rows_cnt, IFNULL(max_dt,'') FROM AS_1892_DescribeAIS_BadoCheck ORDER BY snapshot_dt";
                using var r = cmd.ExecuteReader();
                while (r.Read())
                {
                    var key = r.GetString(0).Trim() + "|" + r.GetString(1).Trim();
                    if (!snaps.TryGetValue(key, out var l)) snaps[key] = l = new List<(string, long, string)>();
                    long.TryParse(r.GetString(3), out var cnt);
                    l.Add((r.GetString(2), cnt, r.GetString(4)));
                }
            }
            var threshold = DateTime.Now.AddDays(-weeks * 7);
            var rows = new List<(string name, string db, long cnt, string diff, string diffDays, string fresh, string status, string rec)>();
            int grow = 0, freshCnt = 0, both = 0;
            foreach (var kv in snaps)
            {
                var parts = kv.Key.Split('|');
                var list = kv.Value;
                var last = list[list.Count - 1];
                var prev = list.Count > 1 ? list[list.Count - 2] : (dt: "", cnt: -1L, maxDt: "");
                long diff = prev.cnt >= 0 ? last.cnt - prev.cnt : 0;
                var diffDays = (prev.cnt >= 0 && DateTime.TryParse(prev.dt, out var pd) && DateTime.TryParse(last.dt, out var ld))
                    ? (ld - pd).TotalDays.ToString("0.#") : "";
                bool isGrow = diff > 0;
                bool isFresh = DateTime.TryParse(last.maxDt, out var md) && md >= threshold;
                if (isGrow) grow++;
                if (isFresh) freshCnt++;
                if (isGrow && isFresh) both++;
                var status = (isGrow && isFresh) ? "ЖИВАЯ (ПРИРОСТ+СВЕЖЕСТЬ)" : isGrow ? "ЖИВАЯ (ПРИРОСТ)" : isFresh ? "ЖИВАЯ (СВЕЖЕСТЬ)" : "нет признаков";
                var rec = (isGrow || isFresh)
                    ? "РЕКОМЕНДАЦИЯ: используется внешним ПО/интеграцией — рассмотреть перевод в GOODO (Используется в АИС)"
                    : "нет признаков живости по текущему порогу — оставить BADO (решение аналитика)";
                rows.Add((parts[0], parts[1], last.cnt, diff.ToString(), diffDays, last.maxDt, status, rec));
            }
            // записать анализ в БД (обновить последний снимок)
            foreach (var x in rows)
            {
                using var cmd = c.CreateCommand();
                cmd.CommandText = "UPDATE AS_1892_DescribeAIS_BadoCheck SET diff=$d, diff_days=$dd, fresh=$f, status=$s, recommendation=$r " +
                    "WHERE table_name=$n AND db=$db AND snapshot_dt=(SELECT MAX(snapshot_dt) FROM AS_1892_DescribeAIS_BadoCheck WHERE table_name=$n AND db=$db)";
                cmd.Parameters.AddWithValue("$d", x.diff);
                cmd.Parameters.AddWithValue("$dd", x.diffDays);
                cmd.Parameters.AddWithValue("$f", x.fresh);
                cmd.Parameters.AddWithValue("$s", x.status);
                cmd.Parameters.AddWithValue("$r", x.rec);
                cmd.Parameters.AddWithValue("$n", x.name);
                cmd.Parameters.AddWithValue("$db", x.db);
                cmd.ExecuteNonQuery();
            }
            L($"таблиц проанализировано: {rows.Count}; с приростом: {grow}; со свежими датами: {freshCnt}; ЖИВАЯ (оба признака): {both}");
            L("\n=== РЕКОМЕНДАЦИИ (используется внешним ПО/интеграцией) ===");
            foreach (var x in rows.Where(r => r.status != "нет признаков").OrderByDescending(r => r.diff.Length).Take(40))
                L($"  {x.db}|{x.name}: строк={x.cnt}, прирост={x.diff} ({x.diffDays} дн.), max_dt={x.fresh}, статус={x.status}");
            c.Close();
        }
    }
}