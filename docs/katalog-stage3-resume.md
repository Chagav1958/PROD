# KATALOG v1.2 — состояние работ (14.10.2026)

Файл состояния для любой новой сессии. Обновляется после каждого этапа.

## Статус по этапам плана пользователя

| # | Этап | Статус |
|---|------|--------|
| 1 | Исправить `Db.cs` (компиляция + рантайм), боевой прогон | **ГОТОВО** |
| 2 | Stage 3 «доиграть»: API поиска + команда `katalog search` | **ГОТОВО — проверено на реальной БД** |
| 3 | Stage 4 — semantic / sqlite-vec | **ГОТОВО — 41 074/41 074 вектора, сборка 0 ошибок, смоук 9/9, замеры сделаны** (`embed` + `--semantic` + `--hybrid`) |
| 4 | Stage 5 — Kuzu graph | **ГОТОВО — 146 557 узлов, 329 282 ребра, 60,6 МБ; build/stats/demo/neighbors/path/query прогнаны. Перенесён с Python на C# (P/Invoke), 15.10.2026 — знание id=482** |
| 5 | Stage 6 — GBrain MCP память для OpenCode | **ГОТОВО — GBrain 0.60.243.0 установлен на Windows, мозг PGLite создан (conservative, writeback off), запись в opencode.jsonc, MCP smoke-check: initialize + 151 инструмент + recall; 15.10.2026 — знание opencode-mcp id=159. Осталось: перезапуск OpenCode → привязка инструментов в новой сессии** |
| 6 | Документация (md + html + pdf) | **ГОТОВО — `C:\AIS\AI\Prod\docs\katalog-v1.2-polnaya-dokumentaciya.md` (+ .html, .pdf), 15.10.2026** |
| 7 | Судьба `C:\AIS\AI\Prod\temp\katalog_smoke\` | **ЗАКРЫТО — папка удалена (96 файлов артефактов сборки), 15.10.2026** |
| 8 | KATALOG-CONTEXT (поиск контекста) | **ГОТОВО — команда `katalog context`, спека `C:\AIS\AI\Prod\openspec\changes\KATALOG-CONTEXT\spec.md`, 16.10.2026** |

## Что сделано

1. **Stage 1** — кодировка и sanitize в `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\DescriptionCache.cs`.
2. **Stage 2** — 13579 `.md`-файлов в `C:\AIS\AI\Prod\services\Katalog\data\descriptions\`.
3. **Баг-фикс `Db.cs`** (знание `opencode-mcp` id=155): лишняя кавычка в verbatim-строке
   `cmd.CommandText = @"…"` (ошибки `CS1002`/`CS1010`) и `Migrate()`, вызывавший
   `EnsureColumn("doc_group", …)` до создания таблицы (`no such table`). Дубликаты FTS5-таблиц
   и триггеров удалены, нерабочий SQL sqlite-vec убран (пакета `sqlite-vec` в `.csproj` нет).
4. **Смоук-тест** `C:\AIS\AI\Prod\temp\katalog_smoke\` — 9 проверок OK
   (папка удалена 15.10.2026 по решению оператора).
5. **Сборка** `dotnet build C:\AIS\AI\Prod\services\Katalog\Katalog.sln -c Release` → 0 ошибок.
6. **Боевой прогон** `katalog update` → `C:\AIS\AI\Prod\services\Katalog\data\catalog.db`
   (102 МБ), 213236 файлов, `katalog stats`: 28103 документов, 242 сервиса, кракозябр 0.
   FTS наполнен: `entity_fts` 57, `doc_fts` 91475, `service_fts` 5.
7. **Stage 3 — поиск** (знание `ais-catalog` id=465): см. раздел ниже.
8. **Исправлены два замечания Stage 3** (знание `ais-catalog` id=466): см. раздел ниже.
9. **Stage 6 — GBrain MCP-память OpenCode** (знание `opencode-mcp` id=159): см. раздел ниже.
10. **KATALOG-CONTEXT — поиск контекста** (спека `C:\AIS\AI\Prod\openspec\changes\KATALOG-CONTEXT\spec.md`):
    команда `katalog context` с двумя режимами (`--docs` / `--all`), строгий поиск
    (`--exact`, `--path`), сборка 0 ошибок, S1–S7 зелёные, документация в тройном формате.

## Исправления 14.10.2026 — замечания A и B

### A. Каталог индексировал собственный производный кэш

Файлы `C:\AIS\AI\Prod\services\Katalog\data\descriptions\*.md` (свой кэш описаний)
попадали в обход `Scanner.WalkDir` → в `doc_fts` → в выдачу как дубли оригиналов
(один заголовок до 4 раз: оригинал + путь в `data\descriptions`). Найдено **24126** строк.

- **Код:** в `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Scanner.cs` добавлен метод
  `IsOwnCacheDir(string path)` — сравнение `Path.GetFullPath(path)` с
  `Path.GetFullPath(DescriptionCache.CacheDir)` (`OrdinalIgnoreCase`, после `TrimEnd`
  разделителей). В `WalkDir` перед рекурсией: `if (IsOwnCacheDir(sub)) continue;`.
  **Проверка по точному пути, а не по имени в `ExcludedDirs`** — папка `descriptions`
  может быть у обычного проекта, и тогда потерялась бы его документация.
- **Данные:** разовым `UPDATE doc SET is_noise=1, area='Noise', archive_reason=...`
  по `full_path LIKE '%\services\Katalog\data\descriptions\%'` помечено 24126 строк
  (осталось 0 «актуальных»). Временные Python-скрипты удалены.

### B. Архив не отсекался поиском, хотя `--all` заявлен как «архив и шум»

Причина — **не в классификации, а в фильтре поиска**:

1. `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\CatalogRules.cs`,
   `DefaultArchiveSegments` (стр. 71-78) содержит `"temp"`, `"log"`, `"logs"`;
2. правило `segments.Any(s => ArchiveSegments.Contains(s))` (стр. 351) стоит
   **раньше** правила `.txt → Noise` (стр. 367);
3. поэтому `NEXT4\temp\reanalyze_log.txt` — это `area='Archive'`, а не Noise.

**Ключевой факт о данных:** у архивных документов фактически `is_current = 1`
при `is_archived = 1`. Фильтр `is_current = 1 AND is_noise = 0` их пропускал.

- **Код:** в `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Db.cs` (`QueryDocs`,
  ~стр. 1447) фильтр стал
  `WHERE d.is_current = 1 AND d.is_noise = 0 AND d.is_archived = 0`.

### Результаты проверки

| Проверка | Было | Стало |
|---|---|---|
| `search 'инкрементальное сканирование'` | 8 находок (4 дубля кэша + архив) | **1** оригинал, 9 мс |
| `search 'reanalyze'` | 3 (архивные temp-логи) | **«Совпадений нет»** |
| `search 'reanalyze' --all` | 5 | 5 (архив и шум доступны) |
| Сборка | — | 0 ошибок |
| Смоук-тест | — | 9/9 |

### Правило на будущее

Для `doc` три логические зоны: **актуально** = `is_current=1 AND is_noise=0 AND is_archived=0`,
**шум** = `is_noise=1`, **архив** = `is_archived=1`. **Никогда не фильтровать только по
`is_current`** — он не исключает архив. Также: порядок правил в `CatalogRules.Classify`
значим, «временный лог `.txt` в папке `temp`» — это Archive, а не Noise.

### Замечание про `status` — ЗАКРЫТО 15.10.2026

В таблице `mcp_server` базы `C:\AIS\AI\Prod\services\Katalog\data\catalog.db` проставлен
`active` у реально работающих серверов (id 6 Orchestrator, 8 sybase-docs/Prod, 10 wiki);
у нерабочего PB-LSP (`server.py` не найден) и архивного Prod_clean оставлен `unknown`.
Автоматическое вычисление статуса при сканировании — отложено на v1.3
(`Scanner.cs` по-прежнему пишет заглушку `Status = "unknown"`).

## Stage 3 — что реализовано

**`C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Db.cs`** (вставлено перед `Dispose()`):

- `FtsAttempts(query)` — разбор запроса на слова (только буквы/цифры, длина ≥ 2), каждое слово
  закавычено как фраза (защита от `AND`/`OR`/`NOT`/`NEAR` и символов `:` `^` `*` `-`);
  варианты `prefAnd`, `prefOr`, `exactOr`, `exactAnd` — берётся первый, давший находки.
  `Prefixed(w)`: слово короче 4 букв — точное; иначе отсекается 3 символа (для 4–5 букв — 1)
  и добавляется `*` — компенсирует отсутствие морфологии в FTS5.
- `Search(query, limit = 20, scope = "all", includeNoise = false)` — публичный вход.
- `SearchOnce` — области `all|doc|entity|service`, сортировка `OrderBy(Score).ThenBy(Title).Take(limit)`.
- `QueryDocs` / `QueryEntities` / `QueryServices` — FTS в подзапросе
  (`SELECT rowid AS rid, snippet(tbl, N, '«','»','…',16) AS snip, bm25(tbl) AS sc
  FROM tbl WHERE tbl MATCH $q`), затем `JOIN` по `id = rid`.
  Фильтры: `doc` — `is_current=1 AND is_noise=0`; `entity` — `is_current=1`; `mcp_server` — без фильтра.
  Имя сервиса — `LEFT JOIN entity e ON e.id = m.entity_id`.
- `Shorten(text, 200)`; класс `SearchHit`: `Scope`, `Id`, `Key`, `Title`, `Path`, `Snippet`, `Score`.

**`C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\Program.cs`**:

- `"search" => Search(args),` в `switch`; строка помощи в `Usage()`.
- `Search(string[] args)`: `<запрос...>`, `--limit N` (0 или > 200 → 20),
  `--in doc|entity|service|all`, `--all` (включая архив и шум).

### Результаты проверки (все зелёные)

| Проверка | Результат |
|---|---|
| Сборка | 0 ошибок |
| Смоук-тест | 9/9 |
| `search 'инкрементальное сканирование' --limit 8` | 8 находок за **10 мс**, релевантное сверху |
| Синтаксис `"стем"*` в FTS5 | **валиден** (риск из прошлой записи снят) |
| Направление `bm25` | ASC = лучший сверху, подтверждено |
| Фильтр шума | работает: `reanalyze` → 3 без `--all`, 5 с `--all` |
| `--in service 'stdio'` | 5 сервисов с именами и путями `.mcp.json` |
| `--in entity 'prod'` | 5 сущностей |
| Пустой запрос `zzzzz qqqqq` | корректная подсказка, код 0 |

### Выявленные замечания — ЗАКРЫТЫ 14.10.2026

См. раздел «Исправления 14.10.2026» выше (знание `ais-catalog` id=466).
Осталось только замечание про `status = 'unknown'` у сервисов.

## Этап 3: Stage 4 (semantic / sqlite-vec) — ЗАВЕРШЁН 14.10.2026

Сводное знание: `ais-catalog` **id=472** (полный текст этапа: код, замеры, ловушки,
карта воздействия, точка возобновления).

Реализуемость **доказана фактическим прогоном** в тестовом проекте
`C:\AIS\AI\Prod\temp\stage4_recon\` (знание `ais-catalog` id=467), затем код перенесён
в `Katalog.Core` и проверен на реальной БД (знание `ais-catalog` id=469).

### Что подтверждено

| Вопрос | Ответ |
|---|---|
| Есть ли пакет `sqlite-vec` для .NET | **Да**, `sqlite-vec` 0.1.7-alpha.2.1 (asg017, MIT, 221 тыс. загрузок), dependency: none |
| Где нативная библиотека | `runtimes\win-x64\native\vec0.dll` (278 КБ) — **не** в корне сборки |
| Загрузка в `Microsoft.Data.Sqlite` 6.0 | `EnableExtensions(true)` + `LoadExtension(path, null)` — авто-точка входа работает |
| Работает ли `vec0` | `vec_version() = v0.1.7-alpha.2.1`, KNN, `vec_f32`, `vec_distance_cosine/L2` |
| Работает ли fp16 на CPU | **ДА** — гипотеза о неработоспособности опровергнута |
| Токенизатор | `Tokenizers.DotNet` 1.4.1 + `runtime.win-x64` — `Encode(text)` возвращает **`UInt32[]`** (числовые id) |
| Модель эмбеддингов | `Xenova/paraphrase-multilingual-MiniLM-L12-v2`, 384 изм., скачана (367 МБ) |

### Два критичных нюанса API (ловушки)

1. **В `Microsoft.Data.Sqlite` 6.0 `EnableExtensions` и `LoadExtension` — это МЕТОДЫ, а не
   свойства** (свойство появилось в 7.0). Пишется `conn.EnableExtensions(true)`, иначе
   ошибка `CS1656: «группа методов»`. `LoadExtension` принимает только `(file, proc)`.
2. **В `vec0` любая не-векторная колонка объявляется явно**:
   `CREATE VIRTUAL TABLE emb USING vec0(embedding float[384], id integer primary key);`
   Без объявления `id` вставка падает с «table emb has no column named id».
3. `Tokenizers.DotNet.Tokenizer.Encode(text)` → **`UInt32[]`**, а не список строк
   (`.Count` → `CS1659`; у массива только `.Length`).
4. В Xenova-экспорте **нет готового `sentence_embedding`** — только
   `last_hidden_state [-1,-1,384]`, нужен mean-pooling. Макс. длина — 128 токенов.

### Замеры на реальной модели (mean-pooling, CPU)

| Модель | Скорость | 41 074 док. | Релевантный | Нерелевантный |
|---|---|---|---|---|
| `model_int8.onnx` (113 МБ) | **4,3 мс/док.** | **~3 мин** | 0,6006 | 0,3245 |
| `model_fp16.onnx` (224 МБ) | 23,3 мс/док. | ~16 мин | 0,6197 | 0,2815 |

fp16 выбирает пользователь: чуть лучшее разделение (0,338 против 0,276) при в 5,4 раза
большей скорости. Разовая операция — приемлемо.

KNN на реальных 384-мерных векторах корректен: запрос «инкрементальное сканирование
каталога» → сначала `id=3` («Инкрементальное сканирование пересчитывает только
изменённые файлы», distance 2,979), затем `id=1` («Каталог индексирует документы…», 3,277).

### Замер корпуса (меняет объём работы)

- актуальных `doc` — **41 074**, из них `area='Reference'` (внешние справочники) — **38 391 (93,5%)**;
- реальной документации проекта — **2 683**, с текстом >40 символов — 1 273;
- средний объём текста на документ — **47 символов**;
- корпус на **79,6% кириллический** (поэтому английская `all-MiniLM-L6-v2` отклонена);
- текущих сущностей — 42.

### Решение пользователя (14.10.2026)

- модель — **мультиязычная fp16**;
- эмбеддить — **все актуальные 41 074** документа.

### Реализация (код написан, сборка 0 ошибок, проверено на реальной БД)

| Файл | Что сделано |
|---|---|
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Katalog.Core.csproj` | подключены `sqlite-vec` 0.1.7-alpha.2.1, `Microsoft.ML.OnnxRuntime` 1.17.0, `Tokenizers.DotNet` 1.4.1, `Tokenizers.DotNet.runtime.win-x64` 1.4.1 |
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\KatalogConfig.cs` | `ModelDir` / `ModelPath` (fp16, fallback int8) / `TokenizerPath` / `EmbeddingDimensions=384` / `MaxTokens=128` |
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Embedder.cs` | `TryLoad`, `Embed(string) -> float[384]`, `ToJson`, `Cosine`, `Describe`, `CheckAvailability`; обёртка исключений |
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Db.cs` | `EnsureVec` (проба `vec_version()` → `LoadExtension`), `BeginBatch`/`EndBatch`, `EmbeddingCount`, `CountCurrentDocs`, `GetDocsToEmbed(force)`, `UpsertEmbedding`, `PruneEmbeddings`, `SearchSemantic`, `TextHash` (SHA-256), класс `DocEmbedTask` |
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\Program.cs` | команда `katalog embed [--full] [--limit N]` и флаг `katalog search --semantic`; обе в `Usage()` |

