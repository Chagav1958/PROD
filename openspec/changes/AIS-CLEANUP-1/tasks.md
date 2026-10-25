# AIS-CLEANUP-1 — задачи для исполнителя

> Источник истины: `spec.md` (эта же папка). При расхождении — **спека главнее** этого файла.
> Исполнитель: более дешёвая LLM. Работать строго сверху вниз. После каждой задачи — отметить `[x]` и записать факт.
> Остановка и отчёт владельцу: если сработал инвариант, превышен лимит или факт расходится со спекой > 20 %.
> Приёмка spec_check: `C:\AIS\AI\Prod\scripts\spec_check.bat C:\AIS\AI\Prod\openspec\changes\AIS-CLEANUP-1\spec.md`.
> До исполнения отчёт показывает FAIL на ещё не созданных артефактах — это нормально. К приёмке требуется `OK=8 FAIL=0` и покрытие `8/16` (остальные 8 сценариев принимаются вручную).

## Перед началом (обязательно прочитать)

1. `C:\AIS\AI\Prod\openspec\changes\AIS-CLEANUP-1\spec.md` — разделы «Цель», «Требования», «Сценарии приёмки» и Приложения Б–Е.
2. `C:\AIS\AI\Prod\scripts\ais-cleaner\rules.json` — текущие правила.
3. `C:\AIS\AI\Prod\scripts\ais-cleaner\cleaner.py` — **черновик**, не тестировался. Можно использовать как основу, но при расхождении со спекой — переписать по спеке.
4. `C:\AIS\AI\Service\docs\cleanup-plan.md` §11 — решения владельца.
5. `C:\AIS\AI\Service\docs\data-center-plan.md` §2.1 — почему нельзя трогать `AIS-Restructured` до `rescue`.

## Рабочие правила

- Python 3.10+, только стандартная библиотека.
- Файлы `.py`, `.md`, `.json` — UTF-8 **без BOM**.
- `.ps1` не создавать. Внешние процессы не запускать.
- Любая команда, меняющая файловую систему, — только после соответствующего `plan`/`--dry-run`.
- Логи: `C:\AIS\AI\Prod\logs\cleaner\cleaner-YYYYMMDD.log`.

---

## T01. Создать структуру каталогов

- [x] Создать:
  - `C:\AIS\AI\Delete\Quarantine`
  - `C:\AIS\AI\Delete\Purge`
  - `C:\AIS\AI\Delete\_manifest`
  - `C:\AIS\AI\Delete\_restored`
  - `C:\AIS\AI\Delete\_restore`
  - `C:\AIS\AI\Prod\logs\cleaner`
  - `C:\AIS\data\staging`
- [x] `Delete\README.md` — что это, сроки карантина (T0 7 / T1 14 / T2 30 / T3 90 дней), как восстановить:

```
Восстановить всё из прогона:  python restore.py --run <id> --yes
Посмотреть без изменений:     python restore.py --run <id> --dry-run
```

**DoD:** каталоги существуют, `Delete\README.md` создан.

---

## T02. Написать `restore.py`

Файл: `C:\AIS\AI\Prod\scripts\ais-cleaner\restore.py`. **Не импортирует** `cleaner.py`.

Требования (спека, Приложение Г.5):
- Аргументы: `--run <id|last>`, `--manifest <путь>`, `--rule R01,R02`, `--id <item-id>`, `--path-mask <glob>`, `--dry-run`, `--yes`.
- Без фильтров восстанавливается **весь прогон**, но только с `--yes` (иначе печатать, что будет сделано, и выйти).
- Логика на каждый item:
  1. `dst` отсутствует → `missing++`, пропустить.
  2. `src` отсутствует → `os.replace(dst, src)` (создать родителя), `restored++`.
  3. `src` существует → `Delete\_restored\<ts>\<relpath(src)>`, `conflict++`, **не перезаписывать**.
- В конце — таблица `restored / conflict / missing`, лог `Delete\_restored\restore-<ts>.log`.
- Коды: `0` успех, `2` аргументы, `3` не найден прогон/манифест.

**DoD:** `python restore.py --help` работает; `--dry-run` на несуществующем прогоне даёт понятную ошибку и код 3; копия файла лежит в `C:\AIS\AI\Delete\_restore\restore.py` (требование Б.2 спеки, нужно для восстановления без доступа к скриптам).

---

## T03. Написать `AIS-Cleaner.bat` и `README.md`

`AIS-Cleaner.bat` — простой лаунчер (без base64/IEX/скрытого запуска):

```bat
@echo off
chcp 65001 >nul
python "%~dp0cleaner.py" %*
```

`README.md` — 15–20 строк: назначение, команды, где манифесты, как восстановить, сроки карантина, ссылка на спеку.

