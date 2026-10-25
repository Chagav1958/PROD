# Сервис DEBUG — рантайм-трассировка PowerBuilder без MessageBox

> **Статус: Принято (02.10.2026).** Проверки: `selftest.py` 21/21 OK;
> `e2e_roundtrip.py` 14/14 OK (install→restore→install→uninstall, файлы побайтно
> восстановлены); `test_plan.py` 10/10 OK (gatecheck/add/uninstall на изолированной
> копии объекта); `spec_check.bat` — OK=2 FAIL=0 (exit 0); `start/stop` и глобальный
> замок проверены вручную. S1/S3/S4/S5 подтверждены сквозным/ручным тестом.

## Цель

Заменить неудобную методику «ручных маркеров MessageBox» при разборе сложных дефектов
(когда сообщение формирует объект-предок для большого числа объектов) на штатную
трассировку PowerBuilder через существующий сервис `uf_log` → `w_log_trace`.
Сервис DEBUG автоматизирует: установку тестового обработчика `systemerror`, гарантию
даты-времени в каждой записи журнала, фиксацию времени получения сообщения об ошибке,
разбор экспорта `w_log_trace` и локализацию ошибки между маркерами, а также полное
снятие разметки.

**Название:** DEBUG. **Расположение:** `C:\AIS\AI\Prod\services\DEBUG\`.
**Технология:** Python 3 (CLI) + скилл OpenCode `debug-skill`. **Запуск:** команда `DEBUG`.
**Прецедент:** знание `ais-catalog` id=258 (SYBASE-19922, DIAG-G) — тот же механизм
`PopulateError(65522,'…'); SignalError(); uf_log()`, но без автоматизации и без
тестового `systemerror`.

## Термины и соглашения (Convention)

- **Маркер** — строка PowerScript, вставляемая в подозрительное место:
  `/*Test AI*/ PopulateError( 65522, '[D<nn>] <текст>'); SignalError(); uf_log()`
  - `/*Test AI*/` — единый тег разметки (по нему сервис снимает маркеры);
  - `[D<nn>]` — уникальный номер точки (например `[D07]`), начало текста сообщения;
    по нему `analyze` отличает маркеры DEBUG от прочих вызовов `uf_log`;
  - `<текст>` — значения контролируемых переменных, склеенные оператором `+`.
- **Тестовый `systemerror`** — обработчик в application `golden` (библиотека `golden_start`),
  который отсекает маркеры от `pfc_systemerror`:
  `if IsValid(gnv_app) and error.number <> -14 then gnv_app.event pfc_systemerror()`.
- **`SignalError()`** даёт `error.number = -14`; `pfc_systemerror`
  (`C:\AIS\AI\Prod\PB_Current\pfcapsrv\pfc_n_cst_appmanager.sru`, стр.215–277) в конце
  вызывает `this.event pfc_exit()`, т.е. без отсечения каждый маркер закрывал бы АИС.
  Реальные ошибки (иной номер) по-прежнему уходят в `pfc_systemerror`.

## Требования

- **R1. Тестовый `systemerror` (install/restore).** `DEBUG install` ДОЛЖНА заменить в
  `C:\AIS\AI\Prod\PB_Current\golden_start\golden.sra` строку
  `event systemerror;if IsValid(gnv_app) then gnv_app.event pfc_systemerror()`
  на тестовый вариант из двух строк (см. «Термины»); `DEBUG restore` ДОЛЖНА вернуть
  исходную строку. Оригинал сохраняется в `services\DEBUG\state\` вместе с SHA256.
- **R2. Полная дата-время в журнале (install/restore).** `DEBUG install` ДОЛЖНА в
  `C:\AIS\AI\Prod\PB_Current\_dwdebugger\d_log_trace.srd` установить формат колонки `dt`
  `yyyy-mm-dd hh:mm:ss:fff` (вместо `hh:mm:ss:fff`) и включить дату в вычисляемое поле
  `s_filter`; `DEBUG restore` возвращает исходный файл. Дата-время обязательна для каждой
  записи, т.к. сопоставление с временем ошибки должно работать в многодневном тесте.
- **R3. Фиксация времени ошибки.** `DEBUG mark-error --text "<сообщение>" [--task <ключ>]`
  ДОЛЖНА записать в журнал сессии (`services\DEBUG\state\sessions\<id>.jsonl`) дату-время
  (ISO-8601 локальное и UTC, эпоха мс), текст сообщения, ключ задачи и узел; команда
  возвращает `session_id` и зафиксированное время.
- **R4. Разбор экспорта и локализация.** `DEBUG analyze --file <экспорт> [--session <id>]
  [--format auto]` ДОЛЖНА разобрать экспорт `w_log_trace` (форматы: Text/CSV, HTMLTable,
  Excel8 `.xls`; авто-определение по расширению/содержимому), извлечь для каждой записи
  поля «дата-время, сообщение, объект, строка, функция/событие, окно/меню», выделить
  маркеры по тегу `[D<nn>]` и по времени ошибки определить: последний маркер ДО и первый
  маркер ПОСЛЕ; сформировать отчёт (`.md`) с вердиктом (между маркерами X и Y; либо
  «обрыв после X» — баг сразу после маркера/в вызываемом коде).
- **R5. Снятие разметки.** `DEBUG uninstall [--root <каталог>…]` ДОЛЖНА удалить все
  строки/фрагменты с тегом `/*Test AI*/` во всех `*.sr*` под заданными корнями
  (по умолчанию `PB_Current`), восстановить `golden.sra` и `d_log_trace` из бэкапа (R1, R2),
  проверить отсутствие остатков (0 вхождений) и совпадение SHA256 восстановленных файлов
  с оригиналами; работать аварийно-безопасно (R6).
- **R6. Целостность и безопасность операций.** Все правки файлов — через запись во
  временный файл + атомарная замена; перед изменением снимается бэкап; удаление/правка
  только по точным путям внутри известных корней (никаких `rmtree`/удаления по маске
  имени); список изменяемых файлов печатается до операции; после операции — проверка
  (verify-after-write, 3 попытки).
- **R7. Кодировки.** При правке `*.sr*` сохраняется исходная кодировка файла
  (для `golden.sra` и `d_log_trace.srd` — UTF-8 с BOM; определяется по первым 3 байтам
  `EF BB BF`). Кодировка не меняется вслепую.
- **R8. Идемпотентность и трассируемость.** Повторный `install` при уже установленном
  тестовом обработчике не должен дублировать строки; все действия сервиса пишутся в
  `services\DEBUG\state\debug.log` (JSONL, дата-время, команда, файлы, результат).
- **R9. Скилл.** Создать скилл `C:\AIS\AI\Prod\.opencode\skills\debug-skill\SKILL.md`,
  описывающий порядок: выбрать точки → вставить маркеры с тегом `[D<nn>]` → собрать и
  импортировать → зафиксировать время ошибки → выгрузить журнал → разобрать → снять
  разметку. Маркеры в PowerScript вставляет AI (по правилам PB), сервис их только снимает.

- **R10. Привязка сессии к задаче и глобальный замок.** `DEBUG start [--task <ключ>]`
  ДОЛЖНА определить сессию по `OPENCODE_SESSION_ID` и задачу (по `--task`, привязке или
  заголовку сессии из БД OpenCode, только `SELECT`), записать
  `state\bindings\<session-id>.json` и глобальный замок `state\active.json`.
  `DEBUG stop` снимает привязку и замок. Пока замок держит одна задача, `start` для
  другой ДОЛЖНА отказать (кроме `--force`): `PB_Current` и трассированный `golden.exe`
  общие — одновременно трассируется одна задача.
- **R11. По-задачное состояние.** Сессии фиксации ошибок, отчёты `analyze`, манифест
  маркеров и бэкапы подмаркерных файлов ДОЛЖНЫ храниться по-задачно:
  `state\tasks\<KEY>\{sessions,reports,backup_markers,markers.json}`.
- **R12. План маркеров (сервис вставляет).** `DEBUG gatecheck --plan <json>` ДОЛЖНА
  провалидировать план без вставки, `DEBUG add --plan <json>` — вставить маркеры по
  плану. Формат: `insertions[]` с полями `file`|`object`, `container`, `anchor`,
  `position`(`before`/`after`), `id`(`D<nn>`), `text`. Гейты: уникальность `id`,
  одна строка (без `\n`), отсутствие `{}` и `&`, парность `'`, единственность `anchor`,
  существование файла, CTOR-GATE (запрет constructor/destructor). Манифест —
  `state\tasks\<KEY>\markers.json`.
