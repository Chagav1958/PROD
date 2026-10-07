using System.Text;
using System.Text.RegularExpressions;

namespace KatalogMcp;

/// <summary>Поиск по спекам OpenSpec и файлам правил проекта.
/// Только чтение: файлы открываются на чтение, ничего не изменяется.</summary>
public sealed class ContextSearch
{
    private readonly string _prodRoot;

    public ContextSearch(string prodRoot = @"C:\AIS\AI\Prod")
    {
        _prodRoot = prodRoot;
    }

    public List<Dictionary<string, object?>> SearchSpecs(string query, int limit = 8)
    {
        var res = new List<Dictionary<string, object?>>();
        var dir = Path.Combine(_prodRoot, "openspec");
        if (!Directory.Exists(dir)) return res;
        var words = Tokens(query);

        foreach (var file in SafeFiles(dir, "*.md", 400))
        {
            string text;
            try { text = File.ReadAllText(file); } catch { continue; }
            if (!Matches(text, words)) continue;

            res.Add(new Dictionary<string, object?>
            {
                ["kind"] = "spec",
                ["title"] = Heading(text) ?? Path.GetFileName(file),
                ["path"] = file,
                ["score"] = Score(text, words)
            });
            if (res.Count >= limit) break;
        }
        res.Sort((a, b) => Convert.ToInt32(b["score"]).CompareTo(Convert.ToInt32(a["score"])));
        return res;
    }

    public List<Dictionary<string, object?>> SearchRules(string query, int limit = 8)
    {
        var res = new List<Dictionary<string, object?>>();
        var words = Tokens(query);

        foreach (var dir in new[] { Path.Combine(_prodRoot, ".opencode"), Path.Combine(_prodRoot, "rules") })
        {
            if (!Directory.Exists(dir)) continue;
            foreach (var file in SafeFiles(dir, "*.md*", 200))
            {
                string text;
                try { text = File.ReadAllText(file); } catch { continue; }
                var name = Path.GetFileNameWithoutExtension(file);
                var hit = words.Any(w => name.Contains(w, StringComparison.OrdinalIgnoreCase))
                          || words.Count > 0 && Matches(text, words);
                if (!hit) continue;
                res.Add(new Dictionary<string, object?>
                {
                    ["kind"] = "rule",
                    ["title"] = Heading(text) ?? name,
                    ["path"] = file,
                    ["score"] = Score(text, words)
                });
                if (res.Count >= limit) break;
            }
        }
        res.Sort((a, b) => Convert.ToInt32(b["score"]).CompareTo(Convert.ToInt32(a["score"])));
        return res;
    }

    /// <summary>Подбор аналогов: сервисы/MCP того же вида, что и запрашиваемый.</summary>
    public List<Dictionary<string, object?>> Analogues(string kind, int limit = 8)
    {
        var res = new List<Dictionary<string, object?>>();
        var words = Tokens(kind);
        if (words.Count == 0) return res;

        var dirs = new[] { Path.Combine(_prodRoot, "scripts"), Path.Combine(_prodRoot, "services") };
        foreach (var dir in dirs)
        {
            if (!Directory.Exists(dir)) continue;
            foreach (var d in SafeDirs(dir, 2))
            {
                var name = Path.GetFileName(d);
                if (!words.Any(w => name.Contains(w, StringComparison.OrdinalIgnoreCase))) continue;
                var files = SafeFiles(d, "*", 100)
                    .Select(Path.GetFileName)
                    .Where(n => n != null)
                    .Take(8)
                    .ToList();
                res.Add(new Dictionary<string, object?>
                {
                    ["name"] = name,
                    ["path"] = d,
                    ["files"] = files
                });
                if (res.Count >= limit) return res;
            }
        }
        return res;
    }

    /// <summary>Шаблон состава файлов сервиса по конвенциям проекта.</summary>
    public Dictionary<string, object?> ServiceTemplate(string kind)
    {
        var isMcp = kind.Contains("mcp", StringComparison.OrdinalIgnoreCase);
        return new Dictionary<string, object?>
        {
            ["language"] = "C# / .NET 6 (предпочтительно) или Python",
            ["forbidden"] = new[] { "*.ps1 (запрещено правилами проекта)" },
            ["files"] = isMcp
                ? new[]
                {
                    $"{kind}.csproj", "Program.cs", "Server.cs",
                    "README.md", "README.html", "README.pdf"
                }
                : new[]
                {
                    $"{kind}.csproj", "MainWindow.xaml", "MainWindow.xaml.cs",
                    "README.md", "README.html", "README.pdf"
                },
            ["conventions"] = new[]
            {
                "Изменения только внутри C:\\AIS\\AI\\Prod\\",
                "Документация .md одновременно .html и .pdf",
                "Секреты — вне git (config\\.local_secrets.json)",
                "Спека до кода: openspec\\changes\\<ключ>\\spec.md"
            }
        };
    }

    // ---------------- вспомогательное ----------------

    private static List<string> Tokens(string q)
        => (q ?? "").Split(new[] { ' ', ',', ';', '\t', '\n' }, StringSplitOptions.RemoveEmptyEntries)
            .Where(t => t.Length >= 3)
            .Distinct(StringComparer.OrdinalIgnoreCase)
            .Take(6)
            .ToList();

    private static bool Matches(string text, List<string> words)
    {
        if (words.Count == 0) return false;
        return words.Count(w => text.Contains(w, StringComparison.OrdinalIgnoreCase)) >= 1;
    }

    private static int Score(string text, List<string> words)
    {
        var s = 0;
        foreach (var w in words)
        {
            s += Regex.Matches(text, Regex.Escape(w), RegexOptions.IgnoreCase).Count;
            s += Regex.IsMatch(text, @"^#\s+.*" + Regex.Escape(w),
                RegexOptions.IgnoreCase | RegexOptions.Multiline) ? 5 : 0;
        }
        return s;
    }

    private static string? Heading(string text)
    {
        using var sr = new StringReader(text);
        string? line;
        while ((line = sr.ReadLine()) != null)
        {
            var t = line.Trim();
            if (t.StartsWith("# ")) return t.Substring(2).Trim();
            if (t.Length > 0) break;
        }
        return null;
    }

    private static IEnumerable<string> SafeFiles(string root, string pattern, int max)
    {
        try { return Directory.EnumerateFiles(root, pattern, SearchOption.AllDirectories).Take(max); }
        catch { return Array.Empty<string>(); }
    }

    private static IEnumerable<string> SafeDirs(string root, int maxDepth)
    {
        var res = new List<string>();
        try
        {
            foreach (var d in Directory.EnumerateDirectories(root))
            {
                res.Add(d);
                if (res.Count >= 60) break;
            }
        }
        catch { }
        return res;
    }
}