**Схема таблицы** (вспомогательная колонка `text_hash` — ради инкрементальности):

```sql
CREATE VIRTUAL TABLE IF NOT EXISTS doc_embedding USING vec0(
  embedding float[384], doc_id integer primary key, text_hash TEXT);
```

**Алгоритм `katalog embed`:** один `SELECT` по актуальным документам (`LEFT JOIN` к
`doc_embedding` → записанный `text_hash`) → сравнение `SHA-256` в памяти → там, где
хеш разошёлся или записи нет, `Embed(text)` → пакетная транзакция → `DELETE` + `INSERT`
(`vec0` не принимает `INSERT OR REPLACE`) → `PruneEmbeddings` (убирает векторы
удалённых/ушедших в архив/шум документов).

### Пять ловушек vec0, найденных при написании кода (знания id=469 и id=471)

1. **Пулинг соединений Microsoft.Data.Sqlite 6.0** — главная. `Dispose()` возвращает
   handle в пул, и возвратный handle **уже содержит** расширение; повторный
   `LoadExtension` падает с `error during initialization` (чередование OK→FAIL→OK).
   Решение — `EnsureVec`: сначала `SELECT vec_version()`, и только при отказе явная
   загрузка. Проверено во всех сценариях: последовательные соединения, два
   одновременных, `Pooling=false`, переоткрытие файла БД.
