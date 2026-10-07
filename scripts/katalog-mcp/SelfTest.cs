using System.Diagnostics;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;

namespace KatalogMcp;

/// <summary>Автономная самопроверка сервиса: прогоняет все инструменты по реальному
/// каталогу и пишет отчёт (используется блоками check в спеке openspec).</summary>
public static class SelfTest
{
    public static int Run()
    {
        var reportPath = @"C:\AIS\AI\Prod\temp\katalog-mcp-selftest.json";
        Directory.CreateDirectory(Path.GetDirectoryName(reportPath)!);

        var sw = Stopwatch.StartNew();
        using var catalog = new CatalogReader();
        var context = new ContextSearch();
        var result = new Dictionary<string, object?>
        {
            ["generated"] = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"),
            ["dbPath"] = catalog.DbPath,
            ["catalogAvailable"] = catalog.Available,
            ["unavailableReason"] = catalog.UnavailableReason,
            ["tools"] = new[]
            {
                "search_services", "get_service", "search_docs",
                "get_context", "project_overview", "new_service_guide"
            }
        };

        if (!catalog.Available)
        {
            // S9: деградация — каталог недоступен, но сервис не падает
            result["degraded"] = true;
            result["hint"] = "Запустите katalog update";
            Write(reportPath, result);
            Console.Error.WriteLine("[selftest] каталог недоступен: " + catalog.UnavailableReason);
            return 0;
        }

        var timings = new Dictionary<string, double>();
        var services = catalog.SearchServices("ais", 5);
        timings["search_services"] = sw.Elapsed.TotalMilliseconds; sw.Restart();
        result["search_services"] = services.Select(s => s["name"]).ToArray();
        result["search_services_count"] = services.Count;

        var first = services.FirstOrDefault();
        var svc = catalog.GetService("Katalog")
                  ?? (first != null ? catalog.GetService((string)(first["name"] ?? "")) : null);
        timings["get_service"] = sw.Elapsed.TotalMilliseconds; sw.Restart();
        result["get_service"] = svc != null
            ? new Dictionary<string, object?>
            {
                ["found"] = true,
                ["name"] = svc["name"],
                ["rootPath"] = svc["rootPath"],
                ["matchedArtifact"] = svc["matchedArtifact"],
                ["docs"] = (svc["docs"] as List<Dictionary<string, object?>>)?.Count ?? 0
            }
            : new Dictionary<string, object?> { ["found"] = false };

        var docs = catalog.SearchDocs("TaskPlan", null, null, 5);
        timings["search_docs"] = sw.Elapsed.TotalMilliseconds; sw.Restart();
        result["search_docs"] = docs.Select(d => d["title"]).ToArray();
        result["search_docs_count"] = docs.Count;

        var contextStarted = Stopwatch.StartNew();
        var specs = context.SearchSpecs("service", 5);
        var rules = context.SearchRules("gui", 5);
        contextStarted.Stop();
        timings["get_context"] = contextStarted.Elapsed.TotalMilliseconds;
        result["get_context"] = new Dictionary<string, object?>
        {
            ["specs"] = specs.Count,
            ["rules"] = rules.Count,
            ["specPaths"] = specs.Select(s => s["path"]).ToArray()
        };
        sw.Restart();

        var overview = catalog.Overview();
        result["project_overview"] = overview;
        timings["project_overview"] = sw.Elapsed.TotalMilliseconds; sw.Restart();

        var guideStarted = Stopwatch.StartNew();
        var analogues = context.Analogues("mcp", 3);
        var template = context.ServiceTemplate("MCP-сервис");
        guideStarted.Stop();
        timings["new_service_guide"] = guideStarted.Elapsed.TotalMilliseconds;
        result["new_service_guide"] = new Dictionary<string, object?>
        {
            ["analogues"] = analogues.Select(a => a["name"]).ToArray(),
            ["template"] = template
        };

        result["timingsMs"] = timings;
        result["slowestToolMs"] = timings.Count > 0 ? timings.Values.Max() : 0d;
        result["withinR11_2s"] = result["slowestToolMs"] is double ms && ms < 2000;
        result["lastScan"] = catalog.LastScan();

        Write(reportPath, result);
        sw.Stop();
        Console.Error.WriteLine($"[selftest] OK, отчёт: {reportPath}, худший инструмент: {result["slowestToolMs"]} мс");
        return 0;
    }

    private static void Write(string path, Dictionary<string, object?> data)
        => File.WriteAllText(path,
            JsonSerializer.Serialize(data, new JsonSerializerOptions { WriteIndented = true }),
            new UTF8Encoding(false));
}
