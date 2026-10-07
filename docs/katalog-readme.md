# KATALOG — единый каталог разработок C:\AIS\AI

Автоматический каталог всех проектов, документации и сервисов в `C:\AIS\AI` с оценкой состояния и рекомендациями по наведению порядка.

**Технология:** C# / .NET 6.0 (WPF). Спецификация: [`C:\AIS\AI\Prod\docs\services\katalog.md`](../katalog.md).

## Структура решения

```
C:\AIS\AI\Prod\services\Katalog\
├── Katalog.sln
├── Katalog.Core\       — библиотека (Scanner, Db, Assessor, Exporter, CatalogService)
├── Katalog.Cli\        — консольный CLI (katalog.exe)
└── Katalog.App\        — WPF-приложение (Katalog.exe)
```

## Сборка

```powershell
cd C:\AIS\AI\Prod\services\Katalog
dotnet build Katalog.sln -c Release
```

Артефакты:
- CLI: `Katalog.Cli\bin\Release\net6.0\katalog.exe`
- WPF: `Katalog.App\bin\Release\net6.0-windows\Katalog.exe`

## Хранилище

```
C:\AIS\AI\Prod\services\Katalog\data\
├── catalog.db          — SQLite (сущности, артефакты, документы, MCP, summary)
└── overrides.json      — ручные overrides (цели, описания, классификация)
```

Экспортируемые отчёты:
- HTML: `C:\AIS\AI\Prod\docs\katalog.html`
- JSON: `C:\AIS\AI\Prod\docs\katalog.json`
- MD:   `C:\AIS\AI\Prod\docs\services_catalog.md`

## Команды CLI

| Команда | Описание |
|---------|----------|
| `katalog update [--full]` | Пересканировать `C:\AIS\AI` (инкрементально; `--full` — очистить БД и пересканировать) |
| `katalog list [--kind <тип>]` | Список сущностей (типы: Project, Service, McpServer, Docs, Raw, Archive, Temp) |
| `katalog recommend` | Рекомендации по наведению порядка |
| `katalog export [--html\|--json\|--md]` | Экспорт каталога (по умолчанию — все три формата) |

### Переменные окружения

| Переменная | По умолчанию | Описание |
|------------|--------------|----------|
| `KATALOG_ROOT` | `C:\AIS\AI` | Сканируемая папка |
| `KATALOG_DATA` | `C:\AIS\AI\Prod\services\Katalog\data` | Папка БД и overrides |
| `KATALOG_OUTPUT` | `C:\AIS\AI\Prod\docs` | Папка экспорта |

## WPF-приложение

Запуск: `Katalog.exe`. Вкладки:

1. **Проекты** — проекты и сервисы (наименование, тип, состояние, рекомендация, цель, путь).
2. **Документация** — все документы проектов (.md/.html/.pdf/.txt/.docx/.xlsx).
3. **Сервисы** — исполняемые файлы (`.exe`/`.bat`/`.cmd`, Python entry).
4. **MCP / Интеграции** — MCP-серверы (`.mcp.json`, `server.py` + `pyproject.toml`).
5. **На разбор** — неклассифицированные папки/файлы (для ручной пометки).
6. **Рекомендации** — список рекомендаций по наведению порядка.

Кнопки:
- **Обновить** — `katalog update`.
- **Экспорт** — экспорт HTML/JSON/MD + открыть папку в Explorer.
- **Открыть** — открыть путь строки в проводнике/приложении.
- Двойной клик по строке — открыть путь.

## Классификация сущностей

| Kind | Условие |
|------|---------|
| **Проект** | Папка с `.sln`/`.csproj` ИЛИ `pyproject.toml` + ≥2 исходника |
| **Сервис** | Папка с `.sln`/`.csproj`/`pyproject.toml` + исполняемые файлы (без `bin`/`obj`/venv) |
| **MCP-сервер** | Папка с `.mcp.json` ИЛИ `server.py`/`run_server.py` + `pyproject.toml`/`run.py`/`manifest.json` |
| **Документация** | Папка с ≥3 документов ИЛИ один файл `.md`/`.html`/`.pdf`/`.txt`/`.docx`/`.xlsx` |
| **Архив** | Имя входит в: OLD, _old, Merge, Prod_clean, AIS_old, Backup, Download, AIS-Restructured |
| **Временное** | Имя входит в: Logs, Temp, .pytest_cache, __pycache__, Export |
| **На разбор** | Не классифицировано |

## Состояния и рекомендации

| Состояние | Условие |
|-----------|---------|
| **Рабочий** | Есть README/AGENTS И исполняемые файлы |
| **Частично рабочий** | Есть README/AGENTS, нет исполняемых (или наоборот) |
| **Не проверен** | Нет README/AGENTS |
| **Заброшен** | Archive (архивная папка) |
| **Дубликат** | Имя совпадает с уже существующей сущностью (нормализация) |

| Рекомендация | Условие |
|--------------|---------|
| **Сохранить** | Рабочий / Частично рабочий |
| **Развивать** | Частично рабочий |
| **Дописать цель** | Нет README/AGENTS (для Проекта/Сервиса) |
| **Удалить** | Временная/служебная папка |
| **Заархивировать** | Архивная папка (OLD/Merge/...) |
| **Разобрать** | На разбор (не классифицировано) |

## Рекомендации по наведению порядка

1. **УДАЛИТЬ** временные папки (`Logs`, `Temp`, `.pytest_cache`, `Export`).
2. **ЗААРХИВИРОВАТЬ** архивные папки (`OLD`, `_old`, `Merge`, `Prod_clean`, `AIS_old`, `Backup`, `Download`, `AIS-Restructured`).
3. **ДОПИСАТЬ ЦЕЛЬ** — для каждого Проекта/Сервиса без README/AGENTS создать README с целью.
4. **РАЗОБРАТЬ** неклассифицированные папки (`raw`) — добавить в `overrides.json` или переименовать/удалить.

## Overrides

Файл `data\overrides.json` (UTF-8 без BOM) — ручные пометки:

```json
{
  "C:\\AIS\\AI\\NewFolder": {
    "kind": "Project",
    "name": "NewFolder",
    "goal": "Описание проекта",
    "description": "Подробности",
    "state": "Working",
    "mcp": { "entryPoint": "server.py", "configFile": ".mcp.json", "transport": "stdio" }
  }
}
```

При первом запуске `katalog update` файл автоматически заполняется из `C:\AIS\AI\Prod\docs\services_catalog.md` и `docs\services\*.md` (если `overrides.json` отсутствует). Дальнейшие правки — вручную.

## Известные ограничения v1

- Документы всех проектов сканируются без per-entity лимита (7978+ документов в выгрузке).
- HTML без фильтра/поиска (только секции + якоря).
- Конфигурация через env-переменные, не через UI.
- Мониторинг изменений в реальном времени отсутствует (только ручное обновление/CLI).
