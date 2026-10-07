# katalog-mcp — проектный контекст Katalog для LLM (только чтение)

MCP-сервер (stdio, JSON-RPC 2.0) на C# / .NET 6. Даёт агенту единую точку поиска по
проекту Katalog: сервисы, документы, проекты, MCP-интеграции, связки со спеками
OpenSpec и правилами — и подсказку для создания нового сервиса.

## Назначение и границы

- **Только чтение (read-only).** Сервис открывает `catalog.db` в режиме
  `Mode=ReadOnly` и не имеет инструментов записи. Он **не изменяет** каталог,
  спеки, правила и любые файлы проекта.
- **Не дублирует хранилище знаний.** Используются уже существующие данные:
  - `C:\AIS\AI\Prod\services\Katalog\data\catalog.db` — каталог (услуги, документы, проекты, MCP);
  - `C:\AIS\AI\Prod\openspec\` — спеки;
  - `C:\AIS\AI\Prod\.opencode\`, `C:\AIS\AI\Prod\rules\` — правила проекта.
- Знания пишутся по-прежнему в `ais-catalog`, спеки — в OpenSpec, правки описаний —
  в GUI Katalog. Этот сервис только читает.
- Режим `--selftest` — отдельная проверка приёмки: он создаёт только отчёт
  `C:\AIS\AI\Prod\temp\katalog-mcp-selftest.json` и не изменяет каталог, спеки или правила.

## Инструменты

| Инструмент | Назначение | Пример вызова |
|---|---|---|
| `search_services` | Поиск сервисов по имени, описанию, параметрам запуска | `{"query":"katalog","limit":10}` |
| `get_service` | Карточка сервиса: путь, цель, описание, точки входа, документы | `{"key":"Katalog"}` |
| `search_docs` | Поиск документов; заголовок берётся из самого документа | `{"query":"TaskPlan","fmt":"md"}` |
| `get_context` | Связка «объект → документы → спеки OpenSpec → правила» | `{"key":"Katalog"}` |
| `project_overview` | Сводка: сущности, документы, сервисы, MCP-серверы, состояния | `{}` |
| `new_service_guide` | Данные для нового сервиса: аналоги, спеки, правила, шаблон файлов | `{"kind":"MCP-сервис"}` |

Фильтр «без архивов и логов» (`archives`, `archive`, `snapshot`, `temp`, `log`,
`logs`, `old`, `delete`, `bad`, а также сущности типов `Archive`/`Temp`) применяется
по умолчанию и наследует настройку Katalog
(`%LOCALAPPDATA%\Katalog\settings.json`, ключ `skipArchiveLogs`).

## Сборка и запуск

```powershell
dotnet build C:\AIS\AI\Prod\scripts\katalog-mcp\KatalogMcp.csproj -c Release
```

Обычный запуск — работа в режиме MCP-сервера по stdio (для MCP-клиента):

```powershell
C:\AIS\AI\Prod\scripts\katalog-mcp\bin\Release\net6.0\KatalogMcp.exe
```

Самопроверка (прогон всех инструментов по реальному каталогу, отчёт для приёмки по
спеке `openspec\changes\katalog-mcp\spec.md`):

```powershell
C:\AIS\AI\Prod\scripts\katalog-mcp\bin\Release\net6.0\KatalogMcp.exe --selftest
# отчёт: C:\AIS\AI\Prod\temp\katalog-mcp-selftest.json
```

## Регистрация в OpenCode

Регистрация выполняется в проектной конфигурации `C:\AIS\AI\Prod\opencode.jsonc` по команде
«СОХР» (правило проекта). Для OpenCode V2 используется секция `mcp.servers`; фактическая
регистрация уже выполнена CLI-командой:

```powershell
C:\Users\vchaga\AppData\Local\Programs\@opencode-aidesktop\resources\opencode-cli.exe mcp add katalog-mcp -- C:\AIS\AI\Prod\scripts\katalog-mcp\bin\Release\net6.0\KatalogMcp.exe
```

В конфигурации появляется блок:

```jsonc
"mcp": {
  "servers": {
    "katalog-mcp": {
      "type": "local",
      "command": ["C:\\AIS\\AI\\Prod\\scripts\\katalog-mcp\\bin\\Release\\net6.0\\KatalogMcp.exe"]
    }
  }
}
```

Проверка подключения:

```powershell
C:\Users\vchaga\AppData\Local\Programs\@opencode-aidesktop\resources\opencode-cli.exe mcp list
```

Ожидаемая строка: `✓ katalog-mcp connected`.

## Деградация

Если `catalog.db` отсутствует или недоступен, инструменты возвращают пустой результат
с пояснением и подсказкой `katalog update`, а не завершаются с ошибкой (сценарий S9 спеки).

## Спецификация

Требования и сценарии приёмки — `C:\AIS\AI\Prod\openspec\changes\katalog-mcp\spec.md`.
Проверка: `C:\AIS\AI\Prod\scripts\spec_check.bat C:\AIS\AI\Prod\openspec\changes\katalog-mcp\spec.md`.
