# JFR-c4 — Mode=ReadOnly + retry для читателей next4.db (ais-domain.db)

> **Связано с:** [AS-1892-N4-11](file:///C:/AIS/AI/Prod/openspec/changes/AS-1892-N4-11/spec.md) (вынесенные из KATALOG MCP `next4-mcp` уже использует `Search.OpenRo()`),
> **GOVT-13 S10** (БД перенесена в `C:\AIS\data\domain\ais-domain.db`, `journal_mode=wal`),
> **data-center-plan §5 Ш6** (env-override вместо junction; Plan B применён).
> **Источник:** пост `s10-n4` на доске prod (2026-10-20T19:02:31): «Mode=ReadOnly и retry для остальных читателей запланированы отдельным JFR-таском».
> **Спека:** `C:\AIS\AI\Prod\openspec\changes\JFR-c4\spec.md`
> **Дата составления:** 21.10.2026 · **Статус:** в работе (B→A combined).
> **Кодировка файла:** UTF-8 без BOM (спека — read-only).
> **Рабочая БД:** `C:\AIS\data\domain\ais-domain.db` (WAL, busy_timeout=5000 — задано в БД).

---

## Цель

Сделать доступ к `next4.db` со стороны **всех читателей** детерминированным и безопасным при
параллельной работе **писателя** (`Snapshot`/`Restore`/`Reindex`/`BuildFtsIndex`/`BuildEmbed`/`Signature`,
а также `sqlite-vec`/ONNX из `Search.cs`). Гарантии:

1. **Никаких `SQLITE_BUSY` (код 5) на читателях** — либо `Mode=ReadOnly + BusyTimeout=5000`
   уже ловит блокировку, либо явный retry-цикл повторяет попытку до N раз.
2. **Никаких деградаций** на writer'е (write-сессии сохраняют свой режим, не конвертируются
   в `Mode=ReadOnly`).
3. **Единая точка** настройки busy_timeout и retry (не размазано по `.cs`).

## Что есть сегодня (на 21.10.2026)

| Файл / место | Текущий режим | BusyTimeout | Retry-on-BUSY | Источник |
|---|---|---|---|---|
| `Search.OpenRo()` (`Search.cs:322`) | `Mode=ReadOnly` | нет | нет | используется в `McpServer` (next4-mcp `table_context`/`table_search`/`table_get`/`table_consumers`/`table_path`) |
| `Maintenance.Verify()` (`Maintenance.cs:58`) | `Mode=ReadOnly` | нет | нет | ручной прогон `maint verify` |
| `DataFix.cs` reads (line 29, 59, 137, 172) | default (= writer) | нет | нет | вызывается из N4.* runners |
| `Graph.cs` reads (`Stats/Neighbors/Consumers/Path/ToRoot`) | передаваемое соединение | нет | нет | принимает коннектор от вызывающего |
| `LinkSanity.cs` reads (line 20, 134, 137) | default (= writer) | нет | нет | ручной прогон `linksanity` |
| `McpServer.cs` (next4-mcp) | `Search.OpenRo()` | нет | нет | через helper — см. выше |
| `Maintenance.Snapshot/Restore` (`Maintenance.cs:18,40,46`) | default (= writer) | нет | нет | НЕ рефакторим (writer) |
| `Maintenance.Reindex/Signature` (`Maintenance.cs:78,108`) | default (= writer) | нет | нет | НЕ рефакторим (writer) |
| `Search.BuildFts/BuildEmbed` (`Search.cs:41,269`) | default (= writer) | нет | нет | НЕ рефакторим (writer) |

**Главная проблема:** 4 читателя (`DataFix`, `LinkSanity`, `Maintenance.Verify`, плюс
`Search.OpenRo()` без busy_timeout) не имеют ни таймаута, ни retry. В WAL-режиме они обычно
не ловят BUSY (writes не блокируют reads), но на Windows при активном checkpoint от
checkpoint-залпа busy_timeout по умолчанию равен 0 — то есть первый же `Open()` на reader-side
упадёт мгновенно.

## Требования

### R1. Единый helper `N4Next4Tools.Reader`

- **R1.1.** Создать `Reader.cs` со **статическим** методом `Open(string? extraPragma = null)`:
  - Строка соединения: `Data Source={Cfg.DbPath};Mode=ReadOnly;Cache=Shared;BusyTimeout=5000`.
  - `Cache=Shared` — стандартная рекомендация для MS Data SQLite при `Mode=ReadOnly` и WAL (не даёт
    exclusive SHM-блокировки на каждую сессию; это снижает «шум» на читателях).
  - `Open()` сразу после создания. `Dispose` — стандартный `using`.
  - `Open()` **не повторяет** никакие попытки (это просто безопасное открытие). Retry on BUSY —
    отдельный метод (см. R2).

