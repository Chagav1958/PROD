using System.Text;
using Katalog.Core;

namespace MoveArch;

/// <summary>MOVE_ARCH — перенос старых данных из C:\AIS\AI в C:\AIS\AI_Archieve
/// с описью, журналом и возможностью восстановления.
///
/// Режимы:
///   MoveArch                 (то же, что --plan) — только расчёт и опись, НИЧЕГО не переносит
///   MoveArch --plan          расчёт по корзинам: --bucket Delete,SNAPSHOT,Шум,Work
///   MoveArch --apply         перенос; без --yes спрашивает подтверждение (R25)
///   MoveArch --restore &lt;журнал&gt;   возврат перенесённых файлов (R22)
///
/// Сервис НИЧЕГО не удаляет: только перемещение с сохранением содержимого.
/// Защиты (стоп-лист расширений, защищённые корни, возраст, свежесть) —
/// см. Katalog.Core\CatalogRules и config\katalog.rules.json.
/// </summary>
internal static class Program
{
    private static int Main(string[] args)
    {
        Console.OutputEncoding = Encoding.UTF8;
        try
        {
            if (args.Length == 0) { Usage(); return Plan(Array.Empty<string>()); }
            var cmd = args[0].ToLowerInvariant();
            switch (cmd)
            {
                case "--plan":
                case "plan":
                    return Plan(args);
                case "--apply":
                case "apply":
                    return Apply(args);
                case "--restore":
                case "restore":
                    return Restore(args);
                case "--help":
                case "-h":
                case "/?":
                    Usage();
                    return 0;
                default:
                    return Plan(args);
            }
        }
        catch (Exception ex)
        {
            Console.Error.WriteLine("[ошибка] " + ex.Message);
            return 2;
        }
    }

    private static void Usage()
    {
        Console.WriteLine("MOVE_ARCH — перенос старых данных в C:\\AIS\\AI_Archieve");
        Console.WriteLine();
        Console.WriteLine("  MoveArch                       расчёт и опись, ничего не переносит");
        Console.WriteLine("  MoveArch --plan                то же + ключи выбора");
        Console.WriteLine("      --bucket A,B              только указанные корзины (Delete,SNAPSHOT,Шум,Work)");
        Console.WriteLine("      --root <путь>             ограничить обход одной папкой");
        Console.WriteLine("      --limit N                 перенести не больше N файлов (проверка на выборке)");
        Console.WriteLine("  MoveArch --apply               перенос (с журналом и описью)");
        Console.WriteLine("      --yes                     без вопроса «продолжить?»");
        Console.WriteLine("      --no-empty-dirs           не удалять опустевшие папки");
        Console.WriteLine("  MoveArch --restore <журнал>    вернуть перенесённые файлы на места");
        Console.WriteLine();
        Console.WriteLine("Корзины: Delete (мусор), SNAPSHOT (снимки), Шум (сомнительные), Work (устаревшее)");
        Console.WriteLine("Журнал : C:\\AIS\\AI\\Prod\\logs\\move-arch_<дата>.jsonl");
        Console.WriteLine("Опись  : C:\\AIS\\AI\\Prod\\reports\\move-archive_<дата>.md/.csv/.json");
    }

    // ---------------------------------------------------------------- расчёт
    private static int Plan(string[] args)
    {
        var cfg = Config(args);
        var rules = CatalogRules.Load(cfg.RulesPath);
        var buckets = Buckets(args);
        var scope = Roots(args, cfg);
        if (scope.Count == 0) scope = cfg.ScanRoots.ToList();

        Console.WriteLine("MOVE_ARCH — расчёт (режим --plan, файлы НЕ переносятся)");
        Console.WriteLine("Корень обхода : " + string.Join(", ", scope));
        Console.WriteLine("Корзины       : " + string.Join(", ", buckets));
        Console.WriteLine("Защита        : корни=" + rules.ProtectedRoots.Count
            + ", свежесть=" + rules.RecentProtectDays + " дн., стоп-лист=" + rules.StopList.Count);
        Console.WriteLine();

        var planner = new MovePlanner(cfg, rules);
        var sw = System.Diagnostics.Stopwatch.StartNew();
        planner.Scan();
        sw.Stop();

        var decisions = planner.Decisions;
        if (buckets.Count > 0)
            decisions = decisions.Where(d => !d.Movable || buckets.Contains(d.Bucket)).ToList();

        PrintSummary(decisions);
        Console.WriteLine();
        Console.WriteLine("Время расчёта: " + sw.Elapsed.TotalSeconds.ToString("0") + " сек");

        var runId = "plan-" + DateTime.Now.ToString("yyyyMMdd_HHmmss");
        var outDir = Path.Combine(cfg.ManifestDir, runId);
        Manifest.Write(outDir, runId, "plan", decisions, new List<MoveLog.Entry>(), string.Empty);
        Console.WriteLine("Опись         : " + outDir);
        Console.WriteLine();
        Console.WriteLine("Это только расчёт. Для переноса: MoveArch --apply" + (buckets.Count > 0
            ? " --bucket " + string.Join(",", buckets) : ""));
        return 0;
    }

