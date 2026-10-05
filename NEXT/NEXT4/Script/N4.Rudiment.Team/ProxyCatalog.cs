// ProxyCatalog — AS-1892 (ДО_NEXT): справочник прокси-таблиц ASE golden/mis.
//
// НАЗНАЧЕНИЕ
//   Для выгрузки в wiki (колонки «ПРИЗНАК PROXY» / «КУДА СМОТРИТ PROXY») и
//   отображения в окнах ДО_NEXT: «куда смотрит» объект-прокси.
//
// ИСТОЧНИКИ (проверено на galaxy 01.10.2026, см. NEXT4\Script\sysattr_join_probe.py):
//   1. Признак Proxy = Yes  -> sysobjects.sysstat2 & 2048 (=2048).
//      В golden 31 объект, в mis 30.
//   2. Remote-цель -> sysattributes: class = 9 (класс прокси-объектов),
//      sysattributes.object = sysobjects.id, sysattributes.char_value = remote-строка.
//      Один SELECT на БД (31/30 строк), без хранимых процедур и temp-таблиц.
//
//   ПОЧЕМУ НЕ sp_helpobjectdef (история решения, 01.10.2026):
//     Первая реализация брала remote-цель из `EXEC sp_helpobjectdef`. Процедура внутри
//     делает `SELECT INTO #sphelpobjectdef2rs` (через sp_autoformat) и требует autocommit:
//       * ODBC ASE в режиме autocommit=false → ошибка 226
//         «SELECT INTO command not allowed within multi-statement transaction»
//         + 17260 «Can't run sp_autoformat from within a transaction»
//       * `SET CHAINED OFF` в этом режиме тоже запрещён (та же 226) — снять нельзя
//       * ключ `AutoCommit=true` в строке подключения драйвер ASE ODBC ИГНОРИРУЕТ
//         (проверено pyodbc: autocommit=false + AutoCommit=true → та же 226;
//          autocommit=true → работает, но System.Data.Odbc не даёт этим управлять)
//     Исключение проглатывалось catch-блоком, «куда смотрит прокси» оставалось пустым,
//     при этом признак Proxy = Yes отображался (он берётся из простого SELECT по sysobjects).
//     РЕШЕНИЕ: читать remote-цель обычным SELECT из sysattributes (class=9) —
//     работает в любом режиме транзакций, 1 запрос вместо EXEC-процедуры.
//
//   ФОРМАТ remote-строки (char_value), фактические значения:
//        loopback.golden.dbo.usp_get_cost_cent_by_pol_num   — RPC в loopback
//        prod_lnx.mis.dbo."city"                           — таблица- прокси на prod_lnx
//        ws_galaxy.XMLCONNECT.SmsMailServiceClass.SendMail — web-сервис
//        dwh_1C..ACCOUNT_ENTRIES.NO_AGENT                  — dblink-запрос (две точки)
//        /sybdata/sql02/sybase/ubin/LOG/spy.txt            — файл (без точек)
//        loopback.golden.dbo.usp_department_structure;2    — с суффиксом «;N» (кол-во колонок)
//     Суффикс «;N» отбрасывается — иначе имя не найти среди объектов каталога.
//
//   КЛЮЧ: "db|имя" в нижнем регистре — имена пересекаются между БД
//   (например dif_proxy_prod_lnx_mis_city есть и в golden, и в mis).

using System;
using System.Collections.Generic;
using System.Data.Odbc;

namespace N4.Rudiment.Team
{
    public static class ProxyCatalog
    {
        // Признак proxy-объекта: sysstat2 & 2048 (0x800) = proxy table (ASE).
        const string SelectProxyNames =
            "SELECT name FROM sysobjects WHERE (sysstat2 & 2048) = 2048 ORDER BY name";

        // Remote-цели всех прокси-объектов БД одним SELECT (class=9, object = sysobjects.id).
        const string SelectProxyTargets =
            "SELECT o.name, a.char_value " +
            "FROM sysattributes a, sysobjects o " +
            "WHERE a.class = 9 AND a.object = o.id";

        /// <summary>Ключ справочника: "db|имя" (lowercase).</summary>
        public static string Key(string db, string name) =>
            (db ?? "").Trim().ToLowerInvariant() + "|" + (name ?? "").Trim().ToLowerInvariant();

        /// <summary>
        /// Загрузить справочник для указанных БД. baseConnectionString — строка открытого
        /// подключения (сервер/логин/пароль берутся из неё, меняется только Database).
        /// Ошибки одной БД не прерывают загрузку остальных.
        /// </summary>
        public static Dictionary<string, string> Load(string baseConnectionString, params string[] databases)
        {
            var result = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
            if (string.IsNullOrEmpty(baseConnectionString) || databases == null) return result;

            foreach (var db in databases)
            {
                if (string.IsNullOrWhiteSpace(db)) continue;
                try
                {
                    var csb = new OdbcConnectionStringBuilder(baseConnectionString);
                    csb["Database"] = db;
                    using (var conn = new OdbcConnection(csb.ConnectionString))
                    {
                        conn.Open();
                        LoadDb(conn, db, result);
                    }
                }
                catch
                {
                    // Недоступная БД (нет прав/нет на сервере) не должна ронять выгрузку:
                    // её объекты просто останутся без признака proxy.
                }
            }
            return result;
        }

        static void LoadDb(OdbcConnection conn, string db, Dictionary<string, string> result)
        {
            // 1) Remote-цели прокси-объектов: sysattributes (class=9) JOIN sysobjects.
            var defs = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
            using (var cmd = new OdbcCommand(SelectProxyTargets, conn))
            using (var rd = cmd.ExecuteReader())
            {
                while (rd.Read())
                {
                    if (rd.IsDBNull(0)) continue;
                    var objName = rd.GetString(0).Trim();
                    if (objName.Length == 0) continue;
                    var target = rd.IsDBNull(1) ? "" : (rd.GetValue(1)?.ToString() ?? "").Trim();
                    if (target.Length == 0) continue;
                    defs[objName] = StripParamSuffix(target);
                }
            }
            // 2) Признак Proxy = Yes: sysstat2 & 2048. Ключ заводится для КАЖДОГО прокси
            //    (даже если char_value пуст) — по факту наличия ключа определяется признак
            //    «ПРИЗНАК PROXY = Yes», а его значение — «КУДА СМОТРИТ PROXY».
            using (var cmd = new OdbcCommand(SelectProxyNames, conn))
            using (var rd = cmd.ExecuteReader())
                while (rd.Read())
                {
                    if (rd.IsDBNull(0)) continue;
                    var name = rd.GetString(0).Trim();
                    if (name.Length == 0) continue;
                    defs.TryGetValue(name, out var target);
                    result[Key(db, name)] = target ?? "";
                }
        }

        // Убрать суффикс «;N» (число колонок) у remote-имени: "...usp_department_structure;2".
        static string StripParamSuffix(string target)
        {
            int semi = target.LastIndexOf(';');
            if (semi > 0 && semi < target.Length - 1)
            {
                var tail = target.Substring(semi + 1);
                bool allDigits = tail.Length > 0;
                foreach (var ch in tail)
                    if (ch < '0' || ch > '9') { allDigits = false; break; }
                if (allDigits) return target.Substring(0, semi);
            }
            return target;
        }
    }
}