2. **У `vec0` нет колонки `rowid`** (в отличие от `fts5`) — в подзапросе берётся `doc_id`.
3. **`distance` — скрытая колонка**: вне условия `MATCH` возвращает `NULL`.
4. **`INSERT OR REPLACE` не поддерживается** → `DELETE` + `INSERT`.
5. **Проба `vec_version()` требует СОБСТВЕННОМУ `catch`**: её отказ `no such function` —
   норма, и если гасить его внешним `catch`, то `LoadExtension` не вызывается вовсе
   (это поймано на фактическом прогоне после переноса кода в `Db.cs`).

**Правило на будущее:** расширение SQLite грузится на каждое соединение отдельно —
поэтому `EnsureVec` вызывается перед ЛЮБОЙ vec0-операцией, а не один раз в конструкторе.
`Init()` расширения не трогает — так `Db.Init()` остаётся работоспособной без `vec0.dll`.

### Итоги прогона на реальной БД (14.10.2026)

| Проверка | Результат |
|---|---|
| Сборка `Katalog.sln` | **0 ошибок** |
| Смоук `katalog_smoke` | **9/9** (регрессии Stage 3 нет) |
| `katalog embed --limit 50` | 50 векторов записано, 38 мс/док |
| Повторный `--limit 50` | «требует эмбеддинга: 41024» = 41074 − 50 → **инкрементальность подтверждена** |
| Полный `katalog embed` | **41074 из 41074 за 18,7 мин** (27 мс/док, 0 ошибок, prune 0) |
| Повторный `katalog embed` | «требует эмбеддинга: 0 → Индекс актуален» |
| `search --semantic` (пустой индекс) | корректная подсказка «сначала выполните: katalog embed» |
| `search --semantic --limit 5` | 5 документов, 107–131 мс |
| `search --semantic --all` | путь без фильтра актуальности работает |
| `search --hybrid --limit 5` | RRF-слияние, 157 мс (FTS 15 + вектор 15) |

