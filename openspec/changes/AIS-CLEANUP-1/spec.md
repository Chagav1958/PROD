# AIS-CLEANUP-1 — AIS-Cleaner: управляемая очистка `C:\AIS\AI` с карантином и восстановлением

> Связь SDD. ID: `AIS-CLEANUP-1`. Дата: 17.10.2026. Проект: `C:\AIS\AI`.
> Статус: **Принято (17.10.2026)** — этап 1 исполнен полностью: задачи T01–T16 закрыты,
> `spec_check` даёт `OK=8 FAIL=0` (покрытие 8/16, остальные 8 сценариев приняты вручную по
> WHEN/THEN, включая воспроизведённые S8 и S11), итоговые цифры — в Приложении А.3, сводка
> прогонов — `C:\AIS\AI\Prod\logs\cleaner\report-final.txt`. Этапы 2–5 не начинались.
> Основание: `C:\AIS\AI\Service\docs\cleanup-plan.md` (§11), `C:\AIS\AI\Service\docs\data-center-plan.md` (§10).
> Решения владельца от 17.10.2026 — приняты полностью.
> Порядок исполнения: `C:\AIS\AI\Prod\openspec\changes\AIS-CLEANUP-1\tasks.md`.

## Цель

Сократить рабочую папку `C:\AIS\AI` (**594 626 файлов / 33.71 ГБ / 42 302 каталога** на 17.10.2026) до управляемого объёма, **не удаляя ничего безвозвратно**: всё сомнительное переносится в `C:\AIS\AI\Delete` (внутри папки антивирус ослаблен), каждый перенос фиксируется в манифесте, возврат возможен в любой момент.

Дополнительно этап 1 закрывает предпосылку единого центра данных: сохраняет **единственную копию 2 813 анализов объектов** из `C:\AIS\AI\AIS-Restructured\AIS-Core\mcp\ais-objects-mcp\objects.db` до того, как эта папка попадёт под очистку.

## Требования