    private static void PrintSummary(List<MoveDecision> decisions)
    {
        var movable = decisions.Where(d => d.Movable).ToList();
        Console.WriteLine("ПЕРЕНОСИМОЕ:");
        foreach (var g in movable.GroupBy(d => d.Bucket).OrderBy(g => g.Key))
            Console.WriteLine($"  {g.Key,-9} {g.Count(),7} файлов  {Size(g.Sum(x => x.SizeBytes)),10}");

        var totalN = movable.Count;
        var totalB = movable.Sum(x => x.SizeBytes);
        Console.WriteLine($"  {"ИТОГО",-9} {totalN,7} файлов  {Size(totalB),10}");
        Console.WriteLine();
        Console.WriteLine("ЗАЩИЩЕНО (не переносим):");
        foreach (var g in decisions.Where(d => !d.Movable)
                     .GroupBy(d => d.ProtectedReason)
                     .OrderByDescending(g => g.Count()))
            Console.WriteLine($"  {g.Count(),7} файлов  {g.Key}");

        var perProject = movable.GroupBy(d => d.Project)
            .OrderByDescending(g => g.Sum(x => x.SizeBytes)).Take(8);
        Console.WriteLine();
        Console.WriteLine("КУДА ИМЕННО (топ по проектам):");
        foreach (var g in perProject)
            Console.WriteLine($"  {g.Key,-22} {g.Count(),6} файлов  {Size(g.Sum(x => x.SizeBytes)),10}");
    }

