using System.Diagnostics;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using KatalogMcp;

namespace KatalogMcp;

/// <summary>Точка входа katalog-mcp.
/// Обычный запуск — MCP-сервер по stdio.
/// Запуск с --selftest — автономная проверка всех инструментов (для приёмки по спеке).</summary>
public static class Program
{
    public static int Main(string[] args)
    {
        Console.OutputEncoding = Encoding.UTF8;

        if (args.Contains("--selftest"))
            return SelfTest.Run();

        if (args.Contains("--help") || args.Contains("-h"))
        {
            Console.Error.WriteLine("katalog-mcp — MCP-сервер проектного контекста Katalog (только чтение).");
            Console.Error.WriteLine("Запуск:      KatalogMcp.exe            (stdio, для MCP-клиента)");
            Console.Error.WriteLine("Самопроверка: KatalogMcp.exe --selftest");
            return 0;
        }

        using var catalog = new CatalogReader();
        var server = new McpServer(catalog, new ContextSearch(), Console.Out);
        server.Run();
        return 0;
    }
}