**Сравнение качества одного запроса «как добавить новый сервис в проект»:**

- FTS5 (`search 'добавить сервис' --in doc`) — мимо сути: «Добавление серий бланков
  ОСАГО», «Сервис печати отчётов pfc_n_cst_dwsrv_report» (совпадение слов);
- `--semantic` — по смыслу: СПЕКА по документации сервисов, `openspec\changes\katalog-mcp\spec.md`
  («подсказка для создания нового сервиса»), план документации сервиса;
- `--hybrid` — сверху документ, найденный обоими способами (rrf 0.02858 против 0.01639
  у одиночного №1), ниже — и FTS-совпадения, и семантические кандидаты.

### Модель на диске

`C:\AIS\AI\Prod\services\Katalog\data\models\paraphrase-multilingual-MiniLM-L12-v2\`

## Этап 4: Stage 5 (Kuzu graph) — ЗАВЕРШЁН 14.10.2026

**Реализация — C# (перенесено с Python 15.10.2026, знание id=482).**
Официального .NET-SDK Kuzu нет, NuGet-биндинги `Ladybug` 0.3.1 собраны под
net8.0/net10.0, а в проекте только .NET 6.0 → выбран **P/Invoke на официальный
C API**: архив `libkuzu-windows-x86_64.zip` (v0.11.3) = `kuzu.h` (167 функций) +
`kuzu_shared.dll` (13,2 МБ); все 24 нужных символа реально экспортируются
(проверено разведкой ctypes).

**Код (подкоманда `katalog graph`):**

| Файл | Назначение |
|---|---|
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Graph\KuzuNative.cs` | P/Invoke-слой, 24 функции C API |
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Graph\KuzuSession.cs` | открытие базы, запрос, отрисовка значений |
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Graph\GraphBuild.cs` | SQLite → CSV → схема → COPY → verify |
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Graph\GraphCommands.cs` | stats / demo / neighbors / path / query |
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\native\kuzu.h`, `...\native\kuzu_shared.dll` | нативные артефакты Kuzu 0.11.3 |

