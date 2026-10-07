using System.Text.RegularExpressions;
using Katalog.Core;

namespace MoveArch;

/// <summary>Решение по одному файлу: переносить или защитить. Это и есть
/// «прибор», который печатается в отчёте и кладётся в опись.</summary>
public sealed class MoveDecision
{
    public string Source { get; set; } = "";
    /// <summary>Относительный путь внутри исходного корня.</summary>
    public string RelPath { get; set; } = "";
    public string Name { get; set; } = "";
    public long SizeBytes { get; set; }
    /// <summary>Дата изменения файла (в описи — «дата создания» по требованию).</summary>
    public DateTime Modified { get; set; }
    public DateTime Created { get; set; }
    public string Area { get; set; } = "";
    public string Reason { get; set; } = "";
    public string Bucket { get; set; } = "";
    public string Destination { get; set; } = "";
    public string Project { get; set; } = "";
    public string Service { get; set; } = "";
    /// <summary>Пусто — переносить можно. Иначе причина защиты (R23).</summary>
    public string ProtectedReason { get; set; } = "";
    public bool Movable => ProtectedReason.Length == 0;
}

/// <summary>Планировщик переноса: обходит файловую систему и решает по каждому
/// файлу — в какую корзину его переносить либо почему он защищён.
/// ВАЖНО: ничего не переносит, только считает (режим --plan).</summary>
public sealed class MovePlanner
{
    private readonly MoveConfig _cfg;
    private readonly CatalogRules _rules;
    private readonly Dictionary<string, (string Project, string Service)> _known;
    /// <summary>Кэш «какие каталоги-снимки оставить» по родительской папке: без него
    /// каждое перемещаемое сканировало бы соседей заново.</summary>
    private readonly Dictionary<string, HashSet<string>> _snapshotKeep = new(StringComparer.OrdinalIgnoreCase);

    public MovePlanner(MoveConfig cfg, CatalogRules rules)
    {
        _cfg = cfg;
        _rules = rules;
        _known = LoadCatalogIndex(cfg.CatalogDb);
    }

    public List<MoveDecision> Decisions { get; } = new();

    /// <summary>Проект для отчёта — по корню C:\AIS\AI.</summary>
    public string ProjectOf(string file) => SplitProject(file).Item1;

    /// <summary>Сканирует корни и заполняет Decisions.</summary>
    public void Scan(Action<string>? progress = null)
    {
        foreach (var root in _cfg.ScanRoots)
        {
            if (!Directory.Exists(root)) continue;
            var files = EnumerateFiles(root, _cfg.SkipDirs, progress);
    
            foreach (var (file, rootDir) in files)
            {
                var d = Decide(file, rootDir);
                if (d == null) continue;
                Decisions.Add(d);
            }
        }
    }

    /// <summary>Решение по одному файлу.</summary>
    private MoveDecision? Decide(string file, string rootDir)
    {
        FileInfo fi;
        try { fi = new FileInfo(file); }
        catch { return null; }
        if (!fi.Exists) return null;

        var name = fi.Name;
        var ext = fi.Extension.ToLowerInvariant();
        var cls = _rules.Classify(file, name);

        var d = new MoveDecision
        {
            Source = file,
            RelPath = RelPath(rootDir, file),
            Name = name,
            SizeBytes = fi.Length,
            Modified = fi.LastWriteTime,
            Created = fi.CreationTime,
            Area = cls.Area,
            Reason = cls.Reason
        };
        if (_known.TryGetValue(file, out var info))
        {
            d.Project = info.Project;
            d.Service = info.Service;
        }
        // Шумовые файлы в каталоге не зна��тся — проект берём из пути,
        // иначе колонка «Проект» в описи была бы пустой
        if (string.IsNullOrWhiteSpace(d.Project)) d.Project = SplitProject(file).Item1;

        // 1) актуальное и справочники не трогаем никогда (R12)
        if (cls.IsCurrent)
        {
            d.ProtectedReason = "актуальный объект или справочник";
            return d;
        }

        // 2) корзина
        var bucket = _rules.BucketFor(cls.Reason, cls.Area);

        // 3) абсолютный запрет: секреты и рабочая конфигурация
        var stop = _rules.StopListReason(file, bucket);
        if (stop.Length > 0) { d.ProtectedReason = stop; return d; }

        // 4) защищённые корни (R12)
        if (_rules.IsProtectedRoot(file))
        {
            d.ProtectedReason = "защищённый корень (рабочий проект)";
            return d;
        }

        // 4а) служебные каталоги .venv, node_modules, bin, obj: без них
        // сервисы перестанут работать и собираться. На первом прогоне
        // сюда попадали venv сиbase-docs-mcp и ews-mcp (24 тыс. файлов).
        if (_rules.IsProtectedSegment(file))
        {
            d.ProtectedReason = "служебный каталог (.venv/venv/node_modules/bin/obj)";
            return d;
        }

        // 5) снимки: оставляем локально N самых свежих копий (R15)
        if (_rules.IsSnapshotPath(file) && KeepSnapshot(file))
        {
            d.ProtectedReason = $"снимок: оставляем {_cfg.SnapshotKeep} последние копии";
            return d;
        }

        // 6) минимальный возраст (R14)
        var minAge = _rules.MinAgeFor(cls.Reason);
        var ageDays = (DateTime.Now - fi.LastWriteTime).TotalDays;
        if (fi.LastWriteTime.Year < 2000) ageDays = -1;
        if (ageDays < minAge)
        {
            d.ProtectedReason = ageDays < 0
                ? "дата изменения неизвестна, порог " + minAge + " дн."
                : $"возраст {(int)ageDays} дн. < порога {minAge} дн.";
            return d;
        }

        // 7) защита по свежести — страхует работу активных сессий (R13)
        if (_rules.IsTooRecent(file, (int)ageDays, bucket))
        {
            d.ProtectedReason = $"изменён недавно (защита {_rules.RecentProtectDays} дн.)";
            return d;
        }

        d.Bucket = bucket;
        d.Destination = BuildDestination(bucket, file);
        return d;
    }

