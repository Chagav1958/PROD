# Отложенные задачи

### NEXT - перенос в Sybase AIS и PostgreSQL (24.09.2026)

- **Статус:** [x] NEXT4 - **миграция завершена** (24.09.2026), по этапам N4-0..N4-6.
- **Задачи:** NEXT1 - перенос схем и данных; NEXT2 - перенос хранимых процедур;
  NEXT3 - перенос Web Services (SOAP); NEXT4 - перенос отчетов - **завершена**.
- **NEXT4:** N4-обследование, N4-1 каталог Т_ПБ/Т_ASA (7017 объектов, next4.db),
  N4-2 разбор отчётов (18 433 строки, N4.Scan), N4-3 LLM-классификация (5955, N4.Analyze),
  N4-4 WPF - окно 2 (N4.GUI), N4-5 отчёты - unused_sql_tables 567, isolated_pb 822,
  versioned_tables ~300, N4-6 удаление мусора - N4.Rudiment (по кнопке, не на старте).
- **Итог N4-6:** SQL ~300 удалений, PB ~600 удалений, ~250 переименований объектов.
- **NEXT4 (продолжение, 25-28.09.2026):** 4 цепочки диалогов для ревью -
  перенос отчёта (MCP id 183), «наименование - противоречие» (id 189),
  команда + remote/proxy-вызовы (id 199, 200), эталон + ошибки (id 204).
- **Согласование:** по N4-6 - ревью изменений -> 0 (кандидатов 521); утверждено -
  коммит `confirmed_only.pbl`, пересобрать движок и golden-тесты (59 тестов зелёные).
  В остальном этапы NEXT1/2/3 - в текущем состоянии закрывать нельзя.
- **MCP:** `ais-catalog_search_knowledge("NEXT4")` - записи id 175..204.
- **Точка возобновления:**
  `C:\AIS\AI\Prod\NEXT\NEXT4\Describe\MD_SESS_2026_09_28.md`

### MOVE_ARCH - перенос старых данных в архив + реестр сервисов (29.09.2026)

