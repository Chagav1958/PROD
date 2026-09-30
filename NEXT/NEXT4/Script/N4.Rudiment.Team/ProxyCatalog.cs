// ProxyCatalog — AS-1892 (ДО_NEXT): справочник прокси-таблиц ASE golden/mis.
//
// НАЗНАЧЕНИЕ
//   Для выгрузки в wiki (колонки «ПРИЗНАК PROXY» / «КУДА СМОТРИТ PROXY») и
//   отображения в окнах ДО_NEXT: «куда смотрит» объект-прокси.
//
// ИСТОЧНИКИ (проверено в БД dev_ase15 30.09.2026, см. NEXT4\Script\proxy_probe.py):
//   1. Признак Proxy = Yes  -> sysobjects.sysstat2 & 2048 (=2048).
//      В golden 31 таблица, в mis 30.
//   2. Remote-цель (pathname) -> sp_helpobjectdef: в sysobjects/sysattributes
//      remote-имени НЕТ (проверено select *), его отдаёт только эта процедура
//      (документация ASE: «sp_helpobjectdef [objname] ... as it is defined in
//      the sysattributes table»). Без параметров процедура возвращает ВСЕ
//      определения БД одним вызовом — 1 EXEC на БД вместо 61.
//   3. Фактический формат строки (isql, golden/mis):
//        owner | object | type | pathname | tran | mode
//        dbo     name     rpc   loopback.golden.dbo.usp_xxx implicit transactional
//      pathname содержит точки (server.db.owner.object); в mis встречается и
//      file-объект вида /sybdata/.../spy.txt — поэтому надёжнее брать 4-ю колонку,
//      а по точкам — только как запасной вариант.
//   4. sp_helpobjectdef из контекста чужой БД даёт ошибку
//      «Object does not exist in this database» — для mis нужен вызов
//      mis..sp_helpobjectdef, т.е. подключение с Database=mis.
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
        // Признак proxy-таблицы: sysstat2 & 2048 (0x800) = proxy table (ASE).
        const string SelectProxyNames =
            "SELECT name FROM sysobjects WHERE (sysstat2 & 2048) = 2048 ORDER BY name";

        // Все remote-определения БД одним вызовом (без параметров).
        const string SelectAllDefs = "EXEC sp_helpobjectdef";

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
            // 1) Признак Proxy = Yes: sysstat2 & 2048.
            var proxyNames = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            using (var cmd = new OdbcCommand(SelectProxyNames, conn))
            using (var rd = cmd.ExecuteReader())
                while (rd.Read())
                    if (!rd.IsDBNull(0)) proxyNames.Add(rd.GetString(0).Trim());
            if (proxyNames.Count == 0) return;

            // 2) Remote-цели: один EXEC sp_helpobjectdef на БД (все определения).
            var defs = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
            using (var cmd = new OdbcCommand(SelectAllDefs, conn))
            using (var rd = cmd.ExecuteReader())
            {
                do
                {
                    while (rd.Read())
                    {
                        var objName = Cell(rd, 1);
                        if (objName.Length == 0) continue;
                        defs[objName] = ExtractTarget(rd, objName);
                    }
                } while (rd.NextResult());
            }

            // 3) Сборка: ключ db|name только для таблиц с признаком Proxy = Yes.
            foreach (var name in proxyNames)
            {
                defs.TryGetValue(name, out var target);
                result[Key(db, name)] = target ?? "";
            }
        }

        static string Cell(System.Data.Common.DbDataReader rd, int i)
        {
            if (i < 0 || i >= rd.FieldCount || rd.IsDBNull(i)) return "";
            return (rd.GetValue(i)?.ToString() ?? "").Trim();
        }

        // Извлечь pathname из строки sp_helpobjectdef.
        static string ExtractTarget(System.Data.Common.DbDataReader rd, string objName)
        {
            // Канонический формат (6 колонок): owner | object | type | pathname | ...
            if (rd.FieldCount >= 4)
            {
                var p = Cell(rd, 3);
                if (p.Length > 0) return p;
            }
            // Запасной вариант: pathname всегда точечный (server.db.owner.obj | /path/file.txt).
            for (int i = 0; i < rd.FieldCount; i++)
            {
                var v = Cell(rd, i);
                if (v.Length > 0 && v.IndexOf('.') >= 0 &&
                    !string.Equals(v, objName, StringComparison.OrdinalIgnoreCase))
                    return v;
            }
            return "";
        }
    }
}