**Эталон для сверки (Python, оставлен):** `C:\AIS\AI\Prod\services\Katalog\scripts\katalog_graph.py`
— C# даёт те же счётчики до единицы.

**Команды:** `katalog graph build` · `stats` · `demo` · `neighbors <doc_id>` ·
`path <doc_a> <doc_b>` · `query "<cypher>"` (READ-ONLY).

**Хранение:**

| Что | Путь |
|---|---|
| Источник (SQLite) | `C:\AIS\AI\Prod\services\Katalog\data\catalog.db` |
| Граф (Kuzu) | `C:\AIS\AI\Prod\services\Katalog\data\catalog.kuzu` |
| CSV-обмен | `C:\AIS\AI\Prod\services\Katalog\data\graph_csv\` |

**Схема графа (6 типов узлов, 9 типов рёбер):**

```
(Doc) -[BELONGS_TO]-> (Entity) -[HAS_ARTIFACT]-> (Artifact)
(Entity) -[HOSTS]-> (McpServer)      (Entity) -[ROOT_DIR]-> (Dir)
(Doc) -[IN_GROUP]-> (DocGroup) -[CURRENT_VERSION]-> (Doc)
(Doc) -[DOC_LINK]-> (Doc)                     (из doc_link, 728 связей)
(Doc) -[LOCATED_IN]-> (Dir) -[PARENT_DIR]-> (Dir)
```

**Итоги прогона:**

| Проверка | Результат |
|---|---|
| `build` | **BUILD OK**, verify-after-write: все 15 таблиц сошлись |
| `stats` | **146 557 узлов / 329 282 ребра / 60,7 МБ** |
| `demo` (4 запроса) | топ каталогов, топ сущностей (PB 30478), цепочки `doc_link`, версии |
| `neighbors 240` | документ → Entity `Common` → 2 каталога до корня → группа 43589 |
| `path 117270 117315` | **hops = 2**, узлы пути названы читаемо |
| `query` + `DELETE` | отклонено: «запрос не READ-ONLY, запрещённые слова: DELETE» |

**Две ловушки Kuzu 0.11.3, пойманные фактическим прогоном:**

1. **База хранится ОДНИМ ФАЙЛОМ** (`catalog.kuzu`, 60,7 МБ), а не каталогом.
   `os.path.isdir` возвращает `False` → ломались очистка перед пересборкой, подсчёт
   размера («0 Б») и проверка «граф построен». Правильно: проверять `os.path.exists`,
   удалять файл через `os.remove`, каталог — через `shutil.rmtree`.
   Подтверждено дважды: тестовая база `stage5_kuzu_test` после `rmtree` оказалась файлом.
2. **`doc_link.parent_group_id` / `child_group_id` содержат id ДОКУМЕНТОВ, а не групп**
   — несмотря на имена колонок. Доказательство: все 728 значений есть в `doc.id`;
   значения 82602/82600 больше 52690 строк `doc_group`, то есть не могут быть id групп
   (пересечение 60 штук — случайное совпадение номеров). Первая сборка дала
   `CHILD_GROUP = 59` вместо 728 и связывала неповторные группы — исправлено на
   `DOC_LINK (Doc -> Doc)`, после чего все 728 связей на месте.

**Три бага переноса на C# (15.10.2026, полный разбор в знании id=482):**

1. `ObjectDisposedException: Cannot write to a closed TextWriter` — `Csv.Close()`
   освобождал `StreamWriter`, а `using` в конце блока вызывал `Dispose()` →
   повторный `Flush()`. Исправлено флагом `_closed` (`Dispose()` стал идемпотентным).
2. **`IN_GROUP = 0`** вместо 91475 — ключ словаря `doc_group` собран как
   `(id, dockey)` вместо `(entity_id, dockey)`: на стороне документа ключ правильный,
   поэтому совпадений не было вовсе, а не было частично неверных.
3. `KuzuSession.Open` требовал существующий файл, а `graph build` сначала его
   удаляет и пересобирает → падал сразу после удаления. Проверка `File.Exists`
   оставлена только для режима чтения (на запись Kuzu создаёт файл сам).

**API Kuzu, подтверждённый разведкой:** `CREATE NODE/REL TABLE`,
`COPY ... FROM '<file.csv>' (HEADER=true)` (в CSV рёбер первые 2 колонки = from/to,
имена заголовков не важны; пути — только прямыми слэшами), `MATCH`/обходы,
`MATCH p=(a)-[:REL* SHORTEST]->(b)` + `UNWIND nodes(p)`, `CALL table_info('X') RETURN *`,
`CALL show_tables() RETURN *`, `kuzu.Database(path, read_only=True)` (запись → RuntimeError),
`res.get_column_names()`.

**Слои защиты от записи:** (1) фильтр запрещённых слов в `assert_readonly`;
(2) открытие базы в режиме `read_only=True`.

**Кириллица:** `sys.stdout.reconfigure(encoding="utf-8", errors="replace")` в начале
`main()` — иначе консоль cp1251 гасит русские названия документов.

## Стартовые команды

```powershell
dotnet build C:\AIS\AI\Prod\services\Katalog\Katalog.sln -c Release
powershell -NoLogo -Command "& 'C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe' search 'инкрементальное сканирование' --limit 8"
powershell -NoLogo -Command "& 'C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe' search 'как обновить каталог' --semantic --limit 5"
powershell -NoLogo -Command "& 'C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe' embed"
powershell -NoLogo -Command "& 'C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe' help"