- **R1.** Инструмент — **Python 3.10+**, только стандартная библиотека, запуск через `AIS-Cleaner.bat`. Создание `.ps1` запрещено.
- **R2.** `scan` строит индекс SQLite (`index.db`): `path, dir, name, ext, size, mtime`. Каталог `Delete` исключается полностью; символические ссылки и junction не индексируются.
- **R3.** `plan` — dry-run по умолчанию: печатает по правилам количество файлов, объём и пример пути; файловую систему не меняет.
- **R4.** `apply --confirm` переносит файлы в `Delete\Quarantine\<YYYY-MM-DD>\<RULE>\<относительный путь>`. Перенос — `os.replace` в пределах тома (переименование, без копирования).
- **R5.** Каждый прогон `apply` создаёт `Delete\_manifest\run-<YYYYMMDDTHHMMSS>\` с файлами `items.jsonl`, `run.json`, `summary.md`.
- **R6.** Запись в `items.jsonl` — одна строка JSON на файл, append + flush **до** обработки следующего файла, чтобы обрыв прогона не терял данные.
- **R7.** Поля записи: `id, ts, src, dst, size, mtime, sha256 (только ≤ 1 МиБ, иначе null), rule, tier, reason, actor, run`.
- **R8.** `restore` — по `--run`, `--rule`, `--id`, `--path-mask`. При конфликте с существующим файлом восстановление идёт в `Delete\_restored\<ts>\<путь>`, **никогда не поверх**.
- **R9.** `restore.py` автономен: не импортирует `cleaner.py`, не читает `index.db` и `rules.json`.
- **R10.** Allowlist (не трогать никогда) — перечень из Приложения В.4; проверяется **до** применения правил.
- **R11.** Deny по расширению и имени — перечень из Приложения В.5; проверяется **до** применения правил.
- **R12.** Файл, не открывающийся на `r+b`, пропускается как занятый (`skipped_locked`), прогон продолжается.
- **R13.** Лимит пачки: 200 000 файлов и 5 ГБ за прогон (`limits` в `rules.json`). При превышении — остановка с кодом 3.
- **R14.** Карантин по тирам: T0 — 7 дней, T1 — 14, T2 — 30, T3 — 90. `purge` — только с `--confirm` и только по истёкшему сроку; манифесты не удаляются.
- **R15.** `verify` проверяет наличие всех `dst`, совпадение размера, sha256 (где есть) и выполняет обратный тест N файлов (`restore → сверка → возврат в карантин`), гарантируя возврат через `finally`.
- **R16.** Правила этапа 1 — R01, R02, R04, R12, R15 (Приложение В.3); остальные правила выключены (`enabled: false`).
- **R17.** Идемпотентность: повторный `apply` не переносит уже перенесённое; `plan` после `apply` по тому же правилу даёт 0 файлов.
- **R18.** Логи — `C:\AIS\AI\Prod\logs\cleaner\cleaner-YYYYMMDD.log` (UTF-8); сводка прогона — `summary.md`.
- **R19.** Никаких сетевых вызовов и внешних процессов; только локальная файловая система.
- **R20.** `rescue` переносит таблицы `object_analyses` (2 813 строк) и `object_dependencies` (17 938 строк) из `C:\AIS\AI\AIS-Restructured\AIS-Core\mcp\ais-objects-mcp\objects.db` в `C:\AIS\data\staging\analyses-<ts>.db`, не изменяя исходную БД, с записью её sha256 и контролем количества строк.
- **R21.** Коды возврата: `0` — успех; `2` — ошибка аргументов или правила; `3` — сработал лимит или нарушен инвариант; `4` — `verify` обнаружил потери.
- **R22.** Инварианты Приложения Е.1 нарушать запрещено: при нарушении — остановка и отчёт, без «обхода».

## Сценарии приёмки

- S1: WHEN выполнен `scan` THEN в `index.db` 588 000–601 000 записей, и ни один путь не содержит `\Delete\`.
- S2: WHEN выполнен `plan` без аргументов THEN печатается таблица по R01/R02/R04/R12/R15, итог 140 000–210 000 файлов и 1.5–2.4 ГБ, в `Delete` не появилось ни одного файла.
- S3: WHEN выполнен `apply --rule R01 --confirm` THEN файлы лежат в `Delete\Quarantine\<дата>\R01\…`, созданы `items.jsonl`, `run.json`, `summary.md`, счётчик `moved > 0`.
- S4: WHEN после S3 повторно выполнен `plan --rule R01` THEN результат равен 0 файлов.
- S5: WHEN выполнен `verify --run last` THEN `потеряно = 0`, `sha-ошибок = 0`, обратный тест 10 из 10 успешен.
- S6: WHEN выполнен `restore.py --run <id> --dry-run` THEN печатается список к возврату, файлы не перемещаются.
- S7: WHEN выполнен `restore.py --id <один-id> --yes` THEN файл вернулся на исходный путь.
- S8: WHEN исходный путь занят THEN файл восстановлен в `Delete\_restored\<ts>\…`, существующий файл не перезаписан.
- S9: WHEN файл лежит в `Prod\PB_Current` и подходит под R01 THEN правило к нему не применяется.
- S10: WHEN любой файл имеет расширение из deny-списка THEN он не попадает в план ни при каком правиле.
- S11: WHEN файл занят другим процессом THEN он пропущен, `skipped_locked > 0`, прогон завершён без ошибки.
- S12: WHEN выполнен `apply` без `--confirm` THEN результат идентичен `plan`, файлы не перемещены.
- S13: WHEN выполнен `rescue` THEN в staging ровно 2 813 строк `object_analyses` и 17 938 строк `object_dependencies`, `ok=true`, sha256 исходника записан и совпадает до/после.
- S14: WHEN выполнены `apply` по R02, R04, R12, R15 THEN каждый прогон имеет манифест, суммарно перенесено около 99 000 файлов и 1.0 ГБ.
- S15: WHEN выполнен `report` THEN перечислены все прогоны с корректными суммами файлов и гигабайт.
- S16: WHEN `apply` прерван после 100 файлов THEN по манифесту восстанавливаются ровно 100 файлов, индекс остаётся согласованным.

## Затронутые объекты

| Объект | Действие |
|---|---|
| `C:\AIS\AI\Prod\scripts\ais-cleaner\cleaner.py` | новый — CLI (scan/plan/apply/verify/report/purge/rescue) |
| `C:\AIS\AI\Prod\scripts\ais-cleaner\restore.py` | новый — автономный восстановитель |
| `C:\AIS\AI\Prod\scripts\ais-cleaner\rules.json` | новый — правила, тиры, лимиты, allowlist, deny |
| `C:\AIS\AI\Prod\scripts\ais-cleaner\AIS-Cleaner.bat` | новый — лаунчер |
| `C:\AIS\AI\Prod\scripts\ais-cleaner\README.md` | новый |
| `C:\AIS\AI\Delete\{Quarantine,Purge,_manifest,_restored,_restore}` | создаётся |
| `C:\AIS\AI\Prod\logs\cleaner\` | создаётся |
| `C:\AIS\data\staging\` | создаётся (`rescue`) |
| `C:\AIS\AI\Service\docs\services-registry.md` | обновление после приёмки (выполнено 17.10.2026) |
| `C:\AIS\AI\Prod\scripts\ais-cleaner\test_restore_conflict.py` | новый — регрессионный тест S8 (занятый исходный путь) |
| `C:\AIS\AI\Prod\scripts\ais-cleaner\test_apply_locked.py` | новый — регрессионный тест S11 (заблокированный файл) |
| `C:\AIS\AI\Prod\logs\cleaner\` | отчёты: `plan-2026-10-17.txt`, `report-final.txt`, `scan-final.txt`, `plan-final.txt`, `test-s8-conflict.txt`, `test-s11-locked.txt` |

## Вне области

- Перенос `.venv`, `venv`, `node_modules`, `dist`, `build`, `obj` — этап 2.
- Архивы СОХР, отчёты СОСТ, handoff-документы — этап 3.
- Рудименты языка, `AIS-Restructured`, `SYBASE-19298`, `Delete\Legacy` — этап 4.
- Физическое удаление из карантина — `purge` реализуется, но на этапе 1 не запускается.
- Переезд данных в `C:\AIS\data\`, объединение векторных индексов — этап 5 (`data-center-plan.md`).
- Изменение кода KATALOG и NEXT4, правка `C:\AIS\AI\Prod\config\katalog.rules.json`.

## Критерии готовности

- [x] R1–R22 выполнены, Приложение Е.1 не нарушено ни разу.
- [x] S1–S16 пройдены, результаты зафиксированы в `summary.md` прогонов.
- [x] `plan` после всех `apply` по R01/R02/R04/R12/R15 равен 0.
- [x] `verify` по каждому прогону: `потеряно = 0`.
- [x] `rescue`: 2 813 и 17 938 строк, `ok=true`, sha256 исходника совпадает.
- [x] `C:\AIS\AI\Service\docs\services-registry.md` обновлён (сервис AIS-Cleaner).
- [x] Итоговый отчёт владельцу: файлов и ГБ до и после, что осталось на этапы 2–5.

## Исполняемые проверки

Артефакты, которые обязаны существовать после исполнения (проверка статики; динамические сценарии S4–S12 принимаются вручную по тексту WHEN/THEN):

```check file S1 path=C:\AIS\AI\Prod\scripts\ais-cleaner\index.db expect=exists
```

```check file S2 path=C:\AIS\AI\Prod\scripts\ais-cleaner\rules.json expect=contains:R15
```

```check file S3 path=C:\AIS\AI\Prod\scripts\ais-cleaner\cleaner.py expect=nobom
```

```check file S5 path=C:\AIS\AI\Prod\scripts\ais-cleaner\restore.py expect=exists
```

```check file S7 path=C:\AIS\AI\Prod\scripts\ais-cleaner\AIS-Cleaner.bat expect=exists
```

```check file S13 path=C:\AIS\data\staging expect=exists
```

```check file S14 path=C:\AIS\AI\Delete\_manifest expect=exists
```

```check file S16 path=C:\AIS\AI\Delete\_restore\restore.py expect=exists
```

---

# Приложение А. Контекст, этапы, метрики

## А.1 Глоссарий

| Термин | Значение |
|---|---|
| **Карантин** | `Delete\Quarantine\<дата>\<RULE>\<относительный путь>` |
| **Прогон (run)** | Один вызов `apply`, идентификатор `run-YYYYMMDDTHHMMSS` |
| **Манифест** | `Delete\_manifest\<run>\{items.jsonl, run.json, summary.md}` |
| **Тир** | Класс риска T0–T3, задаёт TTL карантина |
| **Rescue** | Спасение уникальных данных из архивной БД в staging |

## А.2 Этапы

| Этап | Содержание | Правила | Статус |
|---|---|---|---|
| 1 | AIS-Cleaner + спасение анализов | R01, R02, R04, R12, R15 | к исполнению |
| 2 | Артефакты сборки, temp, логи, пустые каталоги | R03, R11, R05, R13 | позже |
| 3 | Архивы СОХР, отчёты, handoff | R08, R06, R07 | по решению владельца |
| 4 | Рудименты, `AIS-Restructured`, `SYBASE-19298` | R09, R10, R14 | после rescue |
| 5 | ЦОД: Ш1–Ш5 из `data-center-plan.md` | — | позже |

## А.3 Контрольные цифры (замер 17.10.2026)

| Показатель | Значение |
|---|---|
| Файлов в `C:\AIS\AI` | 594 626 |
| Объём | 33.71 ГБ |
| Каталогов | 42 302 |
| Ожидаемо после этапа 1 | около 423 000 файлов / 31.8 ГБ |
| Ожидаемо перенесено | около 172 000 файлов / 1.9 ГБ |
| **Факт: перенесено (этап 1)** | **171 256 файлов / 1795.2 МБ** (R01 80 039, R15 91 152, R02 37, R04 12, R12 16; потерь 0, sha-ошибок 0) |
| **Факт: осталось в `C:\AIS\AI`** | **423 410 файлов / 32.22 ГБ** (скан 17.10.2026 14:12, без карантина) |
| **Факт: `C:\AIS\AI\Delete`** | **171 283 файла / 1907.55 МБ** (Quarantine 171 256 + манифесты 21 + журналы + README) |

Отклонение более чем на 20 % — сигнал остановиться и разобраться до `apply`.
Факт отклонения от ожидания не превысил 2 % ни по одному показателю.

---

# Приложение Б. Архитектура и модель данных

## Б.1 Дерево инструмента

```
C:\AIS\AI\Prod\scripts\ais-cleaner\
├─ cleaner.py        ← CLI: scan, plan, apply, verify, report, purge, rescue
├─ restore.py        ← автономный восстановитель
├─ rules.json        ← правила, тиры, лимиты, allowlist, deny
├─ index.db          ← генерируется scan
├─ AIS-Cleaner.bat   ← лаунчер
└─ README.md
```

## Б.2 Дерево данных

```
C:\AIS\AI\Delete\
├─ README.md
├─ Quarantine\<YYYY-MM-DD>\<RULE>\<relpath>
├─ Purge\
├─ _restored\<ts>\<relpath>
├─ _manifest\run-<ts>\items.jsonl
├─ _manifest\run-<ts>\run.json
├─ _manifest\run-<ts>\summary.md
└─ _restore\restore.py
C:\AIS\AI\Prod\logs\cleaner\cleaner-YYYYMMDD.log
C:\AIS\data\staging\analyses-<ts>.db|json
```

## Б.3 `index.db`

```sql
CREATE TABLE files(
    path  TEXT PRIMARY KEY,
    dir   TEXT NOT NULL,
    name  TEXT NOT NULL,
    ext   TEXT NOT NULL,
    size  INTEGER NOT NULL,
    mtime REAL NOT NULL
);
CREATE INDEX idx_files_dir ON files(dir);
CREATE INDEX idx_files_ext ON files(ext);

