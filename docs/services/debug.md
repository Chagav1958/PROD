# DEBUG — рантайм-трассировка PowerBuilder без MessageBox (СТАНДАРТ3)

**Дата:** 18.10.2026 · **Статус:** **ПРИНЯТО** (19.10.2026, решение владельца) · **Опора:** GOVT-02 §1–§7.

Сервис **DEBUG** автоматизирует разбор сложных дефектов АИС, когда сообщение об
ошибке формирует объект-предок для большого числа объектов и точное место сразу
неочевидно. Вместо неудобных «ручных маркеров в виде MessageBox» используется
штатный трассировщик PowerBuilder `uf_log` → окно `w_log_trace`.

- **Расположение сервиса:** `C:\AIS\AI\Prod\services\DEBUG\`
- **Спецификация:** `C:\AIS\AI\Prod\openspec\changes\DEBUG\spec.md`
- **Скилл:** `C:\AIS\AI\Prod\.opencode\skills\debug-skill\SKILL.md`
- **Запуск:** команда `DEBUG` (лаунчер `C:\AIS\AI\Prod\services\DEBUG\debug.bat`)
- **Технология:** Python 3.12, только стандартная библиотека (без внешних зависимостей)

## Идея

1. В application `golden` (библиотека `golden_start`) обработчик `systemerror`
   переводится в тестовый режим:

   ```
   event systemerror;/*Test AI*/ //if IsValid(gnv_app)  then gnv_app.event pfc_systemerror()
   if IsValid(gnv_app) and error.number <> -14 then gnv_app.event pfc_systemerror()
   end event
   ```

   Это обязательно: штатный `pfc_systemerror`
   (`C:\AIS\AI\Prod\PB_Current\pfcapsrv\pfc_n_cst_appmanager.sru`, стр.215–277)
   в конце вызывает `this.event pfc_exit()`, т.е. **без отсечения каждый тестовый
   маркер закрывал бы АИС**. `SignalError()` даёт `error.number = -14`, поэтому
   маркеры не доходят до `pfc_systemerror`, а реальные ошибки — доходят.

2. В подозрительные места вставляются маркеры:

   ```
   /*Test AI*/ PopulateError( 65522, '[D01] ' + String(ll_id) + ' | ' + ls_state); SignalError(); uf_log()
   ```

   - `/*Test AI*/` — единый тег разметки (по нему сервис снимает маркеры);
   - `[D<nn>]` — уникальный номер точки в начале текста (по нему `analyze`
     отличает маркеры DEBUG от прочих вызовов `uf_log`);
   - `PopulateError` заполняет `Error.number`/`Error.text`, `SignalError()`
     заполняет `Error.object / line / ObjectEvent / WindowMenu` текущим местом,
     `uf_log()` открывает `w_log_trace` и пишет строку журнала.

3. При работе АИС в окне `w_log_trace` копятся записи со временем и адресом.

4. При появлении ошибки пользователь выкладывает её текст; время фиксируется
   командой `DEBUG mark-error`.

5. Журнал выгружается из окна (`Copy` / `Extract`).

6. `DEBUG analyze` по времени ошибки определяет, между какими маркерами она возникла.

7. `DEBUG uninstall` удаляет все маркеры и возвращает правленые объекты.

## Сессия и задача (кто в режиме DEBUG)

`debug.bat` **не угадывает** — сессия передаётся автоматически через переменную
окружения `OPENCODE_SESSION_ID` (уникальна для каждого окна OpenCode). Сервис по
ней читает **заголовок сессии** из БД OpenCode (только `SELECT`,
`~\.local\share\opencode\opencode.db`, таблица `session_v2`/`session`) и извлекает
ключ задачи (`SYBASE-*`/`SUPRT-*`), например:

```
OPENCODE_SESSION_ID=ses_...  ->  заголовок "SYBASE-19922 2026-10-02 14:40"  ->  задача SYBASE-19922
```

Команда `DEBUG start [--task KEY]`:

- привязывает текущую сессию к задаче (`state\bindings\<session-id>.json`);
- ставит **глобальный замок** `state\active.json`.

**Почему замок обязателен:** `golden.sra` и `d_log_trace.srd` — общий `PB_Current`,
и трассированный `golden.exe` один. Одновременно в режиме DEBUG может быть **одна
задача**; вторая сессия получает отказ, пока не выполнит `DEBUG stop` (или не
перехватит замок через `--force`). Всё остальное состояние — по-задачно:
`state\tasks\<KEY>\` (sessions, reports, backup_markers, markers.json).

## Команды

| Команда | Действие |
|---------|----------|
| `DEBUG start [--task <ключ>] [--force]` | Привязать сессию к задаче и включить режим DEBUG (глобальный замок) |
| `DEBUG stop` | Снять привязку и замок |
| `DEBUG install` | Тестовый `systemerror` (golden.sra) + полная дата-время (d_log_trace.srd), бэкапы |
| `DEBUG restore` | Вернуть `golden.sra` и `d_log_trace.srd` из бэкапа (сверка SHA256) |
| `DEBUG gatecheck --plan <json>` | Проверить план маркеров **без вставки** (гейты и якоря) |
| `DEBUG add --plan <json> [--task <ключ>]` | Вставить маркеры по плану LLM (с гейтами) |
| `DEBUG mark-error --text "<сообщение>" [--task <ключ>] [--session <id>]` | Зафиксировать дату-время и текст ошибки |
| `DEBUG analyze --file <экспорт> [--session <id>] [--task <ключ>] [--format auto\|text\|html\|xls] [--out <файл>]` | Разобрать журнал и локализовать ошибку между маркерами |
| `DEBUG uninstall [--root <каталог>…] [--dry-run]` | Удалить все маркеры, восстановить объекты, проверить 0 остатков |
| `DEBUG status [--task <ключ>]` | Состояние: сессия, задача, замок, install, число файлов с маркерами |

## Два режима установки маркеров (место определяет LLM)

LLM выполняет анализ и **определяет места**; дальше — любой из режимов:

**Режим A. LLM вставляет сама** — правит `.sr*` штатным редактором, соблюдая
соглашение о маркере. Сервис используется для `install/mark-error/analyze/uninstall`.

**Режим B. Сервис вставляет по плану LLM** — LLM формирует JSON-план, сервис
проверяет гейты и вставляет.

### Формат плана маркеров

```json
{
  "task": "SYBASE-XXXXX",
  "insertions": [
    {
      "file": "C:\\AIS\\AI\\Prod\\PB_Current\\golden_subject\\u_entity_agreement_card.sru",
      "object": "u_entity_agreement_card",
      "container": "ue_display",
      "anchor": "dw_card.pfc_retrieve(",
      "position": "before",
      "id": "D01",
      "text": "'id=' + String(ll_id) + ' state=' + ls_state"
    }
  ]
}
```

- `file` или `object` — целевой объект (если `file` нет, ищется `<object>.srw/.sru/...` в `PB_Current`);
- `container` — функция/событие (для проверки CTOR-GATE и отчёта);
- `anchor` — фрагмент строки-якоря (обязан быть **единственным** в файле, иначе укажите `anchor_line`);
- `position` — `before` / `after`;
- `id` — `D<nn>` (если не указан, присваивается автоматически);
- `text` — выражение-остаток сообщения (без внешних кавычек; сервис оборачивает в `'[Dxx] …'`).

Сервис вставляет строку:

```
<отступ>/*Test AI*/ PopulateError( 65522, '[<id>] <text>'); SignalError(); uf_log()
```

### Гейты `gatecheck` / `add`

Проверяются автоматически: `id` (`D<nn>`, уникальность), одна строка (без переводов
строк), отсутствие `{}` и `&`, парность одинарных кавычек, `anchor` найден и
единственен, файл существует, `CTOR-GATE` (запрет constructor/destructor).
**Не проверяются** типы и область видимости — их ловит только компилятор PB
(**Rebuild в PB IDE обязателен**), см. знание `ais-catalog` id=258.

## Пошаговый порядок работы

1. **Включить режим:** `DEBUG start --task SYBASE-XXXXX`.
2. **Установить трассировку:** `DEBUG install`.
3. **Разметить точки:** режим A (правка `.sr*`) или режим B
   (`DEBUG gatecheck --plan …` → `DEBUG add --plan …`).
4. **Собрать и импортировать**, запустить АИС, воспроизвести сценарий.
5. **Зафиксировать ошибку:** `DEBUG mark-error --text "…" --task SYBASE-XXXXX`.
6. **Выгрузить журнал** из `w_log_trace` (`Extract`: Text/CSV или HTMLTable).
7. **Разобрать:** `DEBUG analyze --file C:\путь\к\журналу.txt` — отчёт в
   `state\tasks\<KEY>\reports\`.
8. **Снять разметку:** `DEBUG uninstall`.
9. **Выключить режим:** `DEBUG stop`.

## Даты и время в журнале

`DEBUG install` меняет формат колонки `dt` в `d_log_trace.srd` с `hh:mm:ss:fff`
на `yyyy-mm-dd hh:mm:ss:fff` (и добавляет дату в `s_filter`). Дата-время обязательна
для каждой записи — сопоставление «время ошибки ↔ маркеры» должно работать в
многодневном тесте. Данные уже хранятся как полный `DateTime`; миграция не требуется.

## Правила PowerScript для маркеров

- Маркер — **одна строка**, без переносов `&`, без фигурных скобок `{}`.
- Типы приводить явно: `String(...)` для чисел и дат; `String()` не принимает `Boolean`.
- Не вставлять в constructor/destructor.
- В конце текста — фактическое значение переменной, а не только литерал.

## Кодировки и целостность

- При правке `*.sr*` сохраняется исходная кодировка (`golden.sra` и `d_log_trace.srd` —
  UTF-8 с BOM, `EF BB BF`); сервис определяет кодировку по первым байтам.
- Запись — во временный файл с атомарной заменой и verify-after-write.
- Бэкапы оригиналов: `state\backup\`; бэкапы файлов под маркеры — `state\tasks\<KEY>\backup_markers\`.
- Журнал действий: `state\debug.log` (JSONL). Сессии фиксации ошибок: `state\tasks\<KEY>\sessions\`.

## Ограничения

- Форматы `PSReport` и `PDF` авторазбор не поддерживают — выгружайте Text/CSV/HTMLTable.
- `analyze` ориентируется на тег `[D<nn>]` в начале текста маркера.
- Сервис не компилирует и не импортирует PB-объекты — это штатный процесс СБОРКА/TASK.
- Одновременно трассируется одна задача (общий `PB_Current` и один `golden.exe`).
