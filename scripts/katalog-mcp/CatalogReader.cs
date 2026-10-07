using System.Data;
using Katalog.Core;
using Microsoft.Data.Sqlite;

namespace KatalogMcp;

/// <summary>Чтение каталога Katalog из SQLite в режиме ТОЛЬКО ЧТЕНИЕ.
/// Никаких операций записи: соединение открывается с Mode=ReadOnly.</summary>
public sealed class CatalogReader : IDisposable
{
    private readonly SqliteConnection? _conn;
    private readonly bool _skipArchives = KatalogConfig.SkipArchiveLogs;

    public string DbPath { get; }
    public bool Available => _conn != null;
    public string? UnavailableReason { get; }

    public CatalogReader()
    {
        DbPath = KatalogConfig.DbPath;
        try
        {
            if (!File.Exists(DbPath))
            {
                UnavailableReason = $"Файл каталога не найден: {DbPath}";
                return;
            }
            var cs = new SqliteConnectionStringBuilder
            {
                DataSource = DbPath,
                Mode = SqliteOpenMode.ReadOnly,   // ← read-only на уровне драйвера
                Cache = SqliteCacheMode.Private
            };
            _conn = new SqliteConnection(cs.ToString());
            _conn.Open();
        }
        catch (Exception ex)
        {
            UnavailableReason = $"Каталог недоступен: {ex.Message}";
            _conn?.Dispose();
            _conn = null;
        }
    }

    private SqliteCommand Cmd(string sql, params (string, object?)[] args)
    {
        var cmd = _conn!.CreateCommand();
        cmd.CommandText = sql;
        foreach (var (name, val) in args)
            cmd.Parameters.AddWithValue(name, val ?? DBNull.Value);
        return cmd;
    }

    private static int NormalizeLimit(int limit) => Math.Clamp(limit, 1, 100);

    // ---------------- Сервисы ----------------