- **R1.2.** Создать `Reader.Run<T>(Func<SqliteConnection, T> work, int attempts = 5)` —
  запускает `work(con)`, ловит `SqliteException` с `SqliteErrorCode == 5` (SQLITE_BUSY) или
  `6` (SQLITE_LOCKED) и повторяет с экспоненциальной паузой: 50, 100, 200, 400, 800 мс
  (последняя попытка = 800 мс). Не-`BUSY`/`LOCKED` исключения пробрасываются.

- **R1.3.** Хелпер возвращает результат через `T`. На последней неудаче — бросает исходное
  исключение с текстом «after N attempts» (но оригинальный `SqliteException` сохраняется
  в `InnerException`).

- **R1.4.** Никаких глобальных синглтонов: helper создаёт **новое** соединение при каждом
  вызове (это и есть смысл repeatable-retry: каждый retry = новый `Open()` с `Cache=Shared`).

- **R1.5.** Логирование: каждая retry-попытка пишет в `temp\reader_retry.log` строку
  `ts | attempt | code | ms_to_next`. Файл лога создаётся с заголовком при первом запуске
  сессии (с PID процесса). Путь лога — `${TEMP}/n4_reader_retry.log` (на Windows —
  `C:\Users\vchaga\AppData\Local\Temp\n4_reader_retry.log`).

### R2. Рефакторинг существующих читателей

- **R2.1.** `Maintenance.Verify()` — заменить `new SqliteConnection($"Data Source={Cfg.DbPath};Mode=ReadOnly")`
  на `using var con = Reader.Open()`. Удалить inline-параметр Mode=ReadOnly.

- **R2.2.** `DataFix.cs` — заменить **все 4 места** (line 29, 59, 137, 172) на
  `using var con = Reader.Open()`. Операции **только для чтения** (`SELECT`/`COUNT`) — пройдут;
  если в одном из них есть INSERT/UPDATE — НЕ менять (оставить writer-режим, пометить TODO).

- **R2.3.** `LinkSanity.cs` — заменить **все 3 места** (line 20, 134, 137) на
  `using var con = Reader.Open()`. Если где-то есть запись — оставить как есть + TODO.

- **R2.4.** `Graph.cs` — изменить **сигнатуры** `Stats/Neighbors/Consumers/Path/ToRoot`:
  вместо `SqliteConnection con` параметра — **открывать** соединение внутри через `Reader.Open()`.
  Это устранит необходимость для вызывающего передавать коннектор (который мог быть writer-mode).

- **R2.5.** `Search.OpenRo()` — оставить как **public** backward-compat shim,
  но внутри делегировать на `Reader.Open()`. Добавить `BusyTimeout=5000` в строку соединения.
  Прямые вызовы `OpenRo()` (из `McpServer.cs`) продолжают работать.

### R3. Писатели — НЕ трогаем

- **R3.1.** `Maintenance.Snapshot/Restore/Reindex/Signature`, `Search.BuildFts/BuildEmbed`,
  любой другой код, содержащий `INSERT`/`UPDATE`/`DELETE`/`CREATE TABLE`/`PRAGMA journal_mode`/
  `VACUUM`/`REINDEX` — **оставляем** на `new SqliteConnection($"Data Source={Cfg.DbPath}")`
  (writer-mode). Это контрактное поведение; конвертировать в `Reader.Open()` — ЗАПРЕЩЕНО
  (writer не сможет писать в `Mode=ReadOnly` — получит `SQLITE_READONLY`).

- **R3.2.** Регрессия: после рефакторинга `maint snapshot` → ОК (snapshot создаётся, MD5 совпадает);
  `maint reindex` → ОК; `maint verify` → ОК (`integrity_check=ok`);

### R4. Smoke-тест (`N4.Next4Tools.Smoke`)

- **R4.1.** Новый исполняемый файл `bin\Release\net6.0-windows\N4.Smoke.exe`:
  - Открывает 5 параллельных reader-сессий через `Task.Run`.
  - Каждый reader в цикле 20× делает `SELECT COUNT(*) FROM AS_1892_DescribeAIS_Obj`
    + `SELECT COUNT(*) FROM AS_1892_DescribeAIS_Lnk`.
  - Запускает writer через `Lease.cs` (берёт lease `next4.db --actor N4-SMOKE`):
    - Внутри writer открывает default-mode коннектор и делает
      `INSERT OR REPLACE INTO next4_meta(key,value) VALUES('smoke_test', '522')`
      или удаляет dummy-row (без модификации основных таблиц).
  - Итог: `REPORT_OK` если ни один reader не упал; иначе — список stack-trace'ов.