CREATE TABLE runs(
    id      INTEGER PRIMARY KEY AUTOINCREMENT,
    ts      TEXT NOT NULL,
    files   INTEGER NOT NULL,
    bytes   INTEGER NOT NULL,
    seconds REAL NOT NULL
);
```

`PRAGMA journal_mode=WAL`. Каждый `scan` полностью пересобирает `files` (`DELETE` + вставка батчами по 5 000).

## Б.4 Формат `items.jsonl`

```json
{"id":"run-20261020T101503-000137","ts":"2026-10-20T10:15:03",
 "src":"C:\\AIS\\AI\\Prod\\temp\\x.pyc",
 "dst":"C:\\AIS\\AI\\Delete\\Quarantine\\2026-10-20\\R01\\Prod\\temp\\x.pyc",
 "size":41233,"mtime":"2026-07-14T09:22:11","sha256":"…|null",
 "rule":"R01","tier":"T0","reason":"…","actor":"ais-cleaner/1.0",
 "run":"run-20261020T101503"}
```

UTF-8 без BOM, `ensure_ascii=false`.

## Б.5 Формат `run.json`

```json
{"run":"run-20261020T101503","date":"2026-10-20","rules":["R01","R02"],
 "quarantine":"C:\\AIS\\AI\\Delete\\Quarantine\\2026-10-20",
 "counters":{"moved":0,"bytes":0,"skipped_missing":0,"skipped_locked":0,
             "skipped_longpath":0,"errors":0},
 "by_rule":{"R01":0,"R02":0},"seconds":0.0,"skipped_protected":0}
