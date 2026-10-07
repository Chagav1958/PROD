using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;

namespace KatalogMcp;

/// <summary>MCP-сервер проектного контекста Katalog — ТОЛЬКО ЧТЕНИЕ.
/// Транспорт: stdio, протокол JSON-RPC 2.0 (MCP). Инструментов записи нет.</summary>
public sealed class McpServer
{
    private const string ProtocolVersion = "2024-11-05";

    private readonly CatalogReader _catalog;
    private readonly ContextSearch _context;
    private readonly TextWriter _out;

    public McpServer(CatalogReader catalog, ContextSearch context, TextWriter output)
    {
        _catalog = catalog;
        _context = context;
        _out = output;
    }

    public IReadOnlyList<string> ToolNames { get; } = new[]
    {
        "search_services", "get_service", "search_docs",
        "get_context", "project_overview", "new_service_guide"
    };

    public void Run()
    {
        var input = Console.In;
        string? line;
        while ((line = input.ReadLine()) != null)
        {
            if (line.Length == 0) continue;
            try
            {
                var response = Handle(line);
                if (response != null) Write(response);
            }
            catch (Exception ex)
            {
                Write(Error(null, -32603, "Внутренняя ошибка: " + ex.Message));
            }
        }
    }

    private JsonObject? Handle(string requestLine)
    {
        JsonObject? req;
        try { req = JsonNode.Parse(requestLine) as JsonObject; }
        catch { return Error(null, -32700, "Некорректный JSON"); }
        if (req == null) return Error(null, -32700, "Некорректный JSON");

        // id переиспользовать нельзя (JsonNode уже привязан к родителю) — копируем
        var id = req["id"] != null ? JsonNode.Parse(req["id"]!.ToJsonString()) : null;
        var method = req["method"]?.GetValue<string>() ?? "";
        var prm = req["params"] as JsonObject ?? new JsonObject();

        switch (method)
        {
            case "initialize":
                return Result(id, new JsonObject
                {
                    ["protocolVersion"] = ProtocolVersion,
                    ["capabilities"] = new JsonObject { ["tools"] = new JsonObject() },
                    ["serverInfo"] = new JsonObject
                    {
                        ["name"] = "katalog-mcp",
                        ["version"] = "1.0.0",
                        ["description"] = "Проектный контекст Katalog (только чтение)"
                    }
                });

            case "notifications/initialized":
            case "notifications/cancelled":
                return null;                       // уведомления — без ответа

            case "tools/list":
                return Result(id, new JsonObject { ["tools"] = ToolList() });

            case "tools/call":
                return Result(id, CallTool(prm));

            case "ping":
                return Result(id, new JsonObject());

            default:
                return id == null ? null : Error(id, -32601, "Метод не поддерживается: " + method);
        }
    }

    private JsonArray ToolList()
    {
        JsonObject T(string name, string desc, JsonObject schema) => new()
        {
            ["name"] = name,
            ["description"] = desc,
            ["inputSchema"] = schema
        };
        return new JsonArray
        {
            T("search_services",
              "Поиск сервисов по имени, описанию или параметрам запуска (только чтение).",
              new JsonObject
              {
                  ["type"] = "object",
                  ["properties"] = new JsonObject
                  {
                      ["query"] = new JsonObject { ["type"] = "string", ["description"] = "Подстрока для поиска" },
                      ["limit"] = new JsonObject { ["type"] = "integer", ["description"] = "Максимум результатов (по умолчанию 20)" },
                       ["archive"] = new JsonObject { ["type"] = "boolean", ["description"] = "Показать архивные объекты" },
                       ["references"] = new JsonObject { ["type"] = "boolean", ["description"] = "Искать только во внешних справочниках" }
                  },
                  ["required"] = new JsonArray("query")
              }),
            T("get_service",
              "Карточка сервиса: путь, цель, описание, артефакты и документы.",
              new JsonObject
              {
                  ["type"] = "object",
                  ["properties"] = new JsonObject
                  {
                      ["key"] = new JsonObject { ["type"] = "string", ["description"] = "Имя или путь сервиса" }
                  },
                  ["required"] = new JsonArray("key")
              }),
            T("search_docs",
              "Поиск документов по тексту; заголовок берётся из самого документа.",
              new JsonObject
              {
                  ["type"] = "object",
                  ["properties"] = new JsonObject
                  {
                      ["query"] = new JsonObject { ["type"] = "string", ["description"] = "Подстрока для поиска" },
                      ["fmt"] = new JsonObject { ["type"] = "string", ["description"] = "Фильтр типа: md, html, pdf, chm …" },
                      ["project"] = new JsonObject { ["type"] = "string", ["description"] = "Фильтр по имени проекта" },
                      ["limit"] = new JsonObject { ["type"] = "integer", ["description"] = "Максимум результатов (по умолчанию 20)" },
                       ["archive"] = new JsonObject { ["type"] = "boolean", ["description"] = "Показать архивные объекты" },
                       ["references"] = new JsonObject { ["type"] = "boolean", ["description"] = "Искать только во внешних справочниках" }
                  },
                  ["required"] = new JsonArray("query")
              }),
            T("get_context",
              "Связка по объекту: документы + спеки OpenSpec + правила проекта.",
              new JsonObject
              {
                  ["type"] = "object",
                  ["properties"] = new JsonObject
                  {
                      ["key"] = new JsonObject { ["type"] = "string", ["description"] = "Имя или путь объекта" }
                  },
                  ["required"] = new JsonArray("key")
              }),
            T("project_overview",
              "Сводка по проекту: сущности, документы, сервисы, MCP-интеграции, состояния.",
              new JsonObject { ["type"] = "object", ["properties"] = new JsonObject() }),
            T("new_service_guide",
              "Данные для создания нового сервиса: аналоги, спеки, правила, шаблон файлов.",
              new JsonObject
              {
                  ["type"] = "object",
                  ["properties"] = new JsonObject
                  {
                      ["kind"] = new JsonObject { ["type"] = "string", ["description"] = "Тип сервиса, например «MCP-сервис», «WPF-сервис»" }
                  },
                  ["required"] = new JsonArray("kind")
              })
        };
    }