    public List<Dictionary<string, object?>> SearchServices(string query, int limit, bool archive = false)
    {
        var list = new List<Dictionary<string, object?>>();
        if (!Available || string.IsNullOrWhiteSpace(query)) return list;
        limit = NormalizeLimit(limit);
        var like = $"%{query}%";
        // По умолчанию возвращаем актуальные точки входа. Архив запрашивается
        // явно через archive=true и не смешивается с рабочим списком.
        var areaFilter = archive
            ? " AND (a.is_archived=1 OR a.is_current=0 OR e.is_current=0)"
            : " AND a.is_current=1 AND a.is_archived=0 AND e.is_current=1";
        using var cmd = Cmd(@"
            SELECT e.name, e.root_path, e.kind, e.state, e.goal, e.description,
                   MIN(a.name), MIN(a.launch_args), MIN(a.full_path), COUNT(a.id),
                   GROUP_CONCAT(CASE WHEN a.name LIKE $q OR a.launch_args LIKE $q
                                     THEN a.name || ' ' || COALESCE(a.launch_args,'') END)
            FROM entity e
            LEFT JOIN artifact a ON a.entity_id = e.id AND a.kind = 'Executable'
            WHERE (e.name LIKE $q OR e.goal LIKE $q OR e.description LIKE $q
                  OR a.name LIKE $q OR a.launch_args LIKE $q)" + areaFilter + @"
            GROUP BY e.id
            ORDER BY CASE WHEN e.name LIKE $q THEN 0 ELSE 1 END, e.kind, e.name
            LIMIT $lim", ("$q", like), ("$lim", limit * 2));
        using var r = cmd.ExecuteReader();
        while (r.Read())
        {
            var root = Str(r, 1);
            if (!archive && _skipArchives && KatalogConfig.IsArchiveOrLogPath(root)) continue;
            list.Add(new Dictionary<string, object?>
            {
                ["name"] = Str(r, 0),
                ["rootPath"] = root,
                ["project"] = root,
                ["projectPath"] = root,
                ["kind"] = Str(r, 2),
                ["state"] = Str(r, 3),
                ["goal"] = Str(r, 4),
                ["description"] = Str(r, 5),
                ["artifact"] = Str(r, 6),
                ["launchArgs"] = Str(r, 7),
                ["artifactPath"] = Str(r, 8),
                ["entryPoints"] = r.GetInt64(9),
                ["matchedEntries"] = Str(r, 10),
                ["area"] = archive ? "Archive" : "Current"
            });
            if (list.Count >= limit) break;
        }
        return list;
    }

    public Dictionary<string, object?>? GetService(string key, bool archive = false)
    {
        if (!Available || string.IsNullOrWhiteSpace(key)) return null;
        var like = $"%{key}%";
        using var cmd = Cmd(@"
            SELECT e.id, e.name, e.root_path, e.kind, e.state, e.recommendation,
                   e.goal, e.description, e.file_count,
                   a.name, a.full_path, a.launch_args
            FROM entity e
            LEFT JOIN artifact a ON a.entity_id = e.id
            WHERE e.name = $k COLLATE NOCASE
               OR e.root_path = $k COLLATE NOCASE
               OR e.name LIKE $q COLLATE NOCASE
               OR a.name = $k COLLATE NOCASE
               OR a.full_path = $k COLLATE NOCASE
               OR a.name LIKE $q COLLATE NOCASE
            ORDER BY CASE WHEN a.name = $k COLLATE NOCASE THEN 0
                          WHEN a.full_path = $k COLLATE NOCASE THEN 1
                          WHEN e.name = $k COLLATE NOCASE THEN 2
                          WHEN e.root_path = $k COLLATE NOCASE THEN 3
                          ELSE 4 END,
                     e.name, a.name
            LIMIT 1",
            ("$k", key), ("$q", like));
        using var r = cmd.ExecuteReader();
        if (!r.Read()) return null;

        var rootPath = Str(r, 2);
        if (_skipArchives && KatalogConfig.IsArchiveOrLogPath(rootPath)) return null;
        var id = r.GetInt64(0);
        var matchedArtifact = Str(r, 9);
        var svc = new Dictionary<string, object?>
        {
            ["id"] = id,
            ["name"] = Str(r, 1),
            ["rootPath"] = rootPath,
            ["project"] = rootPath,
            ["projectPath"] = rootPath,
            ["kind"] = Str(r, 3),
            ["state"] = Str(r, 4),
            ["recommendation"] = Str(r, 5),
            ["goal"] = Str(r, 6),
            ["description"] = Str(r, 7),
            ["fileCount"] = r.GetInt64(8),
            ["area"] = archive ? "Archive" : "Current",
            ["matchedArtifact"] = new Dictionary<string, object?>
            {
                ["name"] = matchedArtifact,
                ["path"] = Str(r, 10),
                ["launchArgs"] = Str(r, 11)
            }
        };

        var arts = new List<Dictionary<string, object?>>();
        using (var c2 = _conn!.CreateCommand())
        {
            c2.CommandText = "SELECT name, full_path, launch_args, description, kind FROM artifact WHERE entity_id = $id AND ($arch OR (is_current = 1 AND is_archived = 0)) ORDER BY kind, name";
            c2.Parameters.AddWithValue("$arch", archive ? 1 : 0);
            c2.Parameters.AddWithValue("$id", id);
            using var r2 = c2.ExecuteReader();
            while (r2.Read())
                arts.Add(new Dictionary<string, object?>
                {
                    ["name"] = Str(r2, 0),
                    ["path"] = Str(r2, 1),
                    ["launchArgs"] = Str(r2, 2),
                    ["description"] = Str(r2, 3),
                    ["kind"] = Str(r2, 4)
                });
        }
        svc["artifacts"] = arts;
        svc["docs"] = GetDocsOfEntity(id, 25, archive);
        return svc;
    }

    private List<Dictionary<string, object?>> GetDocsOfEntity(long entityId, int limit, bool archive = false)
    {
        var docs = new List<Dictionary<string, object?>>();
        using var cmd = Cmd(
            "SELECT name, title, fmt, description, full_path FROM doc WHERE entity_id = $id AND ($arch OR (is_current = 1 AND is_archived = 0 AND is_noise = 0 AND area <> 'Reference')) ORDER BY title LIMIT $lim",
            ("$id", entityId), ("$lim", limit), ("$arch", archive ? 1 : 0));
        using var r = cmd.ExecuteReader();
        while (r.Read())
            docs.Add(new Dictionary<string, object?>
            {
                ["name"] = Str(r, 0),
                ["title"] = Str(r, 1),
                ["fmt"] = Str(r, 2),
                ["description"] = Str(r, 3),
                ["path"] = Str(r, 4)
            });
        return docs;
    }

    // ---------------- Документы ----------------

    public List<Dictionary<string, object?>> SearchDocs(string query, string? fmt, string? project, int limit,
        bool archive = false, bool references = false)
    {
        var list = new List<Dictionary<string, object?>>();
        if (!Available || string.IsNullOrWhiteSpace(query)) return list;
        limit = NormalizeLimit(limit);
        var like = $"%{query}%";
        var areaFilter = archive
            ? " AND (d.is_archived=1 OR d.is_noise=1 OR (d.is_current=0 AND d.area='Current'))"
            : references
                ? " AND d.area='Reference'"
                : " AND d.is_current=1 AND d.is_archived=0 AND d.is_noise=0 AND d.area='Current'";
        using var cmd = Cmd(@"
            SELECT d.name, d.title, d.fmt, d.description, d.full_path, d.updated_at, e.name
            FROM doc d JOIN entity e ON e.id = d.entity_id
            WHERE (d.name LIKE $q OR d.title LIKE $q OR d.description LIKE $q)
              AND ($fmt IS NULL OR d.fmt = $fmt)
              AND ($proj IS NULL OR e.name LIKE $proj)" + areaFilter + @"
            ORDER BY CASE WHEN d.title LIKE $q THEN 0
                          WHEN d.name LIKE $q THEN 1
                          ELSE 2 END,
                     length(COALESCE(d.description,'')) DESC
            LIMIT $lim",
            ("$q", like), ("$fmt", (object?)fmt), ("$proj", (object?)project), ("$lim", limit));
        using var r = cmd.ExecuteReader();
        while (r.Read())
        {
            var path = Str(r, 4);
            if (!archive && !references && _skipArchives && KatalogConfig.IsArchiveOrLogPath(path)) continue;
            list.Add(new Dictionary<string, object?>
            {
                ["name"] = Str(r, 0),
                ["title"] = Str(r, 1),
                ["fmt"] = Str(r, 2),
                ["description"] = Str(r, 3),
                ["path"] = path,
                ["updated"] = Str(r, 5),
                ["project"] = Str(r, 6),
                ["area"] = archive ? "Archive" : references ? "Reference" : "Current",
                ["formats"] = Str(r, 2)
            });
            if (list.Count >= limit) break;
        }
        return list;
    }

    // ---------------- Сводка ----------------

    public Dictionary<string, object?> Overview()
    {
        var d = new Dictionary<string, object?>();
        if (!Available) return d;
        d["entities"] = Scalar("SELECT COUNT(*) FROM entity");
        d["documents"] = Scalar("SELECT COUNT(*) FROM doc");
        d["documentsCurrent"] = Scalar("SELECT COUNT(*) FROM doc WHERE is_current=1 AND is_noise=0 AND area='Current'");
        d["documentsArchive"] = Scalar("SELECT COUNT(*) FROM doc WHERE is_archived=1 OR is_noise=1 OR (is_current=0 AND area='Current')");
        d["documentGroups"] = Scalar("SELECT COUNT(*) FROM doc_group");
        d["documentGroupsCurrent"] = Scalar("SELECT COUNT(*) FROM doc_group WHERE area='Current'");
        d["services"] = Scalar("SELECT COUNT(*) FROM artifact WHERE kind = 'Executable' AND is_current=1");
        d["servicesArchive"] = Scalar("SELECT COUNT(*) FROM artifact WHERE kind = 'Executable' AND is_archived=1");
        d["mcpServers"] = Scalar("SELECT COUNT(*) FROM mcp_server");

        var kinds = new List<Dictionary<string, object?>>();
        using (var c = _conn!.CreateCommand())
        {
            c.CommandText = "SELECT kind, COUNT(*) FROM entity GROUP BY kind ORDER BY COUNT(*) DESC";
            using var r = c.ExecuteReader();
            while (r.Read())
                kinds.Add(new Dictionary<string, object?> { ["kind"] = Str(r, 0), ["count"] = r.GetInt64(1) });
        }
        d["byKind"] = kinds;

        var states = new List<Dictionary<string, object?>>();
        using (var c = _conn!.CreateCommand())
        {
            c.CommandText = "SELECT state, COUNT(*) FROM entity GROUP BY state ORDER BY COUNT(*) DESC";
            using var r = c.ExecuteReader();
            while (r.Read())
                states.Add(new Dictionary<string, object?> { ["state"] = Str(r, 0), ["count"] = r.GetInt64(1) });
        }
        d["byState"] = states;
        return d;
    }

    /// <summary>Последний успешный скан — для отчёта самопроверки.</summary>
    public string LastScan() => Available ? (Scalar("SELECT finished_at FROM scan_run ORDER BY id DESC LIMIT 1")?.ToString() ?? "") : "";

    private object? Scalar(string sql)
    {
        using var cmd = Cmd(sql);
        return cmd.ExecuteScalar();
    }

    private static string Str(IDataRecord r, int i)
        => r.IsDBNull(i) ? "" : r.GetValue(i)?.ToString() ?? "";

    public void Dispose() => _conn?.Dispose();
}