- **R13. Два режима работы LLM.** LLM ДОЛЖНА иметь обе возможности: (A) вставлять
  маркеры сама штатным редактором; (B) отдавать сервису JSON-план. В обоих случаях
  тег `/*Test AI*/` и `[D<nn>]` обязательны, снятие — `DEBUG uninstall`.

## Сценарии приёмки

- **S1: WHEN** выполнена `DEBUG install`, **THEN** в `golden.sra` присутствует тестовая
  строка `if IsValid(gnv_app) and error.number <> -14 then gnv_app.event pfc_systemerror()`,
  оригинал сохранён в бэкап; повторный `install` не дублирует строку.
- **S2: WHEN** выполнена `DEBUG restore`, **THEN** `golden.sra` побайтно (SHA256) совпадает
  с оригиналом, тестовая строка отсутствует.
- **S3: WHEN** выполнена `DEBUG install`, **THEN** в `d_log_trace.srd` формат колонки `dt`
  содержит дату (`yyyy-mm-dd hh:mm:ss:fff`), а `s_filter` включает дату.
- **S4: WHEN** выполнена `DEBUG mark-error --text "..."`, **THEN** создан файл сессии с
  записью, содержащей дату-время и текст; команда вернула `session_id` и время.
- **S5: WHEN** выполнена `DEBUG analyze` с тестовым экспортом, где между маркерами `[D1]`
  и `[D2]` зафиксирована ошибка, **THEN** отчёт содержит вердикт с маркерами `D1` и `D2`.