    private JsonObject CallTool(JsonObject prm)
    {
        var name = prm["name"]?.GetValue<string>() ?? "";
        var args = prm["arguments"] as JsonObject ?? new JsonObject();
        string Arg(string k) => args[k]?.GetValue<string>() ?? "";
        int Lim(string k, int def)
        {
            if (args[k] is JsonNode n)
            {
                try { return n.GetValue<int>(); } catch { return def; }
            }
            return def;
        }
        bool Flag(string k)
        {
            if (args[k] is not JsonNode n) return false;
            try { return n.GetValue<bool>(); } catch { return false; }
        }

        object payload;
        try
        {
            switch (name)
            {
                case "search_services":
                {
                    var q = Arg("query");
                    payload = _catalog.Available
                        ? _catalog.SearchServices(q, Lim("limit", 20), Flag("archive"))
                        : Empty(_catalog.UnavailableReason);
                    break;
                }
                case "get_service":
                {
                    var svc = _catalog.GetService(Arg("key"), Flag("archive"));
                    payload = svc ?? (object)new Dictionary<string, object?>
                    {
                        ["found"] = false,
                        ["hint"] = _catalog.Available
                            ? "Сервис не найден в каталоге"
                            : _catalog.UnavailableReason
                    };
                    break;
                }
                case "search_docs":
                {
                    var fmt = args["fmt"] != null ? Arg("fmt") : null;
                    var proj = args["project"] != null ? Arg("project") : null;
                    payload = _catalog.Available
                        ? _catalog.SearchDocs(Arg("query"), fmt, proj, Lim("limit", 20), Flag("archive"), Flag("references"))
                        : Empty(_catalog.UnavailableReason);
                    break;
                }
                case "get_context":
                {
                    var key = Arg("key");
                    var svc = _catalog.GetService(key, Flag("archive"));
                    var docs = _catalog.Available ? _catalog.SearchDocs(key, null, null, 10, Flag("archive")) : new List<Dictionary<string, object?>>();
                    var specs = _context.SearchSpecs(key);
                    var rules = _context.SearchRules(key);
                    payload = new Dictionary<string, object?>
                    {
                        ["key"] = key,
                        ["service"] = svc,
                        ["docs"] = docs,
                        ["specs"] = specs,
                        ["rules"] = rules
                    };
                    break;
                }
                case "project_overview":
                    payload = _catalog.Available
                        ? _catalog.Overview()
                        : Empty(_catalog.UnavailableReason);
                    break;
                case "new_service_guide":
                {
                    var kind = Arg("kind");
                    payload = new Dictionary<string, object?>
                    {
                        ["kind"] = kind,
                        ["analogues"] = _context.Analogues(kind),
                        ["specs"] = _context.SearchSpecs(kind, 5),
                        ["rules"] = _context.SearchRules(kind, 5),
                        ["template"] = _context.ServiceTemplate(kind)
                    };
                    break;
                }
                default:
                    return new JsonObject
                    {
                        ["content"] = new JsonArray
                        {
                            new JsonObject { ["type"] = "text", ["text"] = "Неизвестный инструмент: " + name }
                        },
                        ["isError"] = true
                    };
            }
        }
        catch (Exception ex)
        {
            return new JsonObject
            {
                ["content"] = new JsonArray
                {
                    new JsonObject { ["type"] = "text", ["text"] = "Ошибка инструмента " + name + ": " + ex.Message }
                },
                ["isError"] = true
            };
        }

        var json = JsonSerializer.Serialize(payload, new JsonSerializerOptions { WriteIndented = true });
        return new JsonObject
        {
            ["content"] = new JsonArray
            {
                new JsonObject { ["type"] = "text", ["text"] = json }
            }
        };
    }

    private static Dictionary<string, object?> Empty(string? reason) => new()
    {
        ["items"] = Array.Empty<object>(),
        ["warning"] = reason ?? "Каталог недоступен",
        ["hint"] = "Запустите: katalog update (C:\\AIS\\AI\\Prod\\services\\Katalog\\Katalog.Cli\\bin\\Release\\net6.0\\katalog.exe update)"
    };

    private static JsonObject Result(JsonNode? id, JsonObject result)
    {
        var resp = new JsonObject { ["jsonrpc"] = "2.0", ["result"] = result };
        if (id != null) resp["id"] = id;
        return resp;
    }

    private static JsonObject Error(JsonNode? id, int code, string message)
    {
        var resp = new JsonObject
        {
            ["jsonrpc"] = "2.0",
            ["error"] = new JsonObject { ["code"] = code, ["message"] = message }
        };
        if (id != null) resp["id"] = id;
        return resp;
    }

    private void Write(JsonObject obj)
    {
        lock (_out)
        {
            _out.WriteLine(obj.ToJsonString());
            _out.Flush();
        }
    }
}