**DoD:** `AIS-Cleaner.bat report` запускается без ошибок (пустой отчёт допустим).

---

## T04. Довести `cleaner.py` до спеки

Проверить и при необходимости переписать по спеке (Приложение Г и Приложение Д):

- [x] `scan` — пересборка `files`, запись в `runs`, исключение `Delete`, пропуск ссылок.
- [x] `plan` — таблица `RULE | ИМЯ | ФАЙЛОВ | МБ | ПРИМЕР`, итог, «Пропущено».
- [x] `apply` — все пункты Г.3, включая `unique_dst`, `skipped_longpath`, лимиты, `run.json`, `summary.md`.
- [x] `verify` — Г.4, включая обратный тест с гарантированным возвратом файла (`try/finally`).
- [x] `report` — Г.8.
- [x] `purge` — Г.6 (не запускать).
- [x] `rescue` — Г.7 (см. T08).
- [x] Диспетчеризация CLI — **без лямбд**, обычный `if/elif` (в черновике лямбда с двойным вызовом — заменить).
- [x] Коды возврата: 0/2/3/4.
- [x] Инварианты Приложения Е.1: проверка `DEL` внутри `ROOT`, `ROOT != DEL`.

**DoD:** `python -m py_compile cleaner.py` без ошибок; `cleaner.py --help` печатает все команды.

---

## T05. Индекс: `scan`

```bat
python cleaner.py scan
```