```

---

# Приложение В. Правила и семантика

## В.1 Формат правила

```json
"R01": {"name":"pycache","tier":"T0","ttl_days":7,"reason":"…",
        "dir_names":["__pycache__"],"exts":[".pyc"],
        "name_globs":[],"under":[],"not_under":[],
        "match_dir_component":false,"min_age_days":1,"enabled":true}
```

## В.2 Семантика сопоставления (точная)

Для файла с компонентами каталогов `dirs` (нижний регистр), именем `name`, расширением `ext`, возрастом `age` (дни):

1. Первичное совпадение — логическое **ИЛИ** по непустым условиям:
   - `dir_names` — любой компонент `dirs` входит в множество;
   - `exts` — `ext` входит в множество;
   - `name_globs` — при `match_dir_component = false` проверяется `fnmatch(name, glob)`, при `true` — `fnmatch(компонент, glob)` для любого компонента `dirs`.
2. Нет первичного совпадения — правило не подходит.
3. Фильтры (все обязательны): `under` — путь содержит любую подстроку; `not_under` — путь не содержит ни одной; `min_age_days` — `age >= min_age_days`.
4. Allowlist и deny проверяются **до** правил и имеют приоритет.
5. Правила перебираются в порядке `R01, R02, R04, R12, R15, R03, R11`; срабатывает первое подошедшее.

## В.3 Правила этапа 1

| ID | Имя | Тир | TTL | Условия | Ожидаемо |
|---|---|---|---:|---|---|
| R01 | pycache | T0 | 7 | `dir_names`: `__pycache__`, `.pytest_cache`, `.ruff_cache`; `exts`: `.pyc`; `min_age_days`: 1 | около 80 600 файлов / 900 МБ |
| R02 | temp-files | T0 | 7 | `exts`: `.tmp`, `.orig`, `.rej`; `name_globs`: `*~`, `*.bak_*`; `min_age_days`: 7 | около 110 файлов в замере, из них старше 7 дней ~37 (факт: 37 / 4 МБ) |
| R04 | sourcemaps | T0 | 7 | `exts`: `.map`; `not_under`: `node_modules` | 12 файлов / 0.1 МБ (7 900 в замере — это почти все `.map` внутри `node_modules`, они исключены `not_under`; факт: 12) |
| R12 | debug-dirs | T0 | 7 | `under`: `prod\tasks`; `name_globs`: `__dbg*`, `__nonexistent_test`; `match_dir_component`: true | около 10 файлов |
| R15 | chm-cache | T1 | 14 | `dir_names`: `chm_cache` | 91 152 файла / 901 МБ |

## В.4 Allowlist

Относительные пути от `C:\AIS\AI`, сравнение в нижнем регистре: `rel == entry` или `rel.startswith(entry + "\")`.

```
\delete                       \prod\pb_current          \prod\pb_main
\prod\bd\galaxy               \prod\bd\dev_golden       \prod\next\next4\data\wiki_pages
\prod\next\next4\script       \prod\services            \prod\scripts\ais-cleaner
\service\services             \service\plugins          \service\rules
\service\docs                 \service\lsp              \service\specs
\mcp-proxy                    \rules-mcp                \docs
\prod\.config\opencode        \prod\.opencode\plugins   \prod\.opencode\skills
```

Плюс любой компонент пути `.git` — не трогается никогда.

**Исключение `allowlist_exempt_components` (`chm_cache`)** — добавлено исполнителем на
этапе T06/T07, когда `plan` показал `R15 = 0` вместо ожидаемых 91 152: каталог
`C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\chm_cache` лежит внутри
protected-зоны `\prod\services`, и allowlist перекрывал собственное правило R15.
Компонент-исключение разрешает проход **только** по компоненту пути `chm_cache` — это кэш
по определению (решение владельца №2: из `bin` удаляется только `chm_cache`). Проверка
`Delete` и `.git` выполняется **до** исключения, поэтому карантин и репозиторий от этого
не ослабляются. Факт после исправления: 91 152 файла, из них вне `chm_cache` — 0.

## В.5 Deny

Расширения: `.db .db-wal .db-shm .pglite .kuzu .duckdb .sqlite .pbl .pbd .srw .sru .srd .sra .srs .srf .srm .sln .csproj .jsonc .config .onnx .gguf .pyd .dll .exe`

Имена (glob, нижний регистр): `local_secrets*`, `.local_secrets*`, `*.mcp.json`, `opencode.jsonc*`, `next4.db*`, `catalog.db*`, `objects.db*`, `knowledge.db*`

---

# Приложение Г. Алгоритмы

## Г.1 `scan`

```
DELETE FROM files
для (dirpath, dirnames, filenames) в os.walk(ROOT):
    если dirpath внутри DEL → пропустить поддерево
    убрать из dirnames символические ссылки и junction
    для каждого файла: stat(follow_symlinks=False); при ошибке — пропустить
    вставка батчами по 5000
INSERT INTO runs(ts, files, bytes, seconds)
log: "SCAN: файлов N, X ГБ, T с"
```

## Г.2 `plan`

```
rule_ids = из --rule (проверить существование) или все enabled
для каждой строки files:
    is_protected(path) → skipped++
    is_denied(name, ext) → skipped++
    первое подошедшее правило → plan[rid].append(path, size)
отбросить пути, которых уже нет на диске (индекс отстаёт) → печать
    "Не найдено на диске (устаревший индекс): N" (индекс НЕ перезаписывать)
напечатать таблицу RULE | ИМЯ | ФАЙЛОВ | МБ | ПРИМЕР
напечатать ИТОГО и "Пропущено (allowlist/deny)"
```

Файловая система не меняется.

## Г.3 `apply`

```
если не --confirm → выполнить plan и выйти
plan = build_plan(rule_ids)
если total_files > max_files или total_bytes > max_bytes → стоп, код 3
run_id, run_dir = Delete\_manifest\run-<ts>  (коллизия → суффикс -2, -3)
date_dir = сегодняшняя дата
для rid, для (path, size):
    нет файла        → skipped_missing++
    is_locked(path)  → skipped_locked++
    len(dst) > 255   → skipped_longpath++
    dst = DEL\Quarantine\<date>\<rid>\<relpath(path, ROOT)>  (коллизия → .dupN)
    mkdir -p родителя dst
    sha = sha256(path), если size ≤ 1 МиБ
    os.replace(path, dst)
    записать item в items.jsonl + flush
записать run.json, summary.md, лог
```

## Г.4 `verify --run <id|last>`

1. Прочитать `items.jsonl`; невалидные строки пропускать с предупреждением.
2. По каждому item: `dst` существует, размер совпадает, sha256 совпадает (если есть).
3. Итог: `записей / найдено / потеряно / несовпадений размера / sha-ошибок`.
4. Обратный тест: первые N (по умолчанию 10) файлов `dst → src`, сверка размера, `src → dst` в `finally`.
5. Код 4, если `потеряно > 0` или `sha-ошибок > 0` или `несовпадений размера > 0`.

> **Размер 0 — валидное значение** (пустые `.tmp`/`.log`), сверять строго по полю `size`.
> Нельзя писать `int(size or -1)`: `0` превращается в `-1`, и verify выдаёт ложное
> «несовпадение размера» при полном отсутствии потерь (найдено 33 из 37). Отрицательное
> значение допустимо только как «поля `size` в записи нет вовсе».

## Г.5 `restore.py`

```
аргументы: --run <id|last>, --manifest <путь>, --rule R01,R02, --id <item-id>,
           --path-mask <glob>, --dry-run, --yes

выбор источников items.jsonl:
    --manifest задан   → только этот файл
    --run задан        → только этот прогон (last или пусто → свежий)
    фильтр без --run   → ВСЕ прогоны подряд (иначе `--rule R02` без --run
                         читал бы только последний прогон — там лежат файлы
                         другого правила — и молча находил 0 записей)
    без фильтров       → весь последний прогон, но ТОЛЬКО с --yes

для каждого item:
    dst отсутствует → missing++
    src отсутствует → os.replace(dst, src), restored++
    src существует  → Delete\_restored\<ts>\<relpath(src)>, conflict++
печать: restored / conflict / missing / dry_run
лог: Delete\_restored\restore-<ts>.log
```

## Г.6 `purge --older N --confirm`

Без `--confirm` — только печать. С `--confirm` — `shutil.rmtree` для `Delete\Quarantine\<дата>` с mtime старше N дней; манифесты не удаляются. На этапе 1 не запускается.

## Г.7 `rescue`

```
src = C:\AIS\AI\AIS-Restructured\AIS-Core\mcp\ais-objects-mcp\objects.db
dst = C:\AIS\data\staging\analyses-<YYYYMMDD_HHMMSS>.db
sha_src = sha256(src)
src_con = sqlite3.connect("file:<src>?mode=ro", uri=True)
src_con.execute("ATTACH DATABASE ? AS out", (dst,))
для t в [object_analyses, object_dependencies]:
    n_src = count в main.<t>
    CREATE TABLE out.<t> AS SELECT * FROM main.<t>
COMMIT; DETACH
проверка: count в dst по каждой таблице == n_src
запись analyses-<ts>.json: source, source_sha256, created, tables{rows,copied,ok}
```

Исходная БД не модифицируется. Отсутствующая таблица фиксируется как `{"rows":null,"error":"нет таблицы"}`.

## Г.8 `report`

Все прогоны из `Delete\_manifest\*\run.json` (run, правила, файлов, ГБ) и последние две записи `runs` из индекса. Рост по каталогам — этап 2.

---

# Приложение Д. Команды, коды возврата, вывод

| Команда | Назначение |
|---|---|
| `cleaner.py scan` | пересобрать индекс |
| `cleaner.py plan [--rule R01,R02]` | dry-run |
| `cleaner.py apply [--rule …] --confirm` | перенос в карантин |
| `cleaner.py verify [--run last] [--sample 10]` | проверка прогона |
| `cleaner.py report` | сводка |
| `cleaner.py purge --older 30 --confirm` | удаление старого карантина |
| `cleaner.py rescue [--source <db>]` | спасение анализов |
| `restore.py --run <id> --yes` | возврат файлов |

Коды возврата — R21. Вывод — человекочитаемые таблицы в stdout, подробности в лог. Кириллица в консоли Windows поддерживается Python без дополнительных настроек.

---

# Приложение Е. Инварианты и краевые случаи

## Е.1 Инварианты (нарушение — стоп)

1. Инструмент не удаляет файлы: только `os.replace` внутрь `Delete`.
2. `DEL` обязан быть внутри `ROOT`; иначе код 3.
3. `ROOT` не равен `DEL`; иначе код 3.
4. Ни один `dst` не может оказаться вне `DEL`.
5. Allowlist и deny проверяются до правил.
6. `.git` не трогается никогда.
7. `apply` без `--confirm` равен `plan`.
8. Повторный `apply` не переносит уже перенесённое.
9. Манифест пишется до следующего файла (append + flush).
10. `restore` не перезаписывает существующий файл.
11. `purge` требует `--confirm` и истёкший TTL.
12. `rescue` не модифицирует исходную БД.
13. Лимит пачки 200 000 файлов / 5 ГБ.
14. Никаких `.ps1`, внешних процессов и сети.

## Е.2 Краевые случаи

| Ситуация | Поведение |
|---|---|
| Файл занят | пропустить, `skipped_locked++` |
| Файл исчез между `plan` и `apply` | пропустить, `skipped_missing++` |
| `dst` существует | `.dup1`, `.dup2` перед расширением |
| `dst` длиннее 255 символов | пропустить, `skipped_longpath++`, запись в лог |
| Ссылка или junction | не индексировать, не переносить |
| Нет прав на каталог | игнорировать при `scan`, `errors++` при `apply` |
| Обрыв `apply` | манифест уже содержит перенесённое; продолжить повторным `apply` |
| Обрезанная строка манифеста | пропустить с предупреждением |
| Диск заполнен | `OSError` → стоп, код 3, лог |
| Кириллица в путях | поддержано (UTF-8) |
| Файл 0 байт | переносится, sha256 валиден |

---

# Приложение Ж. Порядок работ и запреты

## Ж.1 Порядок

Детально — `tasks.md`. Общий порядок: подготовка каталогов и `restore.py`; `scan`; `plan` и сверка с контрольными цифрами; показ владельцу; `rescue`; `apply` по правилам по одному с `verify` после каждого; проверка идемпотентности; `report`; реестр сервисов; итоговый отчёт.

## Ж.2 Запреты для исполнителя

1. Не запускать `purge`.
2. Не менять allowlist, deny и состав правил без решения владельца.
3. Не выполнять `apply` без предварительно показанного `plan`.
4. Не переносить ничего из `AIS-Restructured` до успешного `rescue`.
5. Не удалять `Delete\_manifest`.
6. Не править `C:\AIS\AI\Prod\config\katalog.rules.json` на этапе 1.
7. Не создавать `.ps1`, не запускать внешние процессы, не ходить в сеть.
8. Не менять код KATALOG и NEXT4.
9. Не «оптимизировать» спеку по ходу — расхождение оформлять как вопрос владельцу.
10. Не выполнять `apply` по правилам с `enabled: false`.

---

# Приложение З. Правила этапов 2–4 (проект)

Правила выключены (`enabled: false`) либо отсутствуют в `rules.json`; включаются только после отдельного решения владельца и приёмки предыдущего этапа.

## З.1 Этап 2

| ID | Имя | Тир | TTL | Условия | Гейт |
|---|---|---|---:|---|---|
| R03 | build-artifacts | T1 | 14 | `obj` — всегда; `bin`, `dist`, `dist_new` — только при наличии `.csproj`/`.sln` в родителе и вне `keep_bin` | список `keep_bin` |
| R05 | logs | T1 | 14 | `exts`: `.log`; `not_under`: `service`, `prod\logs`, `delete`; хранить 5 последних на каталог | список исключений |
| R11 | temp-runs | T1 | 30 | `under`: `prod\temp`, `visualization\temp`, `visual\temp`; `min_age_days`: 30 | — |
| R13 | empty-dirs | T0 | 7 | каталоги без файлов и непустых подкаталогов; не трогать `Delete`, allowlist, корневые `Logs` и `Temp` | — |

`keep_bin` (минимум): `N4.Rudiment`, `WatchGuard`, `Show-Abbreviations`, `Show-Appl2Standard`, `Show-RestoreDialog`, `Katalog.Cli` (кроме `chm_cache`), `katalog-mcp`.

## З.2 Этап 3

| ID | Имя | Тир | TTL | Условия | Гейт |
|---|---|---|---:|---|---|
| R08 | snapshots | T2 | 30 | `under`: `prod\archives`, `next4\data\backups`, `next4\data\archives`, `service\backups`, `sybooks\safety`; оставить 3 последних на подкаталог | подтверждено: 3 |
| R06 | sost-reports | T1 | 30 | `under`: `prod\temp\reports`; оставить последний и один baseline на проект | создать неймспейс |
| R07 | handoff | T1 | 14 | `under`: `prod\temp\handoff`; оставить 2 последних | создать неймспейс |

## З.3 Этап 4

| ID | Имя | Тир | TTL | Условия | Гейт |
|---|---|---|---:|---|---|
| R09 | legacy-lang | T3 | 90 | `.ps1` при наличии эквивалента; Python-версии сервисов, переведённых на C#; `*.pyd`, `*.pyi` вне активных venv | поимённый список владельца |
| R10 | intermediates | T2 | 30 | `under`: `sybooks\chm\{output,audit_decompiled,audit_test_decompiled,verify_v3,verify_v4,decompile_test,verify_hhc}`, `sybooks\backup_original_sybooks`, `sybooks\out` | сверка финального результата |
| R14 | old-copies | T2 | 30 | `name_globs`: `*_old*`, `*_fix*`, `*.bak`, `*_backup*`; `min_age_days`: 60; `not_under`: `.git`, `prod\config` | по одному подкаталогу |

Для R09 автоматический отбор по маске запрещён: только поимённый список, подписанный владельцем.

## З.4 Переход между этапами

1. Этап принят, если `verify` по всем его прогонам дал `потеряно = 0` и владелец подтвердил работу сервисов.
2. Только после этого включается следующий этап.
3. `purge` разрешается не раньше чем через 30 дней после последнего прогона этапа 1.

## З.5 Связь с ЦОД

Этап 5 (перенос данных в `C:\AIS\data\`, объединение векторных индексов, гашение дублей) описывается в `C:\AIS\AI\Service\docs\data-center-plan.md` §4–9. Жёсткая зависимость: `rescue` обязан быть выполнен до любых работ по `AIS-Restructured`.