- **Задача:** [~] этапы Э1-Э9 выполнены, приёмка пройдена; ждёт решений пользователя и MCP
- **Что сделано:** сервис `C:\AIS\AI\Prod\scripts\MoveArch\` (C#/.NET 6) с режимами
  `--plan` / `--apply` / `--restore`, журналом `move-arch_run-*.jsonl` и описью md/csv/json.
  Реестр сервисов в GUI: категории, короткая команда, полная команда запуска, аналоги,
  дата сборки. Вкладка «Опись переноса» (R28).
- **Перенос выполнен 29.09.2026:** 22 579 файлов / 981 МБ в `C:\AIS\AI_Archieve`
  (Delete 129,8 МБ, SNAPSHOT 850,9 МБ), 0 ошибок, 0 пропущено. Локально осталось
  ровно 2 снимка. Каталог переиндексирован. `spec_check` OK=21 FAIL=0, покрытие 21/26.
- **Исправленные дефекты:** правило «2 последние копии снимка» (единица снимка = папка
  с меткой времени); раздувание `Prod\reports` до 2 226 МБ (исправлено, удалено 2 619 МБ);
  `spec_check` молча пропускал блоки с ключами `R..` вместо `S..`.
- **ЖДЁТ ПОЛЬЗОВАТЕЛЯ (6 вопросов):** В1 корзины `Work` (1,1 ГБ) и `Шум`;
  В2 `Prod\Restore\OLD` (4 889 МБ, opencode.db); В3 `C:\AIS\AI\OLD` (698 PB-объектов);
  В4 границы `protectedRoots` для других проектов; В5 сжатие архива; В6 запись знаний.
- **ТОЧКА ВОЗОБНОВЛЕНИЯ:**
  `C:\AIS\AI\Prod\tasks\MOVE_ARCH\Describe\MD_СЕССИЯ_2026-09-29_после_перезагрузки.md`
- **Знания для MCP:** `C:\AIS\AI\Prod\tasks\MOVE_ARCH\Describe\ЗНАНИЯ_ais-catalog.md`
- **Спека:** `C:\AIS\AI\Prod\openspec\changes\move-arch-and-service-registry\spec.md`
- **Знания сохранены:** `ais-catalog` **id 215**, теги `MOVE_ARCH, MoveArch, Katalog,
  archieve` (30.09.2026). Сохранено напрямую через прокси мимо привязки MCP;
  проверено чтением. Инструмент обхода: `C:\AIS\AI\Prod\scripts\mcp_direct_call.py`
  (`python mcp_direct_call.py health`).
- **MCP проверен 30.09.2026:** прокси и 8 из 9 серверов исправны (ais-objects 12,
  sybase-docs 11, ais-catalog 10, rules-mcp 6, opencode-mcp 6, ai-agents 6,
  atlassian 4, ews 66 - последний стартует дольше таймаута прокси 60 сек).
  Упал `konflikt` (цепочка проверена экспериментом 30.09): запускается системным
  Python, а прокси работает под SYSTEM, поэтому пользовательские пакеты не видны.
  Без `PYTHONPATH` - нет `mcp`; с добавленным `PYTHONPATH` - нет `pywintypes`
  (он в `win32\lib` и подключается `.pth` файлом, который под SYSTEM не читается).
  Переключать на чужой venv нельзя: везде `mcp 1.28.0`, а konflikt требует
  `mcp 2.2.0` (`mcp.server.mcpserver`). Исправление: в `env` конфига
  `C:\AIS\AI\mcp-proxy\mcp_proxy.py` заменить `PYTHONPATH` на
  `APPDATA=C:\Users\vchaga\AppData\Roaming` плюс SystemRoot, WINDIR, PATH -
  тогда сработает `.pth` pywin32 (проверено: сервер отвечает на initialize).
- **Промпты для новых сессий (30.09.2026):**
  продолжение этой задачи - `C:\AIS\AI\Prod\tasks\MOVE_ARCH\Describe\ПРОМПТ_новая_сессия_MOVE_ARCH.md`;
  починка konflikt (в сессии проекта Konflikt) - `C:\AIS\AI\Prod\tasks\MOVE_ARCH\Describe\ПРОМПТ_сессия_KONFLIKT.md`
- **Инструменты MCP не появились в сессии:** привязка инструментов происходит
  один раз при создании сессии, эта сессия создана до перезагрузки. Нужен
  **новый чат**, не перезапуск окна.

### DOKI_AIS — Цикл документации бизнес-логики проекта AIS (22.09.2026)

- **Статус:** [~] механизм готов (Фаза 0); наполнение — по темам пользователя.
- **Суть:** систематическое документирование бизнес-логики AIS: один документ = один бизнес-процесс
  (бизнес-логика + объекты PB + объекты SQL + особенности обработки). Источники: wiki (Confluence),
  анализ PB/SQL (выгрузки `PB_Main`/`PB_Current`/`BD`), ТЗ Jira. Новые знания сравнивать с MCP и дополнять.
- **Механизм:**
  - Скилл: `C:\AIS\AI\Prod\.opencode\skills\biz-doc-skill\SKILL.md`
  - Правило: `C:\AIS\AI\Prod\.opencode\biz-doc-rules.mdc`
  - Спека: `C:\AIS\AI\Prod\DOKI_AIS\СПЕКА.md`; шаблон `_шаблон.md`; индекс `INDEX.md` (P-1..P-11)
  - Скрипты: `C:\AIS\AI\Prod\DOKI_AIS\Script\` — C# основной (`bin\DokiAis.Build.exe`, исходники `DokiAis.Build\`),
    Python-вариант сохранён (`build_docs.py`, `gen_pdf.py`, `check_links.py`, `build_chm.py`), `_hhw\` (hhc.exe)
  - Продукт: `C:\AIS\AI\Prod\DOKI_AIS\Docs\` (md/html/pdf + `chm_out\doki-ais.chm`)
- **MCP:** `ais-catalog_search_knowledge("DOKI_AIS")` — сводная запись (актуализируется).
- **Confluence: РАБОТАЕТ** (22.09.2026, восстановлено). Проверка: `probe_confluence_now.py` → `200 | anonymous=False`;
  `atlassian_confluence_search` и `atlassian_jira_search` отвечают. При 401 (смена пароля домена) —
  `rules-mcp_get_full_rule("atlassian")`, §6 (обновить «Confluence пароль» через «ПАРОЛЬ» → перезапуск).
- **Продолжение только по команде** «продолжить DOKI_AIS». Автопродолжение запрещено.

### dwDebug — сервис снимка/сравнения состояния объекта w_dwdebug (18.09.2026)

- **Статус:** [~] код готов (этапы 1-5), передан на тестирование (этап 6). Все 7 объектов в `C:\AIS\AI\Prod\tasks\dwDebug\Test_2026_09_18__22_00\_dwdebugger\`: `w_dwdebug.srw` (+кнопки «Снимок XML»/«Сравнить XML»), `w_debug_diff.srw`, `n_cst_debug_snapshot.sru`, `n_cst_debug_xml.sru`, `n_cst_debug_diff.sru`, `str_debug_node.srs`, `str_debug_diff.srs`. Линтер чист.
- **Задача:** доработать `w_dwdebug` (библиотека `dwdebugger`/`_dwdebugger`): сервис выгрузки состояния объекта в XML + сервис сравнения двух снимков (норма/баг) с отчётом «какой параметр изменился и на сколько».
- **Ключевое ограничение PB:** `Describe`/`Attributes`/`DataWindow.Objects` только для DataWindow; для контролов/окна/instance variables рефлексии в PB 12.5 нет — фиксированный список свойств или явный хук окна (`uf_debug_get_data`, по умолчанию выключен).
- **Папка задачи:** `C:\AIS\AI\Prod\tasks\dwDebug`. Описания — `Describe\dwDebug_объекты.txt`; инструкция — `Describe\ИНСТРУКЦИЯ_тестирования.txt`; план — `Describe\ПЛАН_РЕАЛИЗАЦИИ.txt`; оригиналы — `Git_2026_09_18\_dwdebugger`.
- **Точка возобновления (этап 6):** собрать библиотеку с объектами из `Test_2026_09_18__22_00` и выполнить сценарий норма/баг по `Describe\ИНСТРУКЦИЯ_тестирования.txt`; при успехе — `Ready_` (по команде) и Jira-таблица.
- **Продолжение только по команде:** «продолжить dwDebug».
- **MCP:** `ais-catalog_search_knowledge("dwDebug")` — id 116/117 (актуализируется).

### DOKI — Документация по сервисам PFC в проекте AIS (ЗАВЕРШЕНА 21.09.2026)

- **Статус:** [x] завершена. Серия v1.3 полная: 30 документов (md/html/pdf) + CHM.
- **Продукт:** `C:\AIS\AI\Prod\DOKI\Docs\` (30 документов: index + 29 тематических — каждый .md/.html/.pdf; CHM 276 910 байт). Блоки 1–6: DW-сервисы (1.1–1.15), обзор PFC (2.1–2.2), интеграции (3.1), NVO (4.1–4.7), окна фильтрации/поиска (5.1–5.2), отладка (6.1).
- **Инструменты:** `C:\AIS\AI\Prod\DOKI\Script\` (PfcDocs.Build.exe, au_audit_dwsrv.py, au_dump_signatures.py, gen_pdf.py, build_pfc_chm.py, check_links.py; `_hhw\` — hhc.exe 4.74).
- **CHM (hhc.exe 4.74):** панели «Содержание» (иерархическая, 123+ узла) / «Указатель» (1240 ключей) / «Поиск»; документы разбиты на 84 темы (по h2); указатель — терминологический; переход на контекст с JS-подсветкой.
- **Этапы 18–22 (21.09.2026):** v1.2 (Блоки 1.14–1.15, 4.1–4.3); v1.3 (Блоки 4.4–4.7, 5, 6); HTML 30/30, PDF 30/30, check_links 0 проблем; CHM 276 910 байт.
- **MCP:** `ais-catalog_search_knowledge("DOKI")` → id 132 (сводка v1.3, 30 документов), 104 (v1.0+), 98 (спека), 99 (аудит), 105/107/108 (этапы 13/14/15).
- **Сервисное MCP:** atlassian MCP починен (Bug-078, `C:\AIS\AI\atlassian-mcp\.venv`).
- **Папка задачи:** `C:\AIS\AI\Prod\DOKI\`
- **Отчёт:** `C:\AIS\AI\Prod\DOKI\Describe\ОТЧЁТ_DOKI.md` (финальный); ревизии — `Ревизия_DOKI_2026_09_18.md`, `Ревизия_DOKI_2026_09_21.md`.
- **Продолжение:** только по команде «продолжить DOKI» (новые материалы).

### SUPRT-19132 — Ошибка отправки акта ДВОУ в ЛК (rep_id=2614404) (папка: SUPRT-19132, 16.09.2026)

- **Статус:** [~] в работе — Задание 1 ВЫПОЛНЕНО; Задание 2: команды подготовлены (по списку аналитика), НЕ запущены.
- **Ошибка:** «Контроль Итоговой суммы КВ не прошёл: ld_total_excel = 64007,00 ld_total = 32016,00» при «Отправить PDF» акта ДВОУ в ЛК.
- **Суть:** в `ais_dvou_final` для одного rep_id может быть НЕСКОЛЬКО строк sort_id=1 (старые данные не чистятся, SUPRT-16767). Найдено 10 отчётов 07.09.2026 с двойным подбором; аналитик подтвердил 9 (2613504..2614723), удалять по списку её номеров полисов; 2614677 («Только реклама») — под вопросом.
- **Задание 1 (скрипт исправления)** — ✅ выполнено: `C:\AIS\AI\Prod\SUPRT-19132\Script\fix_dvou_dups.sql` (ланер: run_isql.py).
- **Задание 2 (команды исправления)** — подготовлены, запуск за пользователем:
  - `C:\AIS\AI\Prod\SUPRT-19132\Script\step1_preview.sql` (предпросмотр + имитация ПОСЛЕ)
  - `C:\AIS\AI\Prod\SUPRT-19132\Script\step2_fix.sql` (UPDATE откат кандидатов + DELETE по `#del_polis` — полисы аналитика)
  - `C:\AIS\AI\Prod\SUPRT-19132\Script\step3_check.sql` (контроль)
  - Отчёт команд: `C:\AIS\1 Release\SUPRT-19132\Describe\ОТЧЁТ_ЗАДАНИЕ_2_КОМАНДЫ.md`