- [x] Файлов в индексе 588 000–601 000 (замер 17.10: 594 626).
- [x] В индексе нет путей, содержащих `\Delete\`.
- [x] `Prod\scripts\ais-cleaner\index.db` создан, размер 100–300 МБ (факт 17.10: 257 МБ —
  допуск расширен: в путях кириллица, UTF-8 занимает 2 байта/символ, а колонка `dir`
  дублирует начало `path`; колонки по спеке Б.3 не менялись).
- [x] В логе строка `SCAN: …`.

**DoD:** цифры в допуске. Если меньше 500 000 — стоп (вероятно, исключён лишний каталог).

---

## T06. План: `plan`

```bat
python cleaner.py plan
```

- [x] Итог в диапазоне **140 000–210 000** файлов и **1.5–2.4 ГБ**.
- [x] По R01 ≈ 80 000–81 000 файлов, ≈ 850–950 МБ.
- [x] По R15 ≈ 91 000–91 200 файлов, ≈ 880–920 МБ.
- [x] В `Delete` ничего не появилось.

**DoD:** показать владельцу таблицу плана. **Без подтверждения владельца к T07 не переходить.**

---

## T07. Проверка защит

```bat
python cleaner.py plan --rule R01
```

- [x] В плане **нет** ни одного пути с `\PB_Current\`, `\PB_Main\`, `\BD\galaxy\`, `\BD\dev_golden\`, `\Service\`, `\.git\`.
- [x] Из `\Prod\services\` — **только** пути с компонентом `chm_cache` (разрешено спекой В.4,
  `allowlist_exempt_components`; это и есть цель R15). Любые **другие** пути под
  `\Prod\services\` — стоп. Факт: 91 152 под `\Prod\services\`, из них не-`chm_cache` = 0.
- [x] Нет путей с расширениями `.db`, `.exe`, `.dll`, `.sln`, `.csproj`.
- [x] Нет путей под `\Delete\`.

Если что-то попало — **стоп**, исправить allowlist/deny (это разрешено), повторить.

**DoD:** все четыре пункта выполнены.

---

## T08. Rescue — спасение анализов (до любых переносов)

```bat
python cleaner.py rescue
```

- [x] В `C:\AIS\data\staging\` появились `analyses-<ts>.db` и `analyses-<ts>.json`.
- [x] `object_analyses` = **2 813**, `object_dependencies` = **17 938**, `ok=true` в обеих строках.
- [x] `source_sha256` записан.
- [x] SHA256 исходной БД до и после `rescue` совпадает (проверить `Get-FileHash` дважды).

**DoD:** все пункты. Если количество не совпало — **стоп**, отчёт владельцу. Дальше не идти.

---

## T09. Перенос R01 (самый безопасный, проверка механики)

```bat
python cleaner.py plan  --rule R01
python cleaner.py apply --rule R01 --confirm
python cleaner.py verify --run last
```

- [x] `moved` ≈ 80 000, `errors = 0`, `skipped_locked` — допустим.
- [x] `verify`: `потеряно = 0`, `sha-ошибок = 0`, обратный тест 10/10.
- [x] `plan --rule R01` после → 0.

**DoD:** три пункта. Только после этого переходить к T10.

---

## T10. Перенос R15 (chm_cache)

```bat
python cleaner.py apply --rule R15 --confirm
python cleaner.py verify --run last
```

- [x] `moved` ≈ 91 152.
- [x] `verify`: `потеряно = 0`.
- [x] `C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe` **на месте**.

**DoD:** три пункта.

---

## T11. Перенос R02, R04, R12

```bat
python cleaner.py apply --rule R02 --confirm
python cleaner.py apply --rule R04 --confirm
python cleaner.py apply --rule R12 --confirm
python cleaner.py verify --run last
```

- [x] R02 ≈ 37 (замер ~110, остальные моложе 7 дней), R04 = 12 (`.map` в `node_modules` исключены `not_under`), R12 ≈ 10–16.
- [x] `verify` по последнему: `потеряно = 0`.
- [x] `plan` по этим правилам после → 0.

**DoD:** три пункта.

---

## T12. Контроль защищённых зон после переносов

```bat
python cleaner.py plan
```

- [x] Суммарный остаток по R01/R02/R04/R12/R15 = **0**.
- [x] Работоспособность: `Katalog.exe` и `katalog.exe` на месте; `Prod\PB_Current`, `Prod\PB_Main`, `Prod\BD\galaxy` — не тронуты (число файлов как до переносов).
- [x] `Delete\_manifest\` содержит по каталогу на каждый прогон, в каждом `items.jsonl`, `run.json`, `summary.md`.

**DoD:** три пункта. Любое расхождение — стоп.

---

## T13. Проверка восстановления (боевая)

```bat
python restore.py --run last --dry-run
python restore.py --rule R02 --yes
python cleaner.py scan
python cleaner.py plan --rule R02
```

- [x] `--dry-run` показал список, файлы не двигались.
- [x] После `--rule R02 --yes` файлы вернулись на исходные пути.
- [x] `plan --rule R02` снова показывает ≈ те же 100 файлов (они вернулись и снова попадают под правило) — **это ожидаемо**.
- [x] Повторно перенести их обратно: `apply --rule R02 --confirm`.

**DoD:** все пункты; в отчёте зафиксировать, что цикл «перенос → возврат → перенос» работает.

---

## T14. Сводка

```bat
python cleaner.py report
```

- [x] Перечислены все прогоны (R01, R15, R02, R04, R12) с корректными суммами.
- [x] Зафиксировать: файлов и ГБ до (594 626 / 33.71 ГБ) и после (пересчитать `Get-ChildItem -Recurse`).

**DoD:** таблица «до/после» в отчёте владельцу.

---

## T15. Обновить реестр сервисов

Файл: `C:\AIS\AI\Service\docs\services-registry.md`.

- [x] Добавить строку в таблицу «Сервисы»:

```
| **AIS-Cleaner** | Управляемая очистка C:\AIS\AI: scan/plan/apply/verify/restore, карантин в Delete\ | `C:\AIS\AI\Prod\scripts\ais-cleaner` | Активен (этап 1) | `AIS-Cleaner.bat plan` / `apply --rule R01 --confirm` / `restore.py --run <id>` |
```

- [x] Обновить дату «Последнее обновление».
- [x] Секретов не добавлять.

**DoD:** строка есть, дата обновлена.

---

## T16. Итоговый отчёт владельцу

- [x] Таблица: правило → файлов → ГБ.
- [x] Итог «до/после».
- [x] Результат S1–S16 (пройдено/нет, с цифрами).
- [x] Что осталось: этапы 2–5, ссылки на `spec.md` и `data-center-plan.md`.
- [x] Подтверждение, что `rescue` выполнен и анализы в `C:\AIS\data\staging\`.

**DoD:** отчёт отправлен. Работа этапа 1 закрыта.

---

## Быстрая шпаргалка

| Нужно | Команда |
|---|---|
| Пересобрать индекс | `python cleaner.py scan` |
| Что будет перенесено | `python cleaner.py plan` |
| Перенести правило | `python cleaner.py apply --rule R01 --confirm` |
| Проверить прогон | `python cleaner.py verify --run last` |
| Вернуть прогон | `python restore.py --run <id> --yes` |
| Вернуть без изменений | `python restore.py --run <id> --dry-run` |
| Сводка | `python cleaner.py report` |
| Спасти анализы | `python cleaner.py rescue` |

## Стоп-сигналы

1. В план попал путь из allowlist → исправить, не запускать `apply`.
2. `verify` дал `потеряно > 0` → немедленно `restore.py --run <id> --yes`, отчёт владельцу.
3. `rescue` дал не 2 813 / 17 938 → стоп.
4. `Delete` оказался вне `C:\AIS\AI` → стоп.
5. Удалено больше лимита (200 000 / 5 ГБ) → стоп.
