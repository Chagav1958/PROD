# JFR-flusher — фоновый сервис WAL-checkpoint + heartbeat (после JFR-c4)

> **Связано с:** [JFR-c4](file:///C:/AIS/AI/Prod/openspec/changes/JFR-c4/spec.md) (Mode=ReadOnly + retry для читателей — выполнено 21.10.2026);
> **GOVT-13 S10** (БД `C:\AIS\data\domain\ais-domain.db`, `journal_mode=wal`, `busy_timeout=5000`);
> **post S10 2026-10-20T19:02:31** на доске `prod` (на этом месте — ответвление «flusher — отдельный JFR-таск»).
> **Откуда:** обсуждение B→A combined JFR-фоллоупа (21.10.2026), согласовано запустить JFR-flusher в **следующей** сессии.
> **Спека:** `C:\AIS\AI\Prod\openspec\changes\JFR-flusher\spec.md`
> **Дата составления:** 21.10.2026 · **Статус:** подготовлено для запуска в новой сессии (код собран, приёмочный прогон готов; daemon — отложен до решения пользователя).
> **Кодировка файла:** UTF-8 без BOM (спека — read-only).
> **Рабочая БД:** `C:\AIS\data\domain\ais-domain.db` (WAL; default checkpoint threshold = 1000 frames).

---

## Цель

Не дать **WAL-файлу** разрастаться и не допустить «осиротевших» WAL-handle после рестарта `mcp-proxy`.
Для этого — периодически **открывать writer-mode сессию** на 50–100 мс, делать
`PRAGMA wal_checkpoint(TRUNCATE)` + записывать heartbeat-строку (`next4_jfr_heartbeat`).
Побочный эффект: читатели **никогда** не видят устаревший snapshot дольше `interval_sec`,
а при `mcp-proxy` рестарте первая операция делает recovery не дольше `interval_sec`.

JFR-c4 закрыл **BUSY на стороне читателя**. JFR-flusher закрывает **WAL-handle-orphan на стороне writer'а**.

---

## Что есть сегодня (на 21.10.2026, после JFR-c4)

| Компонент | Реализация | Что осталось |
|---|---|---|
| `N4.Next4Tools\Reader.cs` | Mode=ReadOnly + Cache=Shared + busy_timeout=5000 + retry on BUSY/LOCKED | — |
| `N4.Next4Tools.Search.OpenRo()` | делегат `Reader.Open()`, busy_timeout=5000 | — |
| `N4.Smoke.exe` | 5 readers × 20 iter ║ writer 50 rows → REPORT_OK, retry-log=0 | — |
| `next4-mcp` (McpServer.cs) | через `Search.OpenRo()` → BUSY не возникает | — |
| WAL checkpoint | авто-при >1000 frames в WAL; **никто периодически не запускает TRUNCATE** | **JFR-flusher** |
| Метрики contention | `n4_reader_retry.log` (JFR-c4) | heartbeat в БД (тут) |

**Главная проблема**: при длинном просмотре (например, ночью, когда `mcp-proxy` жив,
но аренды БД нет) WAL накапливает frames; после рестарта `mcp-proxy` SQLite делает
`passive checkpoint` — это может занять **секунды**, в течение которых первый запрос вернёт
`SQLITE_BUSY` (`McpServer.Лог` уже знает эти случаи — см. единичные «BUSY» в `mcp_proxy.log`).

---

## Требования

### R1. Сервис `N4.JFR.Flusher`

- **R1.1.** Новый проект `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.JFR.Flusher\N4.JFR.Flusher.csproj`:
  - `OutputType=Exe`, `TargetFramework=net6.0`, `AssemblyName=N4.JFR.Flusher`.
  - `ProjectReference` к `..\N4.Next4Tools\N4.Next4Tools.csproj` (используем `Cfg.DbPath` и `Reader` helpers по необходимости).
  - `InvariantGlobalization=false` (русский вывод в консоль).

- **R1.2.** `Program.cs` — статический класс + async `Main`:
  - Парсит аргументы: `--interval-sec N` (default=60), `--actor <name>` (default="N4-FLUSHER"),
    `--class db` (default), `--with-lease` (default off), `--once-flush` (разовый прогон + exit),
    `--db-path <path>` (default = `Cfg.DbPath` через `NEXT4_DB` / `AIS_DOMAIN_DB` env).
  - **Один writer-режим** соединения в каждой итерации (открыл → checkpointeвал → закрыл). Это не оставляет долгоживущих writer-сессий.
  - Никаких глобальных синглтонов или скрытых полей.

### R2. Heartbeat-таблица `next4_jfr_heartbeat`

- **R2.1.** На первой итерации `ensure` создаёт таблицу:
  ```sql
  CREATE TABLE IF NOT EXISTS next4_jfr_heartbeat (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      last_run_at TEXT NOT NULL,
      wal_size_before INTEGER NOT NULL,
      wal_size_after INTEGER NOT NULL,
      checkpointed_frames INTEGER NOT NULL
  )
  ```
- **R2.2.** На каждой итерации `INSERT OR REPLACE INTO next4_jfr_heartbeat(id,last_run_at,wal_size_before,wal_size_after,checkpointed_frames) VALUES (1, $ts, $before, $after, $ckpt)`.
- **R2.3.** Таблица привязана к БД АИС — НЕ к БД сервиса flusher'а; данные **доступны через `ais-catalog` MCP и `ais-links`** как обычные пользовательские таблицы (с фильтром `kind != "jfr_meta"`).

### R3. Checkpoint (TRUNCATE)

- **R3.1.** Выполнять `PRAGMA wal_checkpoint(TRUNCATE)` через `SqliteConnection` (`Mode=ReadOnly` НЕ подходит для checkpoint → обязательно **writer-mode**).
- **R3.2.** Перед checkpoint записать размер WAL-файла (`new FileInfo(Cfg.DbPath + "-wal").Length`).
- **R3.3.** После checkpoint снова записать размер WAL-файла + результат `pragma_wal_checkpoint(...)`.
- **R3.4.** Сравнить `before > after` — если `after ≥ before` (WAL не сократился), сообщить в лог `WARN: wal_size did not shrink`.

### R4. Логирование

- **R4.1.** Файл `C:\AIS\AI\Prod\NEXT\NEXT4\logs\jfr_flusher.log`:
  - Append при каждой итерации: `ts | pid | wal_size_before | wal_size_after | checkpointed_frames | busy | duration_ms | note`.
  - Первая строка — заголовок: `# JFR-flusher log, started at $ts, pid=$pid`.
  - `Encoding=utf8`, `NewLine=\n`.

- **R4.2.** Консоль (`Console.WriteLine`): укороченный формат `ts | before→after / ckpt=N / busy=X / ms=N`.

- **R4.3.** Никаких `Try/Catch` «проглатывающих» — все ошибки попадают в лог, после чего писать либо `WARN ...` либо (для `--once-flush`) ненулевой exit code.

### R5. Режимы работы

- **R5.1.** `--once-flush` — единственный прогон, запись в лог, exit 0 (норма) / exit 2 (если checkpoint не сократил WAL).
- **R5.2.** Без `--once-flush` — daemon: цикл `pragma_wal_checkpoint + heartbeat + sleep(interval_sec)` до `Ctrl+C` / `SIGTERM`.
- **R5.3.** Graceful shutdown через `Console.CancelKeyPress`: пишет в лог `STOP signal received`, выполняет финальную итерацию, освобождает аренду (если есть), exit 0.

### R6. Аренда (опциональная)

- **R6.1.** `--with-lease` — на старте выполняет `leases.py acquire --actor <--actor> --class db --ttl 5` через `Process.Start("python", "leases.py …")`.
- **R6.2.** Каждые **60 секунд** повторно `acquire` (аренда leases.py = `ttl_min` → автоматически истекает; продлеваем).
- **R6.3.** На graceful shutdown → `leases.py release --actor <--actor>`.
- **R6.4.** **Без `--with-lease`** — flusher работает как «полит-писатель»: может одновременно с N4 (snapshot/reindex), но тогда chalks up `WARN: concurrent writer detected in subsequent iteration`.
- **R6.5.** Если `process.Start leases.py` не сработал (нет python.exe или leases.py) — НЕ фатально; flusher просто логирует `WARN: lease subsystem unavailable` и работает в R6.4 режиме.

### R7. Конфликт с другими writer-ами

- **R7.1.** Snapshot/Restore (`Maintenance` writer-mode): пока эти команды держат writer-сессию, flusher пытается открыть **свой** writer-коннектор → SQLite WAL конфликт возможен (две writer-сессии на одной БД одновременно НЕ работают — SQLite не позволяет). В этом случае flusher получает `SqliteException code=5 (BUSY)` и ретраит (как у readers) с паузой 50–800 мс, до 3 попыток. Если не вышло → WARN одну строку и пропускает эту итерацию.
- **R7.2.** Reindex/BuildFts/BuildEmbed — то же самое через `--with-lease`/`--no-lease`. Без `--with-lease` flusher может быть отвергнут активным writer-сессией; flusher не блокирует writer.

### R8. Кодировка и стиль

- **R8.1.** Все новые `.cs` — UTF-8 без BOM.
- **R8.2.** Сообщения на русском (как в `Maintenance.Verify()`, `McpServer`, `Core`, `Reader`).
- **R8.3.** Имена классов, методов, переменных — на английском (конвенция C#).
- **R8.4.** Лог-файл `jfr_flusher.log` — `File.AppendAllText` с `Encoding=UTF8`, без BOM.

### R9. Документация

- **R9.1.** `C:\AIS\AI\Service\docs\services-registry.md` — новая строка `| **N4 JFR Flusher** | … | активен (по выбору пользователя) | …`.
- **R9.2.** Знание в `opencode-mcp`: `tag=JFR-flusher,N4,next4,wal-checkpoint,truncate,heartbeat,daemon,lease` — итог (3 строки).

---

## Приёмка (чеклист перед объявлением «готово для запуска»)

- [ ] `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.JFR.Flusher\bin\Release\net6.0\N4.JFR.Flusher.exe` **существует**, `>0` байт, новее исходников.
- [ ] `N4.JFR.Flusher.exe --once-flush` → `exit 0`, в логе `before→after / ckpt=N`, в БД появилась строка `next4_jfr_heartbeat` (id=1).
- [ ] `N4.JFR.Flusher.exe --once-flush` (повторный прогон) → строка `next4_jfr_heartbeat` обновилась (`last_run_at` свежее).
- [ ] `--interval-sec 2 --once-flush` (3 прогона подряд) → 3 строки в логе, никаких exception'ов.
- [ ] `--with-lease` (без `--once-flush`) → в `leases.py status` виден `db` lease принадлежащий `--actor`. Без `--with-lease` — нет.
- [ ] В `services-registry.md` новая строка N4 JFR Flusher с описанием и путями.
- [ ] Знание в `opencode-mcp` сохранено (id следом за предыдущим).
- [ ] Доска `prod`: `s5-s6-closeout` уже unregistered (состоялось 21.10.2026 00:07); юнит `jfr_flusher` открыт владельцем `jfr-flusher`.

---

## Что НЕ входит (out of scope)

- ❌ **Настоящий daemon-запуск** (NSSM/schtasks) — отдельный шаг в следующей сессии **по выбору пользователя**. Сейчас: код собран, `--once-flush` готов, daemon-режим кода готов, но **не запускается**.
- ❌ Prometheus/Grafana метрики.
- ❌ Smart-flusher (адаптивный интервал по нагрузке).
- ❌ Репликация WAL в `ais-search.db` (другое направление).
- ❌ Изменения в `Reader.cs` / `Maintenance.cs` / `McpServer.cs` — JFR-flusher живёт параллельно.
- ❌ Изменения в `services-registry.md` строке **N4.next4tools/Reader.McpServer** — только строка **N4 JFR Flusher** рядом с N4 row.

---

## Файлы

- **Новые (готовятся к выпуску)**:
  - `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.JFR.Flusher\N4.JFR.Flusher.csproj`
  - `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.JFR.Flusher\Program.cs`
  - `C:\AIS\AI\Prod\openspec\changes\JFR-flusher\spec.md` (этот файл)

- **Изменяемые**:
  - `C:\AIS\AI\Service\docs\services-registry.md` — новая строка между строками 37 и 38.

- **Артефакты сборки и приёмки**:
  - `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.JFR.Flusher\bin\Release\net6.0\N4.JFR.Flusher.exe`
  - `C:\AIS\AI\Prod\NEXT\NEXT4\logs\jfr_flusher.log` (создаётся при первом запуске)

---

## Метрики для новой сессии

После запуска daemon'а в новой сессии собирать:

1. `wal_size_before_kb` / `wal_size_after_kb` / динамика за сутки.
2. Количество `WARN: wal_size did not shrink` (если > 0 → конфликт с другим writer-ом; снизить `--interval-sec`).
3. Количество `BUSY retries` (если > 10 → поднять TTL retry-цикла или взять `--with-lease`).
4. Количество `lease subsystem unavailable` (для снятия → добавить leases.py в Path).

---

## Дальнейшая работа (после текущей подготовки)

- [ ] В новой сессии: запустить `N4.JFR.Flusher.exe --daemon --interval-sec 60` в фоне (Run / NSSM / schtasks).
- [ ] Через сутки собрать метрики из лога → если `wal_size_after < wal_size_before` стабильно > 95% итераций — flusher работает штатно.
- [ ] Через неделю: убрать проверки в `services-registry.md` из «выбор пользователя» → «активен».
- [ ] Следующая итерация JFR-* — **JFR-emb**: SHM-монитор (JFR-c4 retry-log + JFR-flusher checkpoints → единый отчёт).