- **MCP:** `ais-catalog` знания id=95, 96, 97, 140 (точка возобновления).
- **Папка задачи:** `C:\AIS\1 Release\SUPRT-19132\Describe\` (info) + `C:\AIS\AI\Prod\SUPRT-19132\Script\` (исполняемые).
- **Важно:** `run_isql.py` у модели НЕ работает (расшифровка пароля сломана) — диагностику в PROD выполняет пользователь. Правки .sr*/.sql только через MCP-валидацию; подзапрос в GROUP BY запрещён (derived table); корреляция в DELETE — только через алиасы (ошибка 107).
- **Продолжение только по команде** «продолжить SUPRT-19132». Автопродолжение запрещено.

### OPENCODE-ENFORCER-PLAN — антивирус-устойчивость + энфорсер валидации (09.09.2026)

- **Статус:** [~] в работе — плагин pb-sql-enforcer.js создан и подключён в opencode.jsonc (режим block), выполнен СОХР (archives\SNAPSHOT\2026_09_09_121022). Утверждён план из 4 пунктов, требуется выполнение в НОВОЙ сессии после перезапуска opencode.
- **MCP:** `opencode-mcp_get_knowledge(44)` — описание плагина; `opencode-mcp_get_knowledge(45)` — точка возобновления с полным планом.
- **Как возобновить:** продолжение ТОЛЬКО по промпту пользователя (см. файл `temp\continue_prompt.txt`, сформирован в этой сессии). Knowledge First: `opencode-mcp_get_knowledge(45)`.
- **План (все 4 пункта):**
  1. Заменить base64-лаунчеры `scripts\Add-Bom.bat`, `scripts\Save-Snapshot.bat` (HEUR:Trojan.PowerShell.Obfus) на чистый `.bat`+`.ps1` (без `[ScriptBlock]::Create`, base64, IEX);
  2. Добавить в `.opencode\preflight.mdc` список запрещённых идиом PB/SQL (iif(, ??, ?., =>, Switch();
  3. Расширить `pb-sql-enforcer.js`: протухание кредитов (validate старше ~10 мин → сброс, повторная валидация);
  4. Интегрировать LSP `pb_lsp` (LspProxy.exe) как источник быстрой валидации.
- **ВАЖНО:** после перезапуска opencode правки `.sr*/.sql` без `sybase-docs_validate_code` блокируются плагином. Пользователь НЕ может управлять антивирусом (Kaspersky) — писать код без AV-опасных паттернов.
- **Продолжение только по явной команде** пользователя. Автопродолжение запрещено.
- **Следующий шаг:** прочитать `temp\continue_prompt.txt` и выполнить пункты 1-4 по порядку, с проверкой каждого (node --check, BOM, антивирус-паттерны).

### SYBASE-19922 — BSI-9729 «Дата акта» (external_date) (папка: SYBASE-19922, 02.09.2026)

- **Статус:** [~] в работе — замечания 14.09 (комм. 1494151) и 23.09 (комм. 1498945: R1 дата акта, R2 dblclick, R3 «Expression is not valid.») устранены; баг «Обновить» устранён; SQL-фикс автогенерации внедрён. Открытые вопросы В-1..В-4 закрыты 21.09.2026. **24.09.2026:** восстановлен после порчи кодировки `usp_generate_report_2020_9490.sql`; создан сервис `scripts\sqlsafe.py` (+`sql-safe.bat`); актуальный комплект `Test_2026_09_24__13_30` (итерация 2: исправлен Баг 3 — «Expression is not valid.» при «Обновить»). Ожидает тестирования (SYBASE-19925).
- **Суть:** Внешняя «дата акта» (ais_cat_pdf_location.external_date='1') в автогенерацию и ручную генерацию отчётов: параметр @external_date_override, отсев КВ по paym_date, расчёт даты = последний день пред. месяца.
- **MCP:** `ais-catalog_search_knowledge("SYBASE-19922")` → **id 124** (разбор бага ue_refresh: pfc_Retrieve vs Retrieve), **id 125** (общий механизм uf_key_columns/uf_key_find), **id 128** (внедрение SQL-фикса автогенерации), а также id 106 (контекст), 19, 62-66.
- **MCP atlassian:** Bug-078 решён — venv `C:\AIS\AI\atlassian-mcp\.venv` вместо uvx, конфиги обновлены. **Перед работой с Jira — перезапуск OpenCode** (иначе старые процессы uvx без jira_*/confluence_*). Диагностика: `C:\AIS\AI\Prod\MCP_DIAG\Script\`.
- **Папка задачи:** `C:\AIS\1 Release\SYBASE-19922`; комплект `Test_2026_09_24__15_45` (Баг 3 устранён) и улучшенный `Test_2026_09_24__16_00` (позиционирование по ключу); сравнение — `DIAG_2026_09_24_16_00` / `DIAG_2026_09_24_15_45`; расширенная диагностика — `DIAG_2026_09_24_15_49`; папки `Ready_`/`Read_` на этапе тестирования НЕ создаются; журнал вопросов `Describe\SYBASE-19922_ОТКРЫТЫЕ_ВОПРОСЫ.md`; таблица объектов Jira `Describe\SYBASE-19922_ТАБЛИЦА_ОБЪЕКТОВ_JIRA.md`.
- **Следующий шаг:** подтвердить Баг 3 на `Test_2026_09_24__15_45`/`16_00` (ошибка «Expression is not valid.» устранена — подтверждено тестировщиком); **Баг 1 (дата акта) — открыт**, описание даст пользователь; ответить в Jira по комментарию 1498945. **Точка возобновления:** `C:\AIS\1 Release\SYBASE-19922\Describe\ТОЧКА_ВОЗОБНОВЛЕНИЯ_SYBASE-19922_24.09.2026.md`.
- **Баг 3 (24.09, УСТРАНЁН):** причина — `dw_list.Find("location_id = ", …)` с ПУСТЫМ значением. Расширенный DIAG показал: `GetItemString` для числовой колонки `location_id` возвращает ПУСТО (`str=[]`), а `GetItemNumber` — значение (`num=[1499]`). Итог: (1) `uf_key_find` читает числовой ключ через `GetItemNumber`; (2) пустое значение не подставляется (колонка пропускается); (3) `ue_refresh` не вызывает `Find` при пустом/незавершённом выражении. Скрипты: `Script\fix_bug3_find3.py`, `fix_bug3_find2.py`, `diag_bug3_markers2.py`.
- **Сервис (безопасная работа с SQL):** `scripts\sqlsafe.py` / `scripts\sql-safe.bat` — check / check-tree / ansi / patch / rebuild / db-export (выгрузка из БД через сервис МОРДА, пароль Sybase из `config\.local_secrets.json`, DPAPI). Не править `.sql` инструментами UTF-8 (была порча U+FFFD).
- **Продолжение только по команде** «продолжить SYBASE-19922». Автопродолжение запрещено.

### ais-objects-init — наполнение MCP-сервера ais-objects (папка: ais-objects-init, 02.08.2026)

- **Статус:** [x] завершена (КТ-0..7 все выполнены, КТ-8 отложена)
- **Суть:** Наполнить БД objects.db анализами, связями, свойствами для всех 8464 объектов PB/SQL. 8 контрольных точек.
- **MCP:**
  - `ais-catalog_search_knowledge("ais-objects-init")` → знание id 194, 195
  - `ais-objects` — сам сервер (объекты, сравнение, анализ)
- **Папка задачи:** `C:\AIS\AI\Prod\tasks\ais-objects-init`
- **Как возобновить:**
  1. `ais-catalog_search_knowledge("ais-objects-init")`
  2. Прочитать `tasks\ais-objects-init\ПЛАН_РЕАЛИЗАЦИИ.txt` + `work_journal.md`
  3. Продолжить с раздела «СЛЕДУЮЩИЙ ШАГ»
- **Продолжение только по команде** «продолжить ais-objects-init». Автопродолжение запрещено.
- **Следующий шаг:** КТ-1 — анализ PB-библиотек (описание 33 библиотек, ключевые объекты)

### TASKPLAN-001 — переработка TaskPlan в диспетчер задач (папка: TASKPLAN-001, 19.07.2026)

- **Статус:** [x] завершена (03.08.2026, все этапы выполнены)
- **Суть:** текущий TaskPlan — трекер этапов одной задачи. Нужен диспетчер множества задач: создание с промптом, переключение, остановка/возобновление, список невыполненных, удаление/редактирование промпта.
- **Реализация:**
  - `TaskPlan-Tracker.ps1` — ядро логики (actions: new, add, set, show, next, sync)
  - `TaskPlan-Manager.ps1` — консольный менеджер множества задач (create, list, show, switch, suspend, resume, edit-prompt, delete) + `task_index.json`
  - `Show-TaskPlanGUI.ps1` — WPF ДО с 4 вкладками: «Список задач», «Управление», «Тесты», «Импорт из TASK»
  - `Show-TaskPlan.ps1` — лаунчер
  - `TaskPlan-PrepareBrief.ps1` — подготовка брифов для дорогих LLM
  - `TaskPlan-Tests.ps1` — 15 автотестов (трекер + GUI Automation)
  - `TaskPlan-Logger.ps1` — логирование для OUTPL
  - `TaskPlan-Import.ps1` — импорт TASK-задач в TaskPlan
- **Документация:** `docs\taskplan-gui-guide.md` / `.html` / `.pdf`
- **Папка задачи:** `C:\AIS\AI\Prod\tasks\TASKPLAN-001`
- **Продолжение только по команде** «продолжить TASKPLAN-001»

### TASKFIX — TimeFIX (Show-TimeFIX.ps1) (папка: TASKFIX, 23.07.2026)

- **Статус:** восстановление после удаления антивирусом (Bug-063/064/065)
- **Суть:** WPF-календарь "TimeFIX" с интеграцией Outlook OLE, weekly view, автопроверка Дейли AIS 9:30
- **Файлы:** `bin\Show-TimeFIX.ps1` (BOM), `bin\Show-TimeFIX.vbs`, `bin\Show-TimeFIX.bat` (base64)
- **Папка задачи:** `C:\AIS\AI\Prod\tasks\TASKFIX`
- **Как возобновить:**
  1. `ais-catalog_search_knowledge("TASKFIX")` + `opencode-mcp_get_knowledge(83)`
  2. Прочитать `tasks\TASKFIX\Describe\TASKFIX_analysis.txt`
  3. Продолжить с раздела "СЛЕДУЮЩИЙ ШАГ"
- **Продолжение только по команде** «продолжить TASKFIX»
- **Следующий шаг:** запустить Show-TimeFIX.ps1, проверить загрузку календаря, Дейли AIS, привязку DatePicker

### SYBASE-19371-MORDA2 — Миграция МОРДА в СТАНДАРТ2 (МОРДА2) (папка: SYBASE-19371_19365, 31.07.2026)

- **Статус:** [x] завершена (03.08.2026, все этапы выполнены)
- **Суть:** Миграция функционала МОРДА (СТАНДАРТ1, Prod-GUI.ps1) в МОРДА2 (СТАНДАРТ2, Prod-GUI_STANDART2.ps1). Новое окно WPF с полным набором операций.
- **Решение блокировки UI:** async-версия — операции в фоновом Runspace (Start-OpAsync), UI-поток опрашивает завершение через DispatcherTimer, прогресс читается из Runspace (PhaseProgress/StepProgress) + пульс до 90%. Автотест 9/9 PASS (0 failed, 0 blocked), ПБ работает в реальном времени (10%→16%→22%→...→100%).
- **Файлы:**
  - `bin\Prod-GUI_STANDART2.ps1` — основной скрипт (async-версия, 01.08.2026)
  - `bin\Prod-GUI_STANDART2.vbs` — VBS-лаунчер
  - `bin\Prod-GUI_STANDART2.bat` — бат-лаунчер
  - `scripts\Standard2-Helpers.ps1` — хелперы СТАНДАРТ2
  - `scripts\Settings-Module.ps1` — модуль настроек
  - `temp\AutoTest-Morda2-Real.ps1` — автотест (9/9 PASS)
- **MCP:** `ais-catalog_search_knowledge("SYBASE-19371")` → знания id 192, 193 (описание проблемы до async-решения)
- **Папка задачи:** `C:\AIS\AI\Prod\tasks\SYBASE-19371_19365`
- **Опционально (не обязательно):** запустить Export Service с -IncludeLong (~41 мин) для полного покрытия

---

### SYBASE-19371-v_rule — рефакторинг v_rule_dim_dictionary (папка: SYBASE-19371_19365, 17.07.2026)

- **Статус:** анализ завершён, реализация отложена (возможно на другой LLM)
- **Суть:** `w_rule_dimension` — задуманный единый центр настройки параметров правил (таблица `rule_dimension`). View `v_rule_dim_dictionary` стал параллельной точкой ручной правки в обход центра, т.к. штатный механизм `dictionary_table/key_column/name_column` в `rule_dimension` нигде не читается кодом, а значения захардкожены в view.
- **Вывод:** полностью удалить view нельзя (унифицирующий слой для 68 SQL + ~20 DataWindow, есть «виртуальные» значения без таблицы-источника). Нужно оздоровить: оживить `dictionary_table` и генерировать view автоматически.
- **Как возобновить (Knowledge First):**
  1. `ais-catalog_search_knowledge("SYBASE-19371")` → знания id 164 (архитектура), 165 (вывод + варианты A/B/C), 166 (карта воздействия), 167 (точка возобновления)
  2. `ais-catalog_get_business_rules("rule_dimension")`
  3. Файлы: `C:\AIS\1 Release\SYBASE-19371_19365\Describe\v_rule_dim_dictionary_анализ.txt`, `ПЛАН_РЕАЛИЗАЦИИ.txt`
- **Папка задачи:** `C:\AIS\1 Release\SYBASE-19371_19365` (второе имя `_19365` = родительская задача SYBASE-19365 с описанием ТЗ). НЕ создавать `SYBASE-19371` — использовать существующую папку с префиксом.
- **Продолжение только по команде** «продолжить SYBASE-19371-v_rule». Автопродолжение запрещено. Выбор варианта A/B/C — за аналитиком.
- **Следующий шаг:** уточнить у аналитика вариант A/B/C и сверить постановку (по коду `w_rule_dimension_select` читает `rule_dimension`, а не view); по правилу TASK выгрузить оригиналы в `Git_YYYY_MM_DD`; реализовать; регресс расшифровки условий ДО/ПОСЛЕ.
- **Рекомендация:** Вариант B (нормализовать значения в таблицу `rule_dim_dictionary_values` + задействовать `dictionary_table`, настройка только через `w_rule_dimension`).

### NEXT4 / AS-1892 — ДО_NEXT «N4.Rudiment.Team»: форматы выгрузки + сервис wiki (30.09.2026)

- **Статус:** [x] реализация N4-7 завершена (Э0–Э7 + Э8 «PROXY в окнах», 30.09.2026 16:37);
  [x] Э9 фильтр «Все объекты»/«По типам» + ручное перекрытие статуса + устойчивость
      к старой схеме (30.09.2026 17:26, миграция на dev_golden + galaxy);
  [x] Э10 баг «ЭКСПОРТ ВЫБРАННЫХ только одна SQL-команда» + UX-фиксы
      (сохранение выделения, кнопка «Выделить всё», защита GetStringProp) — 01.10.2026 00:00,
      знание ais-catalog id 237, локальный коммит cf997de (push запрещён — не выполнялся).
- **Что сделано:** диалог «Параметры выгрузки» (Вид/Тип/БД/Статус/Формат; по умолчанию SQL+Table+golden);
  форматы SQL INSERT / SQL UPDATE / SQL с проверкой (ASA) в `AS_1892_DescribeAIS_Report`, html,
  xls (SpreadsheetML 2003) — 18 колонок как таблица wiki «Таблицы для системы AIS» (pageId 985143066);
  правила полей (только «Используется в АИС» + SQL): to_postgres='DDL/Данные', described_earlier='YES',
  master_system='AIS'/'SYBASE'; вкладка «🛰 Wiki» (GET/PUT Confluence REST, merge, бэкапы backups\wiki_*.json,
  восстановление). Сборка Debug: 0 ошибок; publish single-file; раскладка в 4 папки
  (\\servdev\Software\AI\AS-1892, Z:\AI\AS-1892, C:\AIS\Tools\N4.Rudiment.Team, publish).
  Коммит b58bd32 (локальный, без push).
- **Э8 «PROXY в окнах» (30.09.2026):** признак Proxy = Yes = `sysobjects.sysstat2 & 2048`
  (golden 31, mis 30); remote-цель `proxy_target` = `sp_helpobjectdef` БЕЗ параметров (1 EXEC на БД;
  в sysattributes/sysobjects remote-имени нет — проверено; для mis подключение Database=mis).
  Новый `Script\N4.Rudiment.Team\ProxyCatalog.cs` (ключ «db|имя», ленивый кэш на сессию);
  `WikiRec.FromRow` заполняет IsProxy/ProxyTarget → колонки 17–18 в SQL/html/xls и merge wiki;
  WikiRec поля → свойства (WPF-биндинг). Отображение: колонка «PROXY» в 3 списках главного окна
  (цель в тултипе), блок «ПРИЗНАК PROXY»/«КУДА СМОТРИТ PROXY» в окне «Редактировать объект…»,
  колонки на вкладке «🛰 Wiki» (обе группы). Сборка 0 ошибок; publish; раскладка 4 папки
  (exe 155 061 829, 16:37); смоук-тест запуска OK; INSTRUCTION.md п.5.
- **Э9 «Все объекты» + перекрытие статуса (30.09.2026):** фильтр «Все объекты» теперь фильтрует
  и подвкладки PB/SQL (IsAllFilterMatch + RebuildAllSubTabs); «По типам» (SQL) — внутри типа
  разбивка golden/mis; ручное перекрытие расчётного статуса (om_status_override; окно
  «Редактировать объект…» → «Перекрытие расчётного статуса»); миграция применена к
  dev_golden И galaxy; код устойчив к старой схеме (фолбэк). Сборка 0 ошибок; раскладка 4 папки
  (exe 155 070 021, 17:26); INSTRUCTION.md п.6; знания ais-catalog id 232 (Э9) + id 233 (фикс прод).
- **ПРОВЕРИТЬ ПОЛЬЗОВАТЕЛЮ:** вкладка «🛰 Wiki» — создать секрет
  `%USERPROFILE%\.ais-secrets\opencode\confluence_password.txt`, вписать логин в секцию
  [CONFLUENCE] файла param.ini; затем «Скачать с wiki» (авторизация) → «Расхождения» →
  «Применить изменения» (авто-бэкап).
- **План:** `C:\AIS\AI\Prod\NEXT\NEXT4\Describe\ПЛАН_РЕАЛИЗАЦИИ_AS-1892-N4-7.txt`
- **Инструкция:** `C:\AIS\AI\Prod\NEXT\NEXT4\Describe\INSTRUCTION.md`
- **Папка проекта:** `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Rudiment.Team\`
- **Точка возобновления:** live-проверка wiki по INSTRUCTION.md; при замечаниях — продолжить по плану.
- **Продолжение только по команде** «продолжить AS-1892-N4-7». Автопродолжение запрещено.

### Отложенные задачи (08.07.2026)

#### 1. API-ключ Anthropic (Claude) через прокси artemox.com
- **Провайдер:** `anthropic` в `opencode.jsonc` (npm: `@ai-sdk/anthropic`)
- **URL:** `https://api.artemox.com/v1`
- **Ключ:** хранится в `config\.local_secrets.json`, в git НЕ хранить (ключ был опубликован — сменить)
- **Модели:** `claude-3-5-sonnet-20241022`, `claude-3-7-sonnet-latest`
- **Статус:** не работает — SSL/TLS connection timeout (firewall блокирует artemox.com)
- **Для решения:** открыть доступ к api.artemox.com в корпоративном firewall или получить другой ключ