    /// <summary>Путь назначения: C:\AIS\AI_Archieve\&lt;корзина&gt;\&lt;проект&gt;\&lt;путь&gt;.
    /// Дата переноса добавляется к проекту, чтобы несколько запусков не смешивались.</summary>
    private string BuildDestination(string bucket, string file)
    {
        var stamp = DateTime.Now.ToString("yyyy_MM_dd__HH_mm");
        var (project, rest) = SplitProject(file);
        return Path.Combine(_cfg.ArchiveRoot, bucket, project + "__" + stamp, rest);
    }

    /// <summary>Отделяет проект (первая папка от C:\AIS\AI) от остатка пути.
    /// Остаток не содержит имени проекта — иначе в архиве оно дублировалось бы.</summary>
    private (string P, string R) SplitProject(string file)
    {
        var root = _cfg.ProjectRoot;
        if (file.StartsWith(root, StringComparison.OrdinalIgnoreCase))
        {
            var rel = file[root.Length..].TrimStart('\\');
            var parts = rel.Split('\\');
            if (parts.Length > 0 && parts[0].Length > 0)
            {
                var project = Sanitize(parts[0]);
                var rest = parts.Length > 1 ? string.Join('\\', parts[1..]) : parts[0];
                return (project, rest);
            }
        }
        // Файл вне C:\AIS\AI (например при --root): проект — имя папки
        foreach (var scanRoot in _cfg.ScanRoots)
        {
            if (!file.StartsWith(scanRoot, StringComparison.OrdinalIgnoreCase)) continue;
            var rel = file[scanRoot.Length..].TrimStart('\\');
            var parts = rel.Split('\\');
            var project = parts.Length > 1 ? Sanitize(parts[0]) : "корень";
            var rest = parts.Length > 1 ? string.Join('\\', parts[1..]) : parts[^1];
            return (project, rest);
        }
        return ("корень", Path.GetFileName(file));
    }

    private static string Sanitize(string name)
    {
        foreach (var c in Path.GetInvalidFileNameChars())
            name = name.Replace(c, '_');
        return name;
    }

    private static string RelPath(string root, string file)
    {
        try
        {
            return file.StartsWith(root, StringComparison.OrdinalIgnoreCase)
                ? file[root.Length..].TrimStart('\\')
                : file;
        }
        catch { return file; }
    }

    /// <summary>Экземпляр снимка = папка с меткой времени рядом с каталогом
    /// снимков: ...\archives\SNAPSHOT\2026_09_24_163501\... . Именно её
    /// оставляем или переносим целиком (R15).
    /// Раньше единицей считался каталог файла, а он всегда лежит внутри
    /// SNAPSHOT — из-за этого «2 последние копии» применялось к подпапкам
    /// внутри КАЖДОЙ копии, и локально оставалось около 90 копий вместо двух.</summary>
    private static readonly Regex SnapshotUnitRx = new(
        @"(?<root>\\[^\[\]""*?<>|]*(?:SNAPSHOT|snapshot))\\(?<copy>\d{4}_\d{2}_\d{2}_\d{6})(?=\\|$)",
        RegexOptions.IgnoreCase | RegexOptions.Compiled);