powershell -NoLogo -Command "& 'C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe' graph build"
powershell -NoLogo -Command "& 'C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe' graph stats"
powershell -NoLogo -Command "& 'C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe' graph demo"
powershell -NoLogo -Command "& 'C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe' graph neighbors 240"
powershell -NoLogo -Command "& 'C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe' graph query 'MATCH (d:Doc)-[:LOCATED_IN]->(dir:Dir) WHERE d.is_current = true AND d.is_noise = false AND d.is_archived = false RETURN dir.path, count(*) AS n ORDER BY n DESC LIMIT 5'"
```

## Правила окружения

- Инструменты — только C# или Python; создание `.ps1` запрещено (антивирус удаляет скрипты).
- Проверка содержимого файлов — только через Read tool (PowerShell гасит кириллицу).
- После исправления бага — знание в MCP (`ais-catalog_save_knowledge`).
- bash tool (shell) съедает `$_` и переменные вида `$k` внутри `powershell -Command` —
  писать команды без переменных, длинные пути повторять явно.
- Информационные файлы задачи — `C:\AIS\1 Release\<задача>\Describe\`, исполняемые —
  `C:\AIS\AI\Prod\<задача>\Script\`.

## Stage 6 — GBrain MCP-память OpenCode (15.10.2026, знание `opencode-mcp` id=159)

**Что установлено (всё в рабочем состоянии):**

| Компонент | Где | Версия |
|---|---|---|
| Bun | `C:\AIS\AI\Prod\bin\bun\bun.exe` (в user PATH) | 1.4.3 |
| GBrain CLI | `C:\Users\vchaga\.bun\bin\gbrain.exe` (в user PATH) | 0.60.243.0 |
| Мозг (PGLite) | `C:\Users\vchaga\.gbrain\brain.pglite` (`GBRAIN_HOME=C:\Users\vchaga`) | schema v247 |
| Контент | `C:\Users\vchaga\.gbrain\content\9da92c10-c354-4873-a674-3db1fc137076\default` | 0 pages |
| Регистрация MCP | `C:\Users\vchaga\.config\opencode\opencode.jsonc`, блок `mcp.servers.gbrain` (`type: local`, `serve --surface full`, startup timeout 60 с) | 12-й сервер |

**Режимы (выбор оператора 15.10.2026):** `search.mode = conservative` (4K токенов, 10 кусков; матрица
стоимости показана дословно по гайду), `memory.auto_writeback = off` (автосохранение фактов из бесед
выключено). Семантика НЕ настроена (`--no-embedding`, keyless) — только keyword-поиск; деградации
`degraded_recall` / `NO_ENTITY` / «duplicate detection degraded» — норма, не баг.

**Проверки (пройдены):** remember #1 и #2 (provenance `install-check`) → `recall` в **новом** CLI-процессе
(`total=2`, персистентность подтверждена) → настоящий MCP smoke-check stdio JSON-RPC (python subprocess):
`initialize` → gbrain 0.60.243.0; `tools/list` → **151 инструмент**; `tools/call recall` → ответ 3919 байт.

**Ловушки установки (все зафиксированы в знании id=159):**
- `gbrain.exe` — bun-обёртка: в PATH нужны **оба** каталога (`Prod\bin\bun` + `~\.bun\bin`), иначе
  `serve` умирает молча сразу после старта (stderr «bun is not installed in %PATH%», EOF на stdout).
  Поэтому обязателен полный перезапуск OpenCode: конфиг и PATH читаются при старте сессии.
- `gbrain doctor --only harness_wiring` читает **только** `opencode.json` и не умеет в `opencode.jsonc`
  (`harness-wiring.ts:131`) → warn «registration_unverified» при ручной записи в jsonc — ограничение
  самой проверки, а не поломка регистрации (OpenCode мержит оба файла).
- `gbrain bootstrap hooks --harness opencode --no-hooks` здесь неприменим — падает с
  «not an agent workspace (agent.json absent)» (требует agent workspace полного личного агента).
- bun блокировал postinstall gbrain → закрыто командой `bun pm trust gbrain` из каталога
  глобальной установки `C:\Users\vchaga\.bun\install\global`.
- PGLite = один процесс на базу: второй живой `gbrain serve` (второе окно OpenCode) или CLI-команда
  во время работы serve падают на локе (исключения `sync`, `sweep --once`).
- В окружении есть `ANTHROPIC_API_KEY` — init его видит и настраивает expansion/chat «key-aware»,
  ничего не записывая в config; в conservative режиме expansion выключен.

**Оставшийся шаг приёмки:** перезапустить OpenCode → в новой сессии проверить привязку инструментов
gbrain (recall маркера «gbrain install check») → `gbrain forget 1` по согласию оператора.

## Команда продолжения

**«продолжить KATALOG»** — **v1.2 ЗАВЕРШЁН ПОЛНОСТЬЮ 15.10.2026 + KATALOG-CONTEXT 16.10.2026**:
все 6 этапов ГОТОВЫ (Stage 1-2 кодировка/.md-кэш, Stage 3 FTS5, Stage 4 sqlite-vec + гибрид,
Stage 5 граф Kuzu на C#, Stage 6 GBrain 0.60.243.0), документация в тройном формате
(`C:\AIS\AI\Prod\docs\katalog-v1.2-polnaya-dokumentaciya.md` + .html + .pdf),
`C:\AIS\AI\Prod\temp\katalog_smoke\` удалена, `status` MCP-серверов заполнен.
**KATALOG-CONTEXT (16.10.2026):** команда `katalog context` с режимами `--docs`/`--all`,
строгий поиск `--exact`/`--path`, S1–S7 зелёные, автоприёмка 4/4, документация обновлена.
Единственный хвост — подтверждение привязки gbrain после перезапуска OpenCode
(в новой сессии: recall маркера «gbrain install check» → `gbrain forget 1` по согласию
оператора). Отложено на v1.3: автовычисление `status`, семантика GBrain, мониторинг ФС.

## Знания MCP

- `opencode-mcp` id **155** — баг-фикс `Db.cs`.
- `ais-catalog` id **463**, **464** — устаревшие точки возобновления.
- `ais-catalog` id **465** — итог Stage 3 (актуальная сводная запись).
- `ais-catalog` id **466** — исправления замечаний A (кэш `descriptions`) и B (`is_archived`
  в фильтре поиска); содержит правило «не фильтровать doc только по `is_current`».
- `ais-catalog` id **467** — полная разведка Stage 4 (пакеты, модель, замеры, корпус).
- `ais-catalog` id **469** — 7 проверенных на практике операций `vec0` + ловушка пулинга
  соединений Microsoft.Data.Sqlite 6.0.
- `ais-catalog` id **471** — баг «проба `vec_version()` без собственного `catch` гасит
  `LoadExtension`»: корневая причина, исправление, правило для расширений SQLite.
- `ais-catalog` id **472** — **сводная запись Stage 4** (код, замеры, 5 ловушек vec0,
  карта воздействия, точка возобновления). Основная запись этапа.
- `ais-catalog` id **475** — Stage 5 на Python (`katalog_graph.py`): схема графа
  (6 типов узлов, 9 типов рёбер), счётчики, две ловушки Kuzu 0.11.3.
- `ais-catalog` id **482** — **сводная запись Stage 5 на C#** (P/Invoke на C API,
  3 бага переноса, ловушки C API Kuzu для C#, точка возобновления). Основная запись этапа.
- `opencode-mcp` id **159** — **сводная запись Stage 6 (GBrain MCP)**: установка на Windows
  (Bun 1.4.3 + GBrain 0.60.243.0, PGLite, conservative, writeback off), ручная регистрация
  в `opencode.jsonc`, 6 ловушек (bun-обёртка требует bun в PATH, doctor читает только
  `opencode.json`, bootstrap требует agent workspace, блокировка postinstall, лок PGLite,
  `ANTHROPIC_API_KEY` в окружении), проверки remember/recall/JSON-RPC, точка возобновления.