    // ---------------------------------------------------------------- перенос
    private static int Apply(string[] args)
    {
        var cfg = Config(args);
        var rules = CatalogRules.Load(cfg.RulesPath);
        var buckets = Buckets(args);
        var limit = IntArg(args, "--limit", 0);
        var yes = Has(args, "--yes");
        var removeEmpty = !Has(args, "--no-empty-dirs");

        Console.WriteLine("MOVE_ARCH — ПЕРЕНОС");
        Console.WriteLine("Корень архива : " + cfg.ArchiveRoot);
        Console.WriteLine("Корзины       : " + (buckets.Count > 0
            ? string.Join(", ", buckets) : "все"));
        if (limit > 0) Console.WriteLine("Ограничение   : не больше " + limit + " файлов");
        Console.WriteLine();

        if (!yes)
        {
            Console.Write("Перенос НАЧНЁТСЯ. Продолжить? (Y/N): ");
            var answer = Console.ReadLine();
            if (!string.Equals(answer?.Trim(), "Y", StringComparison.OrdinalIgnoreCase))
            {
                Console.WriteLine("Отменено пользователем.");
                return 0;
            }
        }

        var planner = new MovePlanner(cfg, rules);
        planner.Scan();
        var toMove = planner.Decisions.Where(d => d.Movable).ToList();
        if (buckets.Count > 0) toMove = toMove.Where(d => buckets.Contains(d.Bucket)).ToList();
        if (limit > 0) toMove = toMove.Take(limit).ToList();

        PrintSummary(planner.Decisions);
        Console.WriteLine();
        Console.WriteLine("К переносу: " + toMove.Count + " файлов, " + Size(toMove.Sum(x => x.SizeBytes)));
        if (toMove.Count == 0)
        {
            Console.WriteLine("Переносить нечего.");
            return 0;
        }
        Console.WriteLine();

        var runId = "run-" + DateTime.Now.ToString("yyyyMMdd_HHmmss");
        var logPath = Path.Combine(cfg.LogDir, $"move-arch_{runId}.jsonl");
        var log = new MoveLog(logPath, runId);

        int moved = 0, skipped = 0, errors = 0;
        long movedBytes = 0;
        var touchedDirs = new HashSet<string>(StringComparer.OrdinalIgnoreCase);

        foreach (var d in toMove)
        {
            var entry = new MoveLog.Entry
            {
                ts = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"),
                run_id = runId,
                bucket = d.Bucket,
                project = d.Project,
                service = d.Service,
                source = d.Source,
                dest = d.Destination,
                size = d.SizeBytes,
                created = d.Created.ToString("dd.MM.yyyy"),
                reason = d.Reason,
                result = "moved"
            };

            try
            {
                if (!File.Exists(d.Source))
                {
                    entry.result = "skipped";
                    entry.note = "файла нет на диске";
                    skipped++;
                    log.Add(entry);
                    continue;
                }

                // Не перезаписываем: если в цели уже есть файл — пропускаем (R15)
                if (File.Exists(d.Destination))
                {
                    entry.result = "skipped";
                    entry.note = "по адресу уже есть файл — не перезаписан";
                    skipped++;
                    log.Add(entry);
                    continue;
                }

                Directory.CreateDirectory(Path.GetDirectoryName(d.Destination)!);
                File.Move(d.Source, d.Destination);
                movedBytes += d.SizeBytes;
                moved++;
                var dir = Path.GetDirectoryName(d.Source);
                if (dir != null) touchedDirs.Add(dir);
            }
            catch (Exception ex)
            {
                entry.result = "error";
                entry.note = ex.Message;
                errors++;
            }
            log.Add(entry);
        }

        if (removeEmpty) RemoveEmptyDirs(touchedDirs);

        log.Flush();
        Console.WriteLine("ПЕРЕНЕСЕНО : " + moved + " файлов, " + Size(movedBytes));
        Console.WriteLine("ПРОПУЩЕНО  : " + skipped);
        Console.WriteLine("ОШИБОК     : " + errors);
        Console.WriteLine("Журнал     : " + logPath);
        Console.WriteLine("Восстановление: MoveArch --restore \"" + logPath + "\"");

        var outDir = Path.Combine(cfg.ManifestDir, runId);
        Manifest.Write(outDir, runId, "apply", planner.Decisions, log.Entries,
            $"Перенесено {moved} файлов ({Size(movedBytes)}), пропущено {skipped}, ошибок {errors}.");
        Console.WriteLine("Опись      : " + outDir);
        return errors > 0 ? 1 : 0;
    }

    // ---------------------------------------------------------------- откат
    private static int Restore(string[] args)
    {
        var cfg = Config(args);
        var yes = Has(args, "--yes");
        var logPath = args.SkipWhile(a => !string.Equals(a, "--restore",
            StringComparison.OrdinalIgnoreCase)).Skip(1).FirstOrDefault()
            ?? args.FirstOrDefault(a => a.EndsWith(".jsonl", StringComparison.OrdinalIgnoreCase));

        if (string.IsNullOrWhiteSpace(logPath) || !File.Exists(logPath))
        {
            Console.Error.WriteLine("Не найден журнал переноса. Укажите путь: MoveArch --restore <журнал.jsonl>");
            return 1;
        }

        var entries = MoveLog.Read(logPath)
            .Where(e => e.result == "moved")
            .ToList();
        Console.WriteLine("MOVE_ARCH — восстановление");
        Console.WriteLine("Журнал  : " + logPath);
        Console.WriteLine("Записей : " + entries.Count
            + " (" + Size(entries.Sum(e => e.size)) + ")");
        Console.WriteLine();

        if (!yes)
        {
            Console.Write("Вернуть эти файлы на прежние места? (Y/N): ");
            var answer = Console.ReadLine();
            if (!string.Equals(answer?.Trim(), "Y", StringComparison.OrdinalIgnoreCase))
            {
                Console.WriteLine("Отменено пользователем.");
                return 0;
            }
        }

        int restored = 0, conflicts = 0, errors = 0;
        foreach (var e in entries)
        {
            try
            {
                if (!File.Exists(e.dest)) { errors++; continue; }
                if (File.Exists(e.source))
                {
                    // На прежнем месте уже есть файл — не перезаписываем
                    conflicts++;
                    continue;
                }
                Directory.CreateDirectory(Path.GetDirectoryName(e.source)!);
                File.Move(e.dest, e.source);
                restored++;
            }
            catch { errors++; }
        }

        var restoreLog = new MoveLog(
            Path.Combine(cfg.LogDir, $"move-arch-restore_{DateTime.Now:yyyyMMdd_HHmmss}.jsonl"),
            "restore-" + DateTime.Now.ToString("yyyyMMdd_HHmmss"));
        foreach (var e in entries)
            restoreLog.Add(new MoveLog.Entry
            {
                ts = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"),
                run_id = restoreLog.RunId,
                bucket = e.bucket,
                project = e.project,
                service = e.service,
                source = e.dest,
                dest = e.source,
                size = e.size,
                created = e.created,
                reason = e.reason,
                result = "restored"
            });
        restoreLog.Flush();

        Console.WriteLine("ВОЗВРАЩЕНО : " + restored);
        Console.WriteLine("КОНФЛИКТЫ  : " + conflicts + " (на прежнем месте уже есть файл — не тронут)");
        Console.WriteLine("ОШИБКИ     : " + errors);
        Console.WriteLine("Журнал     : " + restoreLog.Path);
        return 0;
    }

