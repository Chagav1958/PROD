# ais-links — MCP сервер связей объектов АИС

Источник связей: `C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db` (AS-1892 / NEXT4).

- **10 505 объектов** (7 877 SQL + 2 628 PB)
- **44 010 связей**, 16 типов

## 16 типов связей

`sql_used`, `sysdepends`, `pb_call`, `pb_inherit`, `sql_proc`, `pb_contains`,
`pb_dddw`, `dyn_sql`, `pb_create`, `pb_sql`, `sql_trigger_on`,
`sql_has_trigger`, `fk_ref`, `data_sql`, `pb_menu`, `sql_table_use`.

## Инструменты (tools)

| Tool | Что делает |
|------|------------|
| `find_links(object_name, direction, limit)` | Связи объекта (исходящие/входящие/оба), 16 типов |
| `get_object_info(object_name)` | Метаданные: kind/type/lib/db/описание/статус/proxy |
| `links_stats()` | Статистика: объекты и связи по типам |
| `search_objects(query, kind, limit)` | Поиск объектов по подстроке имени |
| `get_neighbors(object_name, depth, limit)` | BFS-соседи до заданной глубины |

## Запуск (Streamable HTTP)

```bat
C:\AIS\AI\Prod\scripts\ais_links_mcp\run_http.bat
```

Сервер слушает: **http://127.0.0.1:9000/mcp**

## Подключение клиентов

### OpenCode (все проекты)

Добавить в `opencode.jsonc` (глобальный `~/.config/opencode/opencode.jsonc` или проект):

```jsonc
{
  "mcp": {
    "ais-links": {
      "type": "http",
      "url": "http://127.0.0.1:9000/mcp"
    }
  }
}
```

### Cursor

`Settings → MCP → Add new MCP server`:

```json
{
  "mcpServers": {
    "ais-links": {
      "url": "http://127.0.0.1:9000/mcp"
    }
  }
}
```

или в `~/.cursor/mcp.json`.

### Claude (Desktop / Code)

`Claude → Settings → Developer → Edit Config → claude_desktop_config.json`:

```json
{
  "mcpServers": {
    "ais-links": {
      "url": "http://127.0.0.1:9000/mcp"
    }
  }
}
```

### ChatGPT (Desktop / Code)

ChatGPT → Settings → MCP → Add server → URL: `http://127.0.0.1:9000/mcp`.

## Автозапуск как служба Windows

Чтобы сервер работал всегда (как mcp-proxy), зарегистрировать через NSSM:

```bat
nssm install ais-links "C:\AIS\AI\atlassian-mcp\.venv\Scripts\python.exe" "C:\AIS\AI\Prod\scripts\ais_links_mcp\http_server.py"
nssm set ais-links AppDirectory "C:\AIS\AI\Prod\scripts\ais_links_mcp"
nssm start ais-links
```

## Проверка

```bash
curl -X POST http://127.0.0.1:9000/mcp \
  -H "Content-Type: application/json" \
  -H "Accept: application/json, text/event-stream" \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}'
```

Ожидаемый ответ: список из 5 инструментов.