    /// <summary>Оставляем этот экземпляр снимка на месте? Локально остаются
    /// только <see cref="MoveConfig.SnapshotKeep"/> самых свежих копий.</summary>
    private bool KeepSnapshot(string file)
    {
        var m = SnapshotUnitRx.Match(file);
        if (!m.Success)
        {
            // Путь внутри снимка, но без распознанной метки копии: на всякий
            // случай оставляем — переносить не точно помеченное нельзя.
            return _rules.IsSnapshotPath(file);
        }

        var unit = m.Value;                       // ...\SNAPSHOT\2026_09_24_163501
        var parent = Path.GetDirectoryName(unit); // ...\SNAPSHOT
        if (parent == null) return false;
        if (_snapshotKeep.TryGetValue(parent, out var cachedKeep))
            return cachedKeep.Contains(unit);

        // Имена копий — метки времени, поэтому порядок по имени = порядок по дате
        var copies = new List<string>();
        try
        {
            foreach (var d in Directory.EnumerateDirectories(parent))
            {
                var probe = d.TrimEnd('\\') + "\\x";
                if (SnapshotUnitRx.IsMatch(probe)) copies.Add(d);
            }
        }
        catch { return true; }

        var keepSet = new HashSet<string>(
            copies.OrderByDescending(d => d, StringComparer.OrdinalIgnoreCase)
                  .Take(_cfg.SnapshotKeep),
            StringComparer.OrdinalIgnoreCase);
        _snapshotKeep[parent] = keepSet;
        return keepSet.Contains(unit);
    }

    private static IEnumerable<(string File, string Root)> EnumerateFiles(
        string root, string[] skip, Action<string>? progress)
    {
        var stack = new Stack<string>();
        stack.Push(root);
        var skipSet = new HashSet<string>(skip, StringComparer.OrdinalIgnoreCase);
        var lastReport = DateTime.MinValue;

        while (stack.Count > 0)
        {
            var dir = stack.Pop();
            string[] files;
            string[] subdirs;
            try
            {
                files = Directory.GetFiles(dir);
                subdirs = Directory.GetDirectories(dir);
            }
            catch { continue; }

            foreach (var f in files) yield return (f, root);
            foreach (var s in subdirs)
            {
                var name = Path.GetFileName(s);
                if (skipSet.Contains(name)) continue;
                if (name.Equals("AI_Archieve", StringComparison.OrdinalIgnoreCase)) continue;
                stack.Push(s);
            }

            if (progress != null && (DateTime.Now - lastReport).TotalSeconds > 2)
            {
                lastReport = DateTime.Now;
                progress($"обход: {dir}");
            }
        }
    }

    /// <summary>Подсказка из БД каталога: проект и сервис для файла —
    /// нужны описи (требование: проект, сервис).</summary>
    private static Dictionary<string, (string Project, string Service)> LoadCatalogIndex(string dbPath)
    {
        var map = new Dictionary<string, (string, string)>(StringComparer.OrdinalIgnoreCase);
        try
        {
            if (!File.Exists(dbPath)) return map;
            using var con = new Microsoft.Data.Sqlite.SqliteConnection(
                "Data Source=" + dbPath + ";Mode=ReadOnly");
            con.Open();
            using var cmd = con.CreateCommand();
            // Проект и сервис: проект — из сущности документа, сервис — из
            // таблицы артефактов (в doc колонка service пустая).
            cmd.CommandText = @"
SELECT d.full_path, coalesce(e.name,''), coalesce((
        SELECT a.name FROM artifact a WHERE a.full_path = d.full_path LIMIT 1),'')
FROM doc d LEFT JOIN entity e ON e.id = d.entity_id
UNION
SELECT a.full_path, coalesce(e2.name,''), a.name
FROM artifact a LEFT JOIN entity e2 ON e2.id = a.entity_id";
            using var r = cmd.ExecuteReader();
            while (r.Read())
            {
                var path = r.IsDBNull(0) ? "" : r.GetString(0);
                if (path.Length == 0) continue;
                map[path] = (r.GetString(1), r.GetString(2));
            }
        }
        catch
        {
            // Каталог может быть недоступен — работаем без подсказок.
        }
        return map;
    }
}