    // ---------------------------------------------------------------- помощники
    private static MoveConfig Config(string[] args)
    {
        var cfg = MoveConfig.Load();
        var root = StrArg(args, "--config");
        if (root != null) cfg = MoveConfig.Load(root);
        var roots = Roots(args, null);
        if (roots.Count > 0) cfg.ScanRoots = roots.ToArray();
        return cfg;
    }

    private static List<string> Roots(string[] args, MoveConfig? cfg)
    {
        var list = new List<string>();
        for (var i = 0; i < args.Length - 1; i++)
            if (string.Equals(args[i], "--root", StringComparison.OrdinalIgnoreCase))
                list.Add(args[i + 1]);
        return list;
    }

    private static List<string> Buckets(string[] args)
    {
        var raw = StrArg(args, "--bucket");
        if (string.IsNullOrWhiteSpace(raw)) return new List<string>();
        return raw.Split(',', StringSplitOptions.RemoveEmptyEntries)
            .Select(s => s.Trim())
            .Where(s => s.Length > 0)
            .ToList();
    }

    private static string? StrArg(string[] args, string name)
    {
        for (var i = 0; i < args.Length - 1; i++)
            if (string.Equals(args[i], name, StringComparison.OrdinalIgnoreCase))
                return args[i + 1];
        return null;
    }

    private static int IntArg(string[] args, string name, int fallback)
        => int.TryParse(StrArg(args, name), out var v) ? v : fallback;

    private static bool Has(string[] args, string name)
        => args.Any(a => string.Equals(a, name, StringComparison.OrdinalIgnoreCase));

    private static void RemoveEmptyDirs(HashSet<string> dirs)
    {
        // Проходим снизу вверх несколько раз: за один проход родительская
        // папка может опустеть уже после того, как её проверили (её
        // подпапки удаляются позже). Повторяем, пока есть что удалять.
        var pending = dirs.ToList();
        for (var pass = 0; pass < 12 && pending.Count > 0; pass++)
        {
            var touched = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            foreach (var dir in pending.OrderByDescending(d => d.Length))
            {
                try
                {
                    if (!Directory.Exists(dir)) continue;
                    if (Directory.EnumerateFileSystemEntries(dir).Any()) continue;
                    var parent = Path.GetDirectoryName(dir);
                    Directory.Delete(dir);
                    if (parent != null) touched.Add(parent);
                }
                catch { /* папка занята или уже удалена — оставляем */ }
            }
            pending = touched.ToList();
        }
    }

    private static string Size(long b) =>
        b >= 1024L * 1024 * 1024 ? $"{(double)b / 1073741824:0.0} ГБ"
        : b >= 1024L * 1024 ? $"{(double)b / 1048576:0.0} МБ"
        : b >= 1024L ? $"{(double)b / 1024:0.0} КБ" : $"{b} Б";
}
