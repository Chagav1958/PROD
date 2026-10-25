# KATALOG v1.2 — полная документация

**Дата:** 15.10.2026
**Проект:** `C:\AIS\AI\Prod\services\Katalog`
**Технология:** C# / .NET 6.0 (WPF + CLI), SQLite (Microsoft.Data.Sqlite 6.0.0), sqlite-vec, ONNX Runtime, Kuzu 0.11.3
**Статус:** все 6 этапов плана v1.2 **ГОТОВЫ**; проект принят, эксплуатируется

Документ объединяет всю документацию KATALOG v1.2: назначение, архитектуру, все шесть
этапов плана, команды, хранилище, известные ловушки и регламент эксплуатации.
Файл состояния для рабочих сессий:
[`C:\AIS\AI\Prod\docs\katalog-stage3-resume.md`](file:///C:/AIS/AI/Prod/docs/katalog-stage3-resume.md).

---

## 1. Обзор

KATALOG — автоматический каталог всех проектов, документации и сервисов в `C:\AIS\AI`
с оценкой состояния и рекомендациями по наведению порядка. Сканирует файловую систему,
классифицирует сущности (проекты, сервисы, MCP-серверы, документация, архив, временное),
извлекает заголовки и описания из самих файлов, предоставляет поиск и граф связей.

**История версий:**

| Версия | Что сделано |
|---|---|
| v1.0 | Базовый каталог: сканирование, классификация, WPF-интерфейс, CLI, экспорт HTML/JSON/MD |
| v1.1 | Защита от антивирусной атаки (снапшоты, наблюдатель KES, триггер-токены) |
| **v1.2** | **Шесть этапов: кодировка+sanitize, .md-кэш, полнотекстовый поиск FTS5, семантический поиск sqlite-vec, граф Kuzu на C#, GBrain MCP-память** |

**Причина v1.2:** антивирус (Kaspersky Endpoint Security 12.10) удалял JSON-кэш
`data\descriptions\` по содержимому (детект `HEUR:Trojan.PowerShell.Obfus.b`): хеш-имена
файлов + массовая запись + команды в тексте описаний = «файлы с контекстом» под удаление.
Решение — этапы 1–2 (кодировка, sanitize, Markdown-формат), устойчивость данных дополнена
снапшотами (R6) и наблюдателем KES (R7/R8).

**Архитектура:**

```
C:\AIS\AI\Prod\services\Katalog\
├── Katalog.sln
├── Katalog.Core\       — библиотека (Scanner, Db, Assessor, Exporter, CatalogService,
│                         DescriptionCache, Embedder, Graph\* — Kuzu на C#)
├── Katalog.Cli\        — консольный CLI (katalog.exe)
├── Katalog.App\        — WPF-приложение (Katalog.exe)
├── scripts\            — katalog_graph.py (Python-эталон Stage 5 для сверки)
└── data\               — catalog.db (SQLite), catalog.kuzu (граф), descriptions\,
                          models\, graph_csv\, overrides.json
```

---

## 2. Сводная таблица этапов v1.2

| № | Этап | Итог | Дата |
|---|------|------|------|
| 1 | Кодировка + sanitize (`DescriptionCache.cs`) | **ГОТОВО** — AV-атака устранена, сборка 0 ошибок | 13.10.2026 |
| 2 | .md-кэш описаний с YAML frontmatter | **ГОТОВО** — 13 579 файлов `.md`, кракозябр 0 | 13.10.2026 |
| 3 | Полнотекстовый поиск SQLite FTS5 (`katalog search`) | **ГОТОВО** — проверено на реальной БД, 10 мс на запрос | 14.10.2026 |
| 4 | Семантический поиск sqlite-vec + гибрид RRF (`embed`, `--semantic`, `--hybrid`) | **ГОТОВО** — 41 074 вектора, мультиязычная fp16-модель | 14.10.2026 |
| 5 | Граф связей Kuzu на C# (P/Invoke) | **ГОТОВО** — 146 557 узлов, 329 282 ребра, 60,6 МБ | 14–15.10.2026 |
| 6 | GBrain MCP-память OpenCode | **ГОТОВО** — GBrain 0.60.243.0, мозг PGLite, 151 инструмент MCP | 15.10.2026 |
| — | Документация (этот документ, md+html+pdf) | **ГОТОВО** | 15.10.2026 |
| — | Смоук-папка `C:\AIS\AI\Prod\temp\katalog_smoke\` | **удалена** (96 файлов артефактов сборки, 15.10.2026) | 15.10.2026 |
| — | `status` MCP-серверов в `catalog.db` | **проставлен `active`** для работающих (Orchestrator, sybase-docs, wiki) | 15.10.2026 |

---

## 3. Этап 1 — кодировка и sanitize

**Файл:** `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\DescriptionCache.cs`

**Решённые проблемы:**

1. **Кодировка.** `ReadTextSmart` определяет кодировку файла последовательно:
   BOM → UTF-8 → CP1251 (fallback). Файлы без BOM на CP1251 (например
   `C:\AIS\AI\MCP_EWS\AGENTS.md`) больше не читаются как UTF-8 → нет двойной
   кодировки → нет «битых» JSON-файлов, детектируемых антивирусом.
2. **Триггер-токены KES.** `Sanitize()` заменяет исполняемые конструкции
   (`IEX`, `FromBase64String`, `-ExecutionPolicy Bypass`, `Start-Process`,
   `-WindowStyle hidden` и др.) на безопасный плейсхолдер «см. исходник».
   Список триггеров — единый, общий для C# и Python:
   `C:\AIS\AI\Prod\config\trigger_tokens.txt`. `Sanitize` вызывается в `Save()`
   для `Short` и `Topic`, а также в `ExtractMcp` — в кэше не хранятся команды
   запуска MCP-серверов (читаются из `.mcp.json` на лету в UI).
3. **`.editorconfig`** создан в `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\.editorconfig`
   (`charset = utf-8`, `insert_final_newline = true`).

**Приёмка:** сборка `Katalog.sln` — 0 ошибок; `katalog update --full` — файлы кэша
≤ 600 байт, кракозябр 0; антивирус больше не триггерит на `data\descriptions\`.

**Аудит триггеров:** `python C:\AIS\AI\Prod\scripts\trigger-audit.py` (сухой прогон),
`--write` (перезапись). Последний полный прогон: 8 237 файлов, остаток триггеров **0**.

---

## 4. Этап 2 — .md-кэш с YAML frontmatter

**Файл:** тот же `DescriptionCache.cs`

**Что изменено:**

| Метод | Было | Стало |
|---|---|---|
| `PathFor` | `{prefix}_{HashKey(key)}.json` | человекочитаемое имя `{prefix}_{SafeName(key)}_{хэш8}.md` |
| `SafeName` | отсутствовал | очистка имени от недопустимых символов Windows, обрезка до 80 символов |
| `Save` | JSON-запись | Markdown: YAML frontmatter (`---` … `---`: key, source, updated_at) + заголовок `# Title` + тело описания |
| `Load` | JSON-чтение | парсинг frontmatter по разделителям `---`, тема из `# Заголовок`, тело — оставшиеся строки |

**Результат:** 13 579 файлов `C:\AIS\AI\Prod\services\Katalog\data\descriptions\*.md`
— это **производный кэш**, восстанавливаемый командой `katalog update` (инкрементально)
или `katalog update --full` (автоснапшот → очистка → полная регенерация). Потеря файлов
кэша не критична (устойчивость данных R4).

---

## 5. Этап 3 — полнотекстовый поиск FTS5

**Файлы:**
`C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Db.cs`,
`C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\Program.cs`

**Схема:** автономные FTS5-таблицы `entity_fts`, `doc_fts`, `service_fts` с
триггерами синхронизации. Поиск — подзапрос с `bm25`-скорингом и `snippet`,
затем `JOIN` по `id`:

```sql
SELECT rowid AS rid, snippet(doc_fts, N, '«', '»', '…', 16) AS snip,
       bm25(doc_fts) AS sc FROM doc_fts WHERE doc_fts MATCH $q
```

**Публичный API:** `Db.Search(query, limit = 20, scope = "all", includeNoise = false)`
→ класс `SearchHit` (`Scope`, `Id`, `Key`, `Title`, `Path`, `Snippet`, `Score`).

**Разбор запроса (`FtsAttempts`):** слова (только буквы/цифры, длина ≥ 2) закавычены
как фразы — защита от `AND`/`OR`/`NOT`/`NEAR` и символов `:` `^` `*` `-`. Варианты
поиска `prefAnd`, `prefOr`, `exactOr`, `exactAnd` — берётся первый, давший находки.
Префиксная компенсация отсутствия морфологии в FTS5: слово короче 4 букв — точное,
иначе отсекается 3 символа и добавляется `*` («сканирования» → «сканирова»*).

**Фильтр актуальности (правило `doc`, обязательное!):**

| Зона | Условие |
|---|---|
| Актуально | `is_current = 1 AND is_noise = 0 AND is_archived = 0` |
| Шум | `is_noise = 1` |
| Архив | `is_archived = 1` |

**Никогда не фильтровать только по `is_current`** — у архивных документов
`is_current = 1` при `is_archived = 1` (баг пойман 14.10.2026, знание `ais-catalog` id=466).

**Исправленные замечания этапа:**

- **Замечание A:** каталог индексировал собственный кэш `data\descriptions\` (24 126 дублей).
  В `Scanner.cs` добавлен `IsOwnCacheDir` — проверка по **полному пути** к
  `DescriptionCache.CacheDir`, а не по имени папки в `ExcludedDirs` (папка `descriptions`
  может быть и у обычного проекта).
- **Замечание B:** архив не отсекался поиском. В `Db.cs` (`QueryDocs`) фильтр расширен
  до `is_current = 1 AND is_noise = 0 AND is_archived = 0`.

**Замеры:** запрос «инкрементальное сканирование» — 1 оригинал за 10 мс (ранее 8 находок
с дублями); `reanalyze` — «Совпадений нет» (архивные temp-логи отсечены), с `--all` — 5.

---

## 6. Этап 4 — семантический поиск sqlite-vec + гибрид RRF

**Файлы:**
`C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Katalog.Core.csproj`,
`...\Katalog.Core\KatalogConfig.cs`, `...\Katalog.Core\Embedder.cs`,
`...\Katalog.Core\Db.cs`, `...\Katalog.Cli\Program.cs`

**Стек:** `sqlite-vec` 0.1.7-alpha.2.1 (нативная `vec0.dll` из `runtimes\win-x64\native\`),
`Microsoft.ML.OnnxRuntime` 1.17.0, `Tokenizers.DotNet` 1.4.1 (+ runtime win-x64).

**Модель:** мультиязычная `Xenova/paraphrase-multilingual-MiniLM-L12-v2`, 384 измерения,
fp16 (выбор оператора 14.10.2026; корпус на 79,6% кириллический). Модель лежит в
`C:\AIS\AI\Prod\services\Katalog\data\models\paraphrase-multilingual-MiniLM-L12-v2\`.

**Схема:**

```sql
CREATE VIRTUAL TABLE IF NOT EXISTS doc_embedding USING vec0(
  embedding float[384], doc_id integer primary key, text_hash TEXT);
```

**Алгоритм `katalog embed`:** один `SELECT` по актуальным документам (`LEFT JOIN` к
`doc_embedding` по записанному `text_hash`) → сравнение SHA-256 в памяти → только там,
где хеш разошёлся или записи нет — `Embed(text)` (mean-pooling последнего слоя,
обрезка 128 токенов) → пакетная транзакция → `DELETE` + `INSERT` → `PruneEmbeddings`
(убирает векторы удалённых/архивных/шумовых документов). Инкрементальность подтверждена:
повторный запуск — «Индекс актуален».

**Гибрид `--hybrid`:** RRF-слияние выдачи FTS5 (15) и KNN (15); документ, найденный
обоими способами, получает приоритет.

**Итоги прогона:** 41 074 из 41 074 документов за 18,7 минут (fp16, CPU); `--semantic` —
5 документов за 107–131 мс; `--hybrid` — 157 мс. Сравнение качества: на запрос «как
добавить новый сервис в проект» FTS5 отдаёт совпадения слов по существу мимо, `--semantic` —
спеку по документации сервисов и openspec-подсказку.

**Пять ловушек vec0 (все пойманы фактическим прогоном, знания id=469/471/472):**

1. **Пулинг соединений Microsoft.Data.Sqlite 6.0** — `Dispose()` возвращает handle
   в пул уже с загруженным расширением; повторный `LoadExtension` падает
   («error during initialization»). Решение — `EnsureVec`: сначала `SELECT vec_version()`,
   и только при отказе явная загрузка расширения.
2. У `vec0` **нет колонки `rowid`** (в отличие от fts5) — в подзапросе берётся `doc_id`.
3. **`distance` — скрытая колонка:** вне условия `MATCH` возвращает `NULL`.
4. **`INSERT OR REPLACE` не поддерживается** → только `DELETE` + `INSERT`.
5. **Проба `vec_version()` требует собственного `catch`** — её отказ «no such function»
   норма; если гасить его внешним `catch`, `LoadExtension` не вызывается вовсе.

**Правило:** расширение SQLite грузится на каждое соединение отдельно — `EnsureVec`
вызывается перед ЛЮБОЙ vec0-операцией, а не один раз в конструкторе.

**Дополнительные ловушки API:**

- в `Microsoft.Data.Sqlite` 6.0 `EnableExtensions` и `LoadExtension` — это **методы**
  (свойство появилось в 7.0): `conn.EnableExtensions(true)`;
- в `vec0` любая не-векторная колонка объявляется **явно** в `CREATE VIRTUAL TABLE`;
- `Tokenizers.DotNet.Tokenizer.Encode(text)` возвращает **`UInt32[]`** (`.Length`,
  не `.Count`);
- в Xenova-экспорте нет готового `sentence_embedding` — только `last_hidden_state`,
  нужен mean-pooling.

---

## 7. Этап 5 — граф связей Kuzu на C#

**Реализация на C#** (перенос с Python 15.10.2026, знание `ais-catalog` id=482).
Официального .NET-SDK Kuzu нет, NuGet-биндинги собраны под net8/net10, в проекте
только .NET 6.0 → выбран **P/Invoke на официальный C API** Kuzu 0.11.3
(`kuzu.h` — 167 функций, `kuzu_shared.dll` 13,2 МБ; 24 нужных символа экспортируются).

**Код (подкоманда `katalog graph`):**

| Файл | Назначение |
|---|---|
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Graph\KuzuNative.cs` | P/Invoke-слой, 24 функции C API |
| `...\Katalog.Core\Graph\KuzuSession.cs` | открытие базы, запрос, отрисовка значений |
| `...\Katalog.Core\Graph\GraphBuild.cs` | SQLite → CSV → схема → COPY → verify |
| `...\Katalog.Core\Graph\GraphCommands.cs` | stats / demo / neighbors / path / query |
| `...\Katalog.Core\native\kuzu.h`, `...\native\kuzu_shared.dll` | нативные артефакты Kuzu 0.11.3 |

**Эталон для сверки (Python, оставлен):**
`C:\AIS\AI\Prod\services\Katalog\scripts\katalog_graph.py` — C# даёт те же счётчики
до единицы.

**Схема графа (6 типов узлов, 9 типов рёбер):**

```
(Doc) -[BELONGS_TO]-> (Entity) -[HAS_ARTIFACT]-> (Artifact)
(Entity) -[HOSTS]-> (McpServer)      (Entity) -[ROOT_DIR]-> (Dir)
(Doc) -[IN_GROUP]-> (DocGroup) -[CURRENT_VERSION]-> (Doc)
(Doc) -[DOC_LINK]-> (Doc)                     (из doc_link, 728 связей)
(Doc) -[LOCATED_IN]-> (Dir) -[PARENT_DIR]-> (Dir)
```

**Хранение:**

| Что | Путь |
|---|---|
| Источник (SQLite) | `C:\AIS\AI\Prod\services\Katalog\data\catalog.db` |
| Граф (Kuzu) | `C:\AIS\AI\Prod\services\Katalog\data\catalog.kuzu` |
| CSV-обмен | `C:\AIS\AI\Prod\services\Katalog\data\graph_csv\` |

**Итоги:** `graph build` — BUILD OK, verify-after-write: все 15 таблиц сошлись;
`graph stats` — **146 557 узлов / 329 282 ребра / 60,6 МБ**; `neighbors`, `path` (hops=2),
`query` (READ-ONLY) работают; попытка `DELETE` в `query` отклоняется фильтром
запрещённых слов + база открывается в режиме чтения (два слоя защиты от записи).

**Ловушки Kuzu 0.11.3 (пойманы фактическим прогоном):**

1. **База хранится ОДНИМ ФАЙЛОМ** (`catalog.kuzu`), а не каталогом — проверка
   «граф построен» через `os.path.isdir` ломается; правильно `File.Exists`/`os.path.exists`,
   удаление файла — `os.remove`.
2. **`doc_link.parent_group_id` / `child_group_id` содержат id ДОКУМЕНТОВ, а не групп**
   — несмотря на имена колонок (доказано: все 728 значений есть в `doc.id`).
   Связь построена как `DOC_LINK (Doc -> Doc)`.

**Три бага переноса на C# (закрыты 15.10.2026):**

1. `ObjectDisposedException` в CSV-писателе — `Close()` + повторный `Dispose()` из
   `using`; исправлено флагом идемпотентности.
2. `IN_GROUP = 0` — ключ словаря `doc_group` собран как `(id, dockey)` вместо
   `(entity_id, dockey)`: совпадений не было вовсе (не было частично неверных).
3. `KuzuSession.Open` требовал существующий файл, а `graph build` сначала удаляет
   его и пересобирает → проверка `File.Exists` оставлена только для режима чтения.

---

## 8. Этап 6 — GBrain MCP-память OpenCode

**Что это:** GBrain — персистентная память агента (remember / recall) для OpenCode
через MCP. Установлен на Windows 15.10.2026 (знание `opencode-mcp` id=159).

**Установленные компоненты:**

| Компонент | Где | Версия |
|---|---|---|
| Bun | `C:\AIS\AI\Prod\bin\bun\bun.exe` (в user PATH) | 1.4.3 |
| GBrain CLI | `C:\Users\vchaga\.bun\bin\gbrain.exe` (в user PATH) | 0.60.243.0 |
| Мозг (PGLite) | `C:\Users\vchaga\.gbrain\brain.pglite` (`GBRAIN_HOME=C:\Users\vchaga`) | schema v247 |
| Контент | `C:\Users\vchaga\.gbrain\content\9da92c10-c354-4873-a674-3db1fc137076\default` | 0 pages |
| Регистрация MCP | `C:\Users\vchaga\.config\opencode\opencode.jsonc`, блок `mcp.servers.gbrain` | 12-й сервер |

**Режимы (выбор оператора 15.10.2026):** `search.mode = conservative` (4K токенов,
10 кусков), `memory.auto_writeback = off` (автосохранение фактов из бесед выключено).
Семантика не настроена (`--no-embedding`) — только keyword-поиск.

**Проверки (пройдены):** remember → recall в новом CLI-процессе (персистентность
подтверждена) → настоящий MCP smoke-check stdio JSON-RPC: `initialize` → gbrain
0.60.243.0; `tools/list` → **151 инструмент**; `tools/call recall` → ответ 3919 байт.

**Ловушки установки (все в знании id=159):**

- `gbrain.exe` — bun-обёртка: в PATH нужны **оба** каталога (`Prod\bin\bun` +
  `~\.bun\bin`), иначе `serve` умирает молча сразу после старта
  (stderr «bun is not installed in %PATH%», EOF на stdout).
- `gbrain doctor --only harness_wiring` читает **только** `opencode.json` и не умеет
  в `opencode.jsonc` → warn «registration_unverified» при ручной записи в jsonc —
  ограничение самой проверки, не поломка регистрации (OpenCode мержит оба файла).
- `gbrain bootstrap hooks --harness opencode` здесь неприменим — падает с
  «not an agent workspace (agent.json absent)». Регистрация сделана прямой записью
  в `opencode.jsonc`.
- bun блокировал postinstall → закрыто `bun pm trust gbrain`.
- **PGLite = один процесс на базу:** второй живой `gbrain serve` (второе окно OpenCode)
  или CLI-команда во время работы serve падают на локе.
- В окружении есть `ANTHROPIC_API_KEY` — init его видит и настраивает expansion/chat
  «key-aware», ничего не записывая в config; в conservative режиме expansion выключен.
- Keyless-деградации (`degraded_recall`, `NO_ENTITY`, «duplicate detection degraded») —
  норма, не баг.

**Приёмка:** перезапуск OpenCode → привязка инструментов gbrain в новой сессии →
recall маркера «gbrain install check» → `gbrain forget 1` по согласию оператора.

---

## 9. Команды CLI (полная таблица)

CLI: `C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe`

| Команда | Описание |
|---|---|
| `katalog update [--full]` | Пересканировать `C:\AIS\AI` (инкрементально; `--full` — автоснапшот, очистка БД, полная регенерация) |
| `katalog list [--kind <тип>]` | Список сущностей (Project, Service, McpServer, Docs, Raw, Archive, Temp) |
| `katalog recommend` | Рекомендации по наведению порядка |
| `katalog export [--html\|--json\|--md]` | Экспорт каталога (по умолчанию — все три формата) |
| `katalog stats` | Метрики: актуальные/архивные/шумовые документы, группы, контроль кракозябр |
| `katalog reindex` | Пересчёт классификации и групп без обхода ФС (1–2 сек) |
| `katalog explain <путь>` | Почему файл попал в такую-то область (с учётом содержимого) |
| `katalog mojibake [--flagged]` | Отчёт по «кракозябрам» + самотест детектора |
| `katalog docheading <путь>` | Заголовок и описание из самого файла (md/html/txt/pdf/CHM) |
| `katalog docfacts <путь>` | Команды запуска и упомянутые файлы из текста документа |
| `katalog redesc [--limit N] [--fmt md,html]` | Перечитать заголовки/описания документов из файлов |
| **`katalog search <запрос> [--limit N] [--in doc\|entity\|service\|all] [--all]`** | **FTS5-поиск (Stage 3); `--all` включает архив и шум** |
| **`katalog embed [--full] [--limit N]`** | **Семантические векторы (Stage 4), инкрементально по SHA-256** |
| **`katalog search <запрос> --semantic [--limit N] [--all]`** | **Поиск по смыслу (KNN, sqlite-vec)** |
| **`katalog search <запрос> --hybrid [--limit N]`** | **Гибрид FTS5 + KNN (RRF-слияние)** |
| **`katalog graph build`** | **Построить граф Kuzu из SQLite (Stage 5), verify-after-write** |
| **`katalog graph stats`** | **Счётчики узлов/рёбер/размера** |
| **`katalog graph demo`** | **Демонстрационные обходы (топ каталогов, сущностей, цепочки doc_link, версии)** |
| **`katalog graph neighbors <doc_id>`** | **Соседи документа в графе** |
| **`katalog graph path <doc_a> <doc_b>`** | **Кратчайший путь между документами** |
| **`katalog graph query "<cypher>"`** | **Cypher-запрос (READ-ONLY, два слоя защиты от записи)** |
| **`katalog context <запрос> [--docs\|--all] [--limit N] [--exact [<фраза>]] [--path <путь>]`** | **Поиск контекста: документация из индекса и/или живой поиск по коду/текстам ФС; `--exact` — строгий дословный поиск; `--path` — ограничение области** |

**Переменные окружения:** `KATALOG_ROOT` (по умолчанию `C:\AIS\AI`), `KATALOG_DATA`
(`C:\AIS\AI\Prod\services\Katalog\data`), `KATALOG_OUTPUT` (`C:\AIS\AI\Prod\docs`).

**Правила:** `C:\AIS\AI\Prod\config\katalog.rules.json` — архив/шум/справочники.
Порядок правил в `CatalogRules.Classify` значим: «временный лог `.txt` в папке `temp`» —
это Archive, а не Noise.

**Примеры запуска:**

```powershell
dotnet build C:\AIS\AI\Prod\services\Katalog\Katalog.sln -c Release
powershell -NoLogo -Command "& 'C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe' search 'инкрементальное сканирование' --limit 8"
powershell -NoLogo -Command "& 'C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe' search 'как добавить сервис' --semantic --limit 5"
powershell -NoLogo -Command "& 'C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe' embed"
powershell -NoLogo -Command "& 'C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe' graph stats"
```

---

## 9-а. Поиск контекста (команда context, спека KATALOG-CONTEXT)

Сервис поиска контекста подбирает релевантные фрагменты — документы, код,
тексты — по запросу LLM-агента или разработчика. Два источника:

1. **Документация** (`--docs`, по умолчанию) — индекс `catalog.db` (FTS5, bm25,
   snippet): md/html/htm/txt/pdf/docx/xlsx/chm.
2. **Код и вообще всё** (`--all`) — документация из индекса + живой обход
   `C:\AIS\AI` по кодовым расширениям (`.cs`, `.py`, `.sql`, `.bat`, `.json`,
   `.ps1`, `.pb`, `.sr*` и др.). В индексе кода нет — поэтому живой обход;
   исключения обхода те же, что у сканера (`bin`, `obj`, `node_modules`,
   `.venv`, архивы/журналы, кэш `data\descriptions`); файлы читаются через
   `ReadTextSmart` (определение кодировки, лимит 1 МБ).

Опции строгого поиска (можно вместе):

- `--exact "<фраза>"` — дословное вхождение фразы без морфологии, префиксов
  и гибрида (регистр не важен). `--exact` без значения — строгим становится
  сам запрос из свободных слов.
- `--path <путь>` — строгое ограничение области: в режиме `docs` — фильтр по
  префиксу пути документа, в режиме `all` — обход только указанной папки
  (или файла). Несуществующий путь — ошибка, код возврата 1.

Примеры:

```powershell
& 'C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe' context "инкрементальное сканирование" --limit 5
& 'C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe' context "ReadTextSmart" --all --limit 10
& 'C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe' context --exact "EnsureVec(out string error)" --all
& 'C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe' context "поиск" --path C:\AIS\AI\Prod\services\Katalog
```

Выдача: для индекса — заголовок, полный путь, snippet; для файлов — имя файла
с номером строки, полный путь и строка с контекстом ±2 строки (совпадение
выделено «кавычками»). `--limit` ограничивает находки по каждому источнику
(по умолчанию 20, максимум 200), не более 3 совпадений на один файл.

---

## 9-б. Домены (KATALOG-DOMAINS)

Доменное разграничение делит единый каталог на четыре логических домена.
Домен определяется по пути файла (`DomainSegments` в
`C:\AIS\AI\Prod\config\katalog.rules.json`) и хранится в колонке `domain`
таблиц `entity`, `doc`, `artifact`, `mcp_server` (схема БД, версия 3;
миграция выполняется автоматически в `Db.Init()` и идемпотентна).

| Домен | Пути (DomainSegments) | Назначение |
|-------|----------------------|------------|
| **Personal** | `Prod\docs`, `Prod\scripts`, `Prod\bin`, `Prod\services` | собственные разработки |
| **Corporate** | `Prod\NEXT\NEXT4\data` | корпоративные материалы |
| **Shared** | `Prod\services` | сервисы и утилиты — видны во всех доменах |
| **External** | `External` | материалы иных источников |

### Команда `katalog domains`

| Подкоманда | Действие |
|-----------|----------|
| `list` | таблица: домен — сущности, документы, артефакты, сервисы |
| `stats` | метрики по доменам + итог |
| `migrate` | разовое заполнение `domain` по путям (идемпотентно) |
| `reclassify` | пересчёт доменов по актуальным правилам |

### Фильтр `--domain`

Добавлен в команды `search` и `context`. Значения: `Personal`, `Corporate`,
`External`, `Shared`, `all` (регистр не важен). Неверное значение — ошибка,
код возврата 1. Сервисы домена `Shared` остаются видимыми в любом фильтре.

```bat
katalog domains list
katalog domains stats
katalog search "авторизация" --domain Corporate
katalog context "ReadTextSmart" --domain Personal --all
```

Фактическое распределение в индексе (16.10.2026): Corporate — 2 194 документа;
Personal — 65 147 документов / 57 сущностей / 818 артефактов / 5 сервисов;
Shared — 24 134 документа / 5 артефактов (всего 91 475 документов).

**Ловушка реализации.** В SQL-паттернах классификации нельзя писать
`LIKE '%\NEXT\...\%' ESCAPE '\'` — обратные слэши путей съедаются как
escape-символы, и паттерн вырождается в `%NEXTNEXT4data%` (все записи
становятся `Personal`). Правильно — удваивать слэши:
`'%\\NEXT\\NEXT4\\data\\%' ESCAPE '\'`.

---

## 9-в. ТАБы доменов и поиск контекста в окне (KATALOG-GUI-DOMAINS)

Приложение `Katalog.exe` разделено на четыре верхнеуровневые вкладки (ТАБы) по домену
(спека `C:\AIS\AI\Prod\openspec\changes\KATALOG-GUI-DOMAINS\spec.md`):

| ТАБ | Домен | Что показывает |
|-----|-------|----------------|
| **Все** | весь каталог | прежний вид без фильтра |
| **Мои** | Personal + Shared | свои материалы, документы, сервисы |
| **Корпоративное** | Corporate | материалы из `C:\AIS\AI\Prod\NEXT\NEXT4\data` |
| **Иное** | External | материалы иных источников |

Внутри каждого ТАБа — подвкладки (ТАББы) категорий: Проекты, Документация,
Справочники, Общие/без описания, Сервисы, Архив, MCP/Интеграции, На разбор —
только непустые, с числом записей. Домен считается по пути классом
`Katalog.Core.DomainMap` (раздел `DomainSegments` из
`C:\AIS\AI\Prod\config\katalog.rules.json`).

**Поиск контекста** — подвкладка в каждом ТАБе, ограниченная путями домена:
поле «Запрос», галочка «Строгий поиск (дословно)», галочка «Живой поиск по коду и
текстам», поле «Ограничить папкой». Дополнительно — **пакетный поиск по файлу
контекстов** (по одному контексту в строке, строки с `#` игнорируются, галочка
«строго»): результат пишется либо в один общий файл, либо по файлу на каждый
контекст в указанную папку (переключатель режима вывода и поле пути). Движок —
`Katalog.Core.ContextSearch` (тот же, что у команды `katalog context`).

---

## 10. Хранилище данных

```
C:\AIS\AI\Prod\services\Katalog\data\
├── catalog.db        — SQLite: entity, artifact, doc, mcp_server, doc_group, doc_link,
│                       scan_run, archive_move + FTS5-таблицы + doc_embedding (vec0)
├── catalog.kuzu      — граф Kuzu ОДНИМ файлом (60,6 МБ)
├── descriptions\     — производный .md-кэш описаний (13 579 файлов, восстанавливаем)
├── graph_csv\        — CSV-обмен при построении графа
├── models\           — ONNX-модель + токенизатор (paraphrase-multilingual-MiniLM-L12-v2)
└── overrides.json    — ручные пометки (цели, описания, классификация)
```

**Итоги боевого прогона (14.10.2026):** `catalog.db` 102 МБ, 213 236 файлов;
`katalog stats`: 28 103 документов, 242 сервиса, кракозябр 0; FTS: `entity_fts` 57,
`doc_fts` 91 475, `service_fts` 5; векторов 41 074; граф 146 557 узлов / 329 282 ребра.

**Экспортируемые отчёты:** `C:\AIS\AI\Prod\docs\katalog.html`,
`C:\AIS\AI\Prod\docs\katalog.json`, `C:\AIS\AI\Prod\docs\services_catalog.md`.

**Статус MCP-серверов (заполнен 15.10.2026):** в таблице `mcp_server` проставлен
`active` у работающих серверов (Orchestrator, sybase-docs/Prod, wiki); у нерабочего
PB-LSP (`server.py` не найден) и архивного Prod_clean оставлен `unknown`.
Автоматическое вычисление статуса — отложено на v1.3.

---

## 11. Известные ловушки (сводка всех этапов)

| # | Ловушка | Решение |
|---|---|---|
| 1 | Фильтр только по `is_current` пропускает архив | Тройной фильтр: `is_current=1 AND is_noise=0 AND is_archived=0` |
| 2 | Пулинг соединений Microsoft.Data.Sqlite 6.0 ломает повторный `LoadExtension` | `EnsureVec`: сначала `vec_version()`, явная загрузка только при отказе |
| 3 | У `vec0` нет `rowid`; `distance` — скрытая колонка; нет `INSERT OR REPLACE` | `doc_id` в подзапросе; `distance` только в `MATCH`; `DELETE`+`INSERT` |
| 4 | Проба `vec_version()` без собственного `catch` гасит `LoadExtension` | Собственный `catch` вокруг пробы |
| 5 | Kuzu хранит базу одним файлом, не каталогом | Проверка `File.Exists`, удаление `os.remove` |
| 6 | `doc_link` содержит id документов, а не групп (несмотря на имена колонок) | Связь `DOC_LINK (Doc -> Doc)` |
| 7 | Баги переноса графа на C#: Dispose CSV, ключ словаря, Open до build | Флаг идемпотентности; ключ `(entity_id, dockey)`; `File.Exists` только для чтения |
| 8 | `gbrain.exe` — bun-обёртка: без bun в PATH serve умирает молча | В PATH оба каталога: `Prod\bin\bun` + `~\.bun\bin` |
| 9 | `gbrain doctor harness_wiring` не читает `.jsonc` | Норма: проверка ограничена, регистрация рабочая |
| 10 | PGLite — один процесс на базу | Не запускать второй `serve`/CLI-команды параллельно |
| 11 | Bash tool съедает `$_` и `$k` в `powershell -Command` | Команды без переменных, длинные пути повторять явно |
| 12 | Консоль PowerShell гасит кириллицу | Содержимое файлов — только через Read tool; `.sql`/`.bat` — `check_encodings.py` |

---

## 12. Правила окружения (обязательны при работе с KATALOG)

- Инструменты и скрипты — только C# или Python; создание `.ps1` категорически
  запрещено (антивирус удаляет скрипты; Bug-063/064/065).
- Проверка содержимого текстовых файлов — только через Read tool (PowerShell гасит
  кириллицу); `.sql`/`.bat` (cp1251) — через `C:\AIS\AI\Prod\scripts\check_encodings.py`.
- После исправления бага — знание в MCP (`ais-catalog_save_knowledge`).
- Изменения — только внутри `C:\AIS\AI\Prod\`.
- Информационные файлы задач — `C:\AIS\1 Release\<задача>\Describe\`, исполняемые —
  `C:\AIS\AI\Prod\<задача>\Script\`; временные файлы не оставлять, удалять только
  по точным полным путям.
- Устойчивость данных KES: снапшоты (`C:\AIS\AI\Prod\scripts\snapshot.py`),
  наблюдатель (`C:\AIS\AI\Prod\scripts\av_monitor.py`), триггер-токены
  (`C:\AIS\AI\Prod\config\trigger_tokens.txt`), verify-after-write в коде.
- Спека v1.2: `C:\AIS\AI\Prod\services\Katalog\docs\spec\v1.2-catalogue-redesign.md`.
- README сервиса: `C:\AIS\AI\Prod\services\Katalog\README.md` (+ .html, .pdf).
- Файл состояния работ: `C:\AIS\AI\Prod\docs\katalog-stage3-resume.md`
  (команда продолжения — **«продолжить KATALOG»**).

---

## 13. Отложено (кандидаты v1.3)

1. **Автоматическое вычисление `status` у MCP-серверов** при сканировании `.mcp.json`
   (сейчас заглушка `Status = "unknown"` в `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Scanner.cs`;
   заполнено вручную 15.10.2026).
2. **Включение семантики GBrain** (embedding-провайдер) — только с осознанным выбором
   режима поиска и стоимости.
3. **Мониторинг изменений ФС в реальном времени** (сейчас только ручное `katalog update`).

---

## 14. Знания MCP (все записи проекта KATALOG)

| Сервер | id | Содержание |
|---|---|---|
| `opencode-mcp` | 155 | Баг-фикс `Db.cs` (кавычка в verbatim-строке, порядок `Migrate`) |
| `opencode-mcp` | **159** | **Сводная запись Stage 6 (GBrain MCP)**: установка, 6 ловушек, проверки, точка возобновления |
| `ais-catalog` | 463, 464 | Устаревшие точки возобновления |
| `ais-catalog` | 465 | Итог Stage 3 (FTS5-поиск) |
| `ais-catalog` | 466 | Замечания A (кэш `descriptions`) и B (`is_archived` в фильтре); правило тройного фильтра |
| `ais-catalog` | 467 | Разведка Stage 4 (пакеты, модель, замеры, корпус) |
| `ais-catalog` | 469 | 7 операций `vec0` + ловушка пулинга соединений |
| `ais-catalog` | 471 | Баг «проба `vec_version()` без собственного `catch` гасит `LoadExtension`» |
| `ais-catalog` | **472** | **Сводная запись Stage 4** (код, замеры, 5 ловушек vec0) |
| `ais-catalog` | 475 | Stage 5 на Python: схема графа, счётчики, ловушки Kuzu |
| `ais-catalog` | **482** | **Сводная запись Stage 5 на C#** (P/Invoke, 3 бага переноса, ловушки C API) |

---

*Документ сформирован 15.10.2026. Версии: md + html + pdf (конвертация —
`C:\AIS\AI\Prod\scripts\Convert-Docs.ps1`).*