#### 2. Единый API-ключ (OpenAI/Claude/Gemini/DeepSeek/xAI) через прокси artemox.com
- **Провайдер:** `artemox` в `opencode.jsonc` (npm: `@ai-sdk/openai-compatible`)
- **URL:** `https://api.artemox.com/v1`
- **Ключ:** хранится в `config\.local_secrets.json`, в git НЕ хранить (ключ был опубликован — сменить)
- **Модели:** deepseek-chat, deepseek-coder, gpt-4o, gpt-4o-mini, claude-3-5-sonnet, claude-3-7-sonnet, gemini-1.5-pro, grok-1
- **Панель управления:** https://artemox.com/ui (user: z2036w9gjzce5r-20jcjq6@artemox.com)
- **Статус:** не работает — SSL/TLS connection timeout (firewall блокирует artemox.com)
- **Для решения:** открыть доступ к api.artemox.com в корпоративном firewall или получить другой ключ

- [x] Спека KES R1-R8 (AV-устойчивость JSON, Katalog): ГОТОВО — реализация R1-R8 + приёмка S2-S4 (S2: досье 120 событий + фикстура 3/3; S3: 10/10 восстановлены; S4: снапшот 8237 VERIFY + restore 8237/8237 diff 0), аудит R2: 8237 файлов остаток 0, секция AGENTS.md, статус спеки. Исправления при приёмке: pid-путь C# + атомарный pid-guard, aware-даты и живой пересчёт missing в report, ASCII-вывод отчёта. Итог: C:\AIS\AI\Prod\openspec\changes\resume-kes-r1-r8.md (2026-09-23)
esume-kes-r1-r8.md (2026-09-23)