- **R4.2.** Проверка лога `C:\Users\vchaga\AppData\Local\Temp\n4_reader_retry.log`:
  - 0 retry-строк = идеально.
  - 1–20 retry-строк = ОК (WAL checkpoint редко, но бывает).
  - > 20 retry-строк = WARN (читать `bin\logs\n4-smoke.log`).
  - Fail smoke, если хотя бы один reader throws после retry-цикла.

### R5. Совместимость с арендой

- **R5.1.** `Lease.cs` остаётся как есть (writer держит lease через `leases.py acquire --actor N4`).
- **R5.2.** `Reader.Open()` **не зависит** от lease (читатель может работать параллельно
  с writer'ом, если БД в WAL — это штатный сценарий).
- **R5.3.** Аренда БД — только для **писателей**, contract unchanged.

### R6. Кодировка и стиль

- **R6.1.** Все новые `.cs` — UTF-8 без BOM.
- **R6.2.** Сообщения на русском (как в `Maintenance.Verify()`, `McpServer`, `Core`).
- **R6.3.** Имена классов, методов, переменных — на английском (конвенция C#).

### R7. Документация и знания

- **R7.1.** Знание в `opencode-mcp`: tag `JFR-c4,N4,next4,mode-readonly,busy-timeout,retry,wal`
  с итогом (3 строки: что сделано / как проверить / что не трогали).
- **R7.2.** `C:\AIS\AI\Service\docs\services-registry.md` строка 30 (`N4` / прочие сервисы цикла):
  дописать «21.10.2026 JFR-c4: Mode=ReadOnly + busy_timeout=5000 + retry on SQLITE_BUSY —
  `Reader.cs`; readers (`Maintenance.Verify`, `DataFix`, `Graph`, `LinkSanity`) подключены
  через `Reader.Open()`; writers (`Snapshot/Restore/Reindex/Signature/BuildFts/BuildEmbed`)
  оставлены на default-mode — НЕ переводить на Reader.Open()».

## Приёмка (чеклист перед PR)

- [ ] `bin\Release\net6.0-windows\N4.Smoke.exe` запускается, даёт `REPORT_OK`,
      `C:\Users\vchaga\AppData\Local\Temp\n4_reader_retry.log` существует (0+ строк).
- [ ] `maint verify` → `integrity_check OK`, 10506 obj / 44409 lnk / ≥19696 search_doc.
- [ ] `maint snapshot` → OK (snapshot создан; MD5 присутствует в `archives/`).
- [ ] `linksanity` → OK (0 ошибок; счётчики прежние).
- [ ] `next4_search.py search --query …` → результаты прежние (без регрессии FTS).
- [ ] `next4.mcp` (tools/call `table_search`) → MCP-ответ `200 OK`, `links_stats` smoke по
      `smoke_aislinks.py` даёт `db=ais-domain.db, 10506 obj / 44409 lnk`.
- [ ] Знание в `opencode-mcp` сохранено; тег `JFR-c4`.

## Что НЕ входит в JFR-c4 (out of scope)

- ❌ Background JournalFlusherReader (отдельная фича для постоянного фонового процесса-флашера).
- ❌ Перевод `Snapshot`/`Restore` в `Mode=ReadOnly` (writer = writer).
- ❌ Новая абстракция Repository/DAO поверх Reader (минималистично: только helper).
- ❌ Изменения в `ais-links` (он уже `Mode=ReadOnly` через `Server.py`).
- ❌ Изменения в `next4_search.py write` (`build-index`/`embed`) — Python-сторона с lease,
      writer-mode остаётся writer-mode.

## Файлы

- **Новые:**
  - `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Next4Tools\Reader.cs` (helper ~80 строк)
  - `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Next4Tools.Smoke\Program.cs` (smoke runner)
  - `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Next4Tools.Smoke\N4.Next4Tools.Smoke.csproj`

- **Изменённые:**
  - `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Next4Tools\Maintenance.cs` (Verify — R2.1)
  - `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Next4Tools\DataFix.cs` (4 места — R2.2)
  - `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Next4Tools\LinkSanity.cs` (3 места — R2.3)
  - `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Next4Tools\Graph.cs` (5 сигнатур — R2.4)
  - `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Next4Tools\Search.cs` (OpenRo — R2.5)
  - `C:\AIS\AI\Service\docs\services-registry.md` (line 30 — R7.2)