- **S6: WHEN** выполнена `DEBUG uninstall`, **THEN** в `PB_Current` 0 вхождений `/*Test AI*/`,
  `golden.sra` и `d_log_trace.srd` восстановлены и совпадают с оригиналами.
- **S7: WHEN** выполнена `DEBUG start --task A`, **THEN** сессия привязана к A и замок занят;
  `DEBUG start --task B` отказывает (код 1), пока не выполнен `DEBUG stop`.
- **S8: WHEN** выполнен `DEBUG gatecheck` с валидным планом, **THEN** OK, FAIL=0 (код 0);
  с планом, где маркер в constructor или непарная кавычка, **THEN** FAIL (код 1) и вставка
  при `add` не выполняется.
- **S9: WHEN** выполнен `DEBUG add --plan` (валидный), **THEN** в объект вставлены строки
  `/*Test AI*/ PopulateError( 65522, '[D<nn>] …'); SignalError(); uf_log()`; последующий
  `DEBUG uninstall` возвращает объект побайтно к исходному.

## Затронутые объекты

| Категория | Объект | Путь | Тип изменения |
|-----------|--------|------|---------------|
| PB (application) | `golden` (`golden.sra`) | `C:\AIS\AI\Prod\PB_Current\golden_start\golden.sra` | `DEBUG install/restore`: правка `event systemerror` |
| PB (DataWindow) | `d_log_trace` (`d_log_trace.srd`) | `C:\AIS\AI\Prod\PB_Current\_dwdebugger\d_log_trace.srd` | `DEBUG install/restore`: полная дата-время в колонке `dt` и `s_filter` |
| Сервис | DEBUG (Python CLI) | `C:\AIS\AI\Prod\services\DEBUG\` | Создание: `debug.py`, лаунчер `debug.bat`, `state\`, тесты |
| Документация | README сервиса | `C:\AIS\AI\Prod\services\DEBUG\README.md` (+`.html`,+`.pdf`) | Создание |
| Документация | Описание сервиса | `C:\AIS\AI\Prod\docs\services\debug.md` (+`.html`,+`.pdf`) | Создание |
| Скилл | `debug-skill` | `C:\AIS\AI\Prod\.opencode\skills\debug-skill\SKILL.md` | Создание |
| Спека | этот файл | `C:\AIS\AI\Prod\openspec\changes\DEBUG\spec.md` | Создание |
| MCP | Знания `ais-catalog` | — | Сохранить сводное знание о сервисе DEBUG |

## Вне области (Out of Scope)

- Автоматическая генерация и вставка маркеров в PowerScript — вставляет AI по правилам
  PB; сервис только устанавливает `systemerror`/формат журнала, фиксирует время, разбирает
  журнал и снимает разметку.
- Изменение самого механизма `uf_log`/`w_log_trace`/`d_log_trace`, кроме формата даты (R2).
- Компиляция, сборка ПБ-объектов и импорт в PB IDE (существующий процесс СБОРКА/TASK).
- Разбор форматов PSReport и PDF (при необходимости — вручную).
- Изменение справочников/таблиц БД.

## Критерии готовности

- [ ] `DEBUG install` устанавливает тестовый `systemerror` (R1) и полную дату-время (R2),
      создавая бэкапы оригиналов.
- [ ] `DEBUG restore` возвращает `golden.sra` и `d_log_trace.srd` побайтно к оригиналам.
- [ ] `DEBUG mark-error` фиксирует время и текст ошибки (R3).
- [ ] `DEBUG analyze` по тестовому экспорту выдаёт вердикт с маркерами до/после (R4, S5).
- [ ] `DEBUG uninstall` даёт 0 вхождений `/*Test AI*/` и совпадение с оригиналами (R5, S6).
- [ ] Кодировки сохранены (R7); действия журналируются (R8); скилл создан (R9).
- [ ] Спек-чек `C:\AIS\AI\Prod\scripts\spec_check.bat C:\AIS\AI\Prod\openspec\changes\DEBUG\spec.md`
      завершается кодом 0 (после реализации).

## Исполняемые проверки (manual)

> Сценарии install (S1, S3) и mark-error/analyze (S4, S5) по своей природе оставляют
> систему в изменённом состоянии, поэтому в `spec_check` (устойчивое состояние) вынесены
> только проверки восстановленного состояния (S2, S6). Полный цикл install→restore→
> install→uninstall и analyze проверяются сквозным тестом сервиса (exit 0):
> `python C:\AIS\AI\Prod\services\DEBUG\tests\e2e_roundtrip.py`
> (ожидается `ИТОГ: расхождений = 0`); модульные проверки:
> `python C:\AIS\AI\Prod\services\DEBUG\tests\selftest.py`.

- **S1 (install):** вручную/сквозным тестом — `DEBUG install`, затем проверить в
  `golden.sra` строку `if IsValid(gnv_app) and error.number <> -14 then gnv_app.event pfc_systemerror()`.
- **S2 (restore, устойчивое состояние):** в `golden.sra` отсутствует тестовая строка.

```check file S2 path=C:\AIS\AI\Prod\PB_Current\golden_start\golden.sra expect="notcontains:error.number <> -14"
```
- **S3 (дата в журнале):** вручную/сквозным тестом — после `DEBUG install` в
  `d_log_trace.srd` формат `dt` = `yyyy-mm-dd hh:mm:ss:fff`.
- **S4 (mark-error):** вручную — после `DEBUG mark-error --text "test"` создан
  `C:\AIS\AI\Prod\services\DEBUG\state\sessions\last.jsonl` с датой-временем и текстом.
- **S5 (analyze):** вручную/сквозным тестом по фикстуре
  `C:\AIS\AI\Prod\services\DEBUG\tests\fixtures\sample_log.txt`; отчёт содержит `D2` и `D3`
  и вердикт «между».
- **S6 (uninstall, устойчивое состояние):** в `golden.sra` нет тега разметки.

```check file S6 path=C:\AIS\AI\Prod\PB_Current\golden_start\golden.sra expect="notcontains:Test AI"
```

## Замечания к реализации

- **`sybase-docs` недоступен** на момент создания спеки (02.10.2026): перед правкой
  `golden.sra` и `d_log_trace.srd` обязательно восстановить MCP-сервер, прочитать
  `psref` по `PopulateError`/`SignalError`/`SystemError` и прогнать
  `validate_code` (product `pb12.5`). Учесть: `validate_code` — регексная проверка,
  типы и область видимости не проверяет (нужен Rebuild в PB IDE).
- **Маркер вставляется одной строкой** и обязан заканчиваться без переноса `&`
  (правило PB: `&` — последний непробельный символ; запрещены `{}`-блоки).
- **`error.number = -14`** — ключ к отсечению маркеров; подтвердить по `psref` при
  восстановлении `sybase-docs`, иначе проверить эмпирически: маркер не должен
  вызывать `pfc_systemerror` (не должно быть окна «System Error» и выхода приложения).
- **Кодировка `*.sr*`:** `golden.sra` и `d_log_trace.srd` — UTF-8 с BOM (`EF BB BF`);
  `DEBUG` обязан сохранять BOM (Bug-081) и не перекодировать в CP1251.
- **Опасность потери журнала:** до изменения формата `d_log_trace` учесть, что
  `w_log_trace.of_log` хранит `dt` как `DateTime(Today(), Now())` — данные уже полные,
  меняется только формат отображения/экспорта; миграция данных не требуется.
- **Полные пути** во всех сообщениях и документации сервиса — только абсолютные.
