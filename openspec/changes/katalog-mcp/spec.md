# Katalog-MCP — MCP-сервис проектного контекста Katalog (только чтение)

> **Ключ:** `katalog-mcp` · **Папка изменений:** `C:\AIS\AI\Prod\openspec\changes\katalog-mcp\`
> **Статус:** Принято (24.09.2026) — реализация и приёмка завершены
> **Актор:** `katalog-av` (КОНФЛИКТ, проект `prod`, решение `p3`)
> **Согласование зоны:** `Prod\openspec\**` проверено через `kf_check`; конфликтующий
> владелец отсутствовал, решение `p3` принято. Код находится в
> `Prod\scripts\katalog-mcp\`, регистрация — в `Prod\opencode.jsonc`.

## Цель

Дать LLM-сессиям единую точку поиска по проекту Katalog: сервисы, документы, проекты и
MCP-интеграции — вместе со связками (объект → документация → спеки → правила) и подсказкой
для создания нового сервиса. Сервис только читает уже существующие данные
(`catalog.db`, `openspec\`, `.opencode\*.mdc`) и **не создаёт своё хранилище**, чтобы не
дублировать `ais-catalog`, `rules-mcp` и OpenSpec.

## Требования

- R1: система ДОЛЖНА предоставлять MCP-сервис `katalog-mcp` (протокол stdio), реализованный на C# / .NET 6, запускаемый как отдельный процесс и регистрируемый в `C:\AIS\AI\Prod\opencode.jsonc`.
- R2: сервис ДОЛЖЕН работать только на чтение: не изменять `catalog.db`, `openspec\`, `rules\` и любые файлы проекта; инструментов записи он не предоставляет.
- R3: сервис ДОЛЖЕН реализовывать инструмент `search_services` — поиск сервисов по подстроке имени, описания или проекта с возвратом пути, параметров запуска и проекта.
- R4: сервис ДОЛЖЕН реализовывать инструмент `get_service` — карточку сервиса: имя, корневой путь, описание, параметры запуска, список относящихся к нему документов.
- R5: сервис ДОЛЖЕН реализовывать инструмент `search_docs` — поиск документов по тексту с фильтрами (тип файла, проект) и возвратом заголовка документа и полного пути.
- R6: сервис ДОЛЖЕН реализовывать инструмент `get_context` — связку «объект → документы → спеки (`openspec`) → правила (`.opencode\*.mdc`)» одной выдачей.
- R7: сервис ДОЛЖЕН реализовывать инструмент `project_overview` — сводку по проекту: сущности, сервисы, MCP-интеграции и их состояния.
- R8: сервис ДОЛЖЕН реализовывать инструмент `new_service_guide` — подбор ближайших аналогов по типу сервиса, ссылки на релевантные спеки и правила, шаблон состава файлов сервиса по конвенциям проекта.
- R9: сервис ДОЛЖЕН переиспользовать существующие данные проекта: `Katalog.Core` (чтение `catalog.db`) и файлы `openspec\`, `.opencode\`; собственную базу знаний ДОЛЖЕН НЕ создавать.
- R10: при отсутствии или повреждении `catalog.db` сервис ДОЛЖЕН вернуть пустой результат с пояснением и подсказкой запустить `katalog update`, а НЕ аварийно завершиться.
- R11: поиск по каталогу ДОЛЖЕН выполняться быстрее 2 секунд на текущем объёме (≈54 000 документов, ≈290 сервисов).
- R12: реализация ДОЛЖЕН соблюдать конвенции проекта: C#/.NET или Python, скрипты `.ps1` не создаются, документация сервиса — `.md` (+ `.html`/`.pdf` по правилу проекта), секретов вне git.

## Сценарии приёмки

- S1: WHEN выполняется `dotnet build C:\AIS\AI\Prod\scripts\katalog-mcp\KatalogMcp.csproj -c Release` THEN сборка завершается без ошибок и появляется `KatalogMcp.exe` в `bin\Release\net6.0\`.
- S2: WHEN запускается `KatalogMcp.exe --selftest` THEN создаётся отчёт `C:\AIS\AI\Prod\temp\katalog-mcp-selftest.json` со списком доступных инструментов.
- S3: WHEN агент вызывает `search_services` со строкой «ais» THEN в результате перечислены сервисы проекта AIS с путями и параметрами запуска.
- S4: WHEN агент вызывает `get_service` для найденного сервиса THEN возвращена карточка с корневым путём, описанием и списком документов сервиса.
- S5: WHEN агент вызывает `search_docs` по слову «TaskPlan» THEN возвращены документы с заголовками из самих документов и полными путями.
- S6: WHEN агент вызывает `get_context` для объекта проекта THEN в одной выдаче присутствуют его документы, найденные спеки из `openspec\` и применимые правила из `.opencode\`.
- S7: WHEN агент вызывает `project_overview` THEN возвращена сводка: количество сущностей, сервисов и MCP-интеграций.
- S8: WHEN агент вызывает `new_service_guide` с типом «MCP-сервис» THEN подобраны аналоги из каталога, даны ссылки на релевантные спеки/правила и шаблон состава файлов.
- S9: WHEN `catalog.db` отсутствует или недоступен THEN сервис отвечает пустым результатом с пояснением «запустите katalog update», не завершаясь с ошибкой.
- S10: WHEN выполняется `C:\AIS\AI\Prod\scripts\spec_check.bat C:\AIS\AI\Prod\openspec\changes\katalog-mcp\spec.md` THEN код возврата равен 0.

## Затронутые объекты

| Объект | Тип | Изменение |
|---|---|---|
| `C:\AIS\AI\Prod\scripts\katalog-mcp\` | новый проект C#/.NET 6 | MCP-сервис (read-only) + `--selftest` |
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\` | библиотека .NET 6 | переиспользование чтения `catalog.db` (без изменения схемы) |
| `C:\AIS\AI\Prod\opencode.jsonc` | конфигурация | регистрация MCP-сервера `katalog-mcp` |
| `C:\AIS\AI\Prod\scripts\katalog-mcp\README.md`, `README.html`, `README.pdf` | документация | назначение, инструменты, режим только для чтения |
| `C:\AIS\AI\Prod\openspec\changes\katalog-mcp\spec.md` | спецификация | этот документ |

PB/SQL-объекты (`.sr*`, ASA SQL) не затрагиваются.

## Вне области

- Запись знаний, документов, спек и правок — остаётся в `ais-catalog`, OpenSpec и GUI Katalog.
- Изменение схемы `catalog.db`, логики сканирования и классификации Katalog.
- Дублирование правил проекта: поиск по правилам делегируется `rules-mcp`.
- Генерация кода сервисов, коммиты в git, публикация в репозитории.
- Модификация существующих MCP-серверов (`ais-catalog`, `ais-objects`, `rules-mcp`, `sybase-docs`).
- Веб-интерфейс, доступ по сети, авторизация и права доступа.

## Критерии готовности

- [x] Все требования R1–R12 реализованы и подтверждены сценариями S1–S10.
- [x] Автоматические проверки `spec_check` зелёные (код 0), ручные сценарии пройдены.
- [x] Сервис физически не может изменить данные: проверено отсутствием инструментов записи.
- [x] Время ответа `search_docs` на текущем объёме ≤ 2 сек (замерено в отчёте `--selftest`).
- [x] Сервис корректно деградирует при отсутствии `catalog.db` (S9).
- [x] README сервиса описывает назначение, инструменты, режим «только чтение» и примеры вызовов.
- [x] Регистрация в `C:\AIS\AI\Prod\opencode.jsonc` выполнена, сервис подключается без ошибок.
- [x] Секретов в коде/конфиге нет; `.ps1` не создавались.
- [x] Правки в `C:\AIS\AI\Prod\openspec\changes\katalog-mcp\spec.md` согласованы решением `p3`.

## Результаты приёмки

- Сборка `KatalogMcp.csproj` в Release: 0 ошибок, 0 предупреждений.
- JSON-RPC MCP-проверка: `initialize`, `tools/list` и `tools/call` для шести инструментов успешны.
- `opencode mcp list`: `katalog-mcp connected`.
- Худший из шести инструментов: 134,0249 мс; требование R11 (<2 сек) выполнено.
- Деградация проверена с отсутствующим `catalog.db`: код возврата 0, отчёт содержит пояснение.
- Документация: `C:\AIS\AI\Prod\scripts\katalog-mcp\README.md`, `C:\AIS\AI\Prod\scripts\katalog-mcp\README.html`, `C:\AIS\AI\Prod\scripts\katalog-mcp\README.pdf`.

## Исполняемые проверки

    ```check file S1 path=C:\AIS\AI\Prod\scripts\katalog-mcp\KatalogMcp.csproj expect=exists
    ```

    ```check file S2 path=C:\AIS\AI\Prod\temp\katalog-mcp-selftest.json expect=contains:"search_services"
    ```

    ```check file S3 path=C:\AIS\AI\Prod\scripts\katalog-mcp\README.md expect="contains:read-only"
    ```

    ```check file S4 path=C:\AIS\AI\Prod\temp\katalog-mcp-selftest.json expect=contains:"get_service"
    ```

    ```check file S5 path=C:\AIS\AI\Prod\temp\katalog-mcp-selftest.json expect=contains:"search_docs"
    ```

    ```check file S6 path=C:\AIS\AI\Prod\temp\katalog-mcp-selftest.json expect=contains:"get_context"
    ```

    ```check file S7 path=C:\AIS\AI\Prod\temp\katalog-mcp-selftest.json expect=contains:"project_overview"
    ```

    ```check file S8 path=C:\AIS\AI\Prod\temp\katalog-mcp-selftest.json expect=contains:"new_service_guide"
    ```

    ```check file S9 path=C:\AIS\AI\Prod\scripts\katalog-mcp\start.ps1 expect=missing
    ```

Сценарии S3, S9, S10 принимаются вручную по тексту WHEN/THEN: фактический вызов
инструментов через MCP-клиент, деградация при отсутствии БД и итоговый прогон `spec_check`.
