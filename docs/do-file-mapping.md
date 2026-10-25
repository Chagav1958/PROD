# Соответствие исполняемых файлов и задач (ДО / DO)

## Назначение документа

Этот документ однозначно сопоставляет каждое исполняемое файловое ДО (диалоговое окно) с задачей Jira / внутренней задачей AIS. Используется при формировании промптов для LLM — чтобы однозначно понять, о каком интерфейсе идёт речь.

---

## Таблица: короткие имена ДО, отсортированные по задачам

### Задача: SYNTAX-19371-MORDA (МОРДА — STANDART1)

| Короткое имя | Задача | Описание |
|--------------|--------|----------|
| `MORDAS1` | SYNTAX-19371-MORDA | МОРДА1 — главное окно ПРОД-GUI STANDART1 (Python/tkinter, СТАНДАРТ3: `--version`/`--help`/`--selftest`/`--autotest`/`--json`/`--journal-dir`/`--quiet`/`--no-topmost`). Журнал `Prod\logs\do\МОРДА1\`. Файлы: `bin/Prod-GUI_STANDART1.pyw`, `bin/Prod-GUI_STANDART1.bat`, `scripts/Prod-GUI_STANDART1.py` (эталон `bin/Prod-GUI_STANDART1.ps1.deprecated`) |
| `MORDAS1L` | SYNTAX-19371-MORDA | Алиас STANDART1 (launcher): `bin/Prod-GUI_STANDART1.bat`, `bin/Prod-GUI_STANDART1.pyw`. Используется для быстрого переключения на STANDART1 |
| `PRODBTN` | SYNTAX-19371-MORDA | ПРОД (ProdObr) — диалог «Обработка»: операции PB/SQL (текущая/история). Вызывается командой `ПРОДОБР` из МОРДА. Файлы: `bin/Show-ProdObr.bat`, `scripts/Show-ProdObr-GUI.py` |

### Задача: SYNTAX-19371-MORDA2 (МОРДА2 — STANDART2, async)

| Короткое имя | Задача | Описание |
|--------------|--------|----------|
| `MORDAS2` | SYNTAX-19371-MORDA2 | МОРДА2 — главное окно подготовки релизов (Python/tkinter, СТАНДАРТ3: `--version`/`--help`/`--selftest`/`--autotest`/`--json`/`--journal-dir`/`--quiet`). Журнал `Prod\logs\do\МОРДА2\`. Файлы: `bin/Prod-GUI_STANDART2.pyw`, `bin/Prod-GUI_STANDART2.bat`, `bin/Prod-GUI_STANDART2.vbs`, `scripts/Prod-GUI_STANDART2.py` (эталон `bin/Prod-GUI_STANDART2.ps1.deprecated`) |

### Задача: SYNTAX-* (SQL/PB экспорт)

| Короткое имя | Задача | Описание |
|--------------|--------|----------|
| `SQLEXP` | SYNTAX-* | SQL Export — выгрузка одного SQL-объекта из `dev_golden` через `isql`. Файл: `bin/SQL_exp_single.bat` |
| `PBEXP` | SYNTAX-* | PB Export — выгрузка PB-библиотек из `PB_Current`/`PB_Main`. Файл: `bin/AIS_export.bat` |

### Задача: TASKFIX (TimeFIX Calendar)

| Короткое имя | Задача | Описание |
|--------------|--------|----------|
| `TIMEFIX` | TASKFIX | TimeFIX Calendar — WPF-календарь: рабочая неделя (Mon-Fri, 8:00–19:00), интеграция с Outlook OLE, автопроверка Дейли AIS в 9:30. Файлы: `bin/Show-TimeFIX.bat`, `bin/Show-TimeFIX.ps1`, `bin/Show-TimeFIX.vbs` |

### Задача: TASKPLAN-001 (TaskPlan — планировщик задач)

| Короткое имя | Задача | Описание |
|--------------|--------|----------|
| `TASKPLN` | TASKPLAN-001 | TaskPlan GUI — ДО планировщика задач с 4 вкладками: «Список задач», «Управление», «Тесты», «Импорт из TASK». **Контракт СТАНДАРТ3**: `--version`/`--help`/`--selftest`/`--json`/`--journal-dir`, единый журнал `Prod\logs\do\Show-TaskPlanGUI\`, автотест с проверками. Файл: `scripts/Show-TaskPlanGUI.exe` (C#) |
| `TASKPL` | TASKPLAN-001 | TaskPlan Launcher — скрытый лаунчер Show-TaskPlanGUI.pyw. **Контракт СТАНДАРТ3**: `--version`/`--help`/`--selftest`/`--json`/`--journal-dir`, единый журнал `Prod\logs\do\Show-TaskPlan\`, автотест с проверками. Файл: `scripts/Show-TaskPlan.exe` (C#) |

### Сервисные ДО (без привязки к задаче)

| Короткое имя | Задача | Описание |
|--------------|--------|----------|
| `OBJINFO` | (сервисное) | ObjectInfo GUI — справка по объектам PB/SQL: поиск по названию, содержит SQL, описание. Файлы: `bin/Show-ObjectInfo.bat`, `scripts/Show-ObjectInfo-GUI.ps1`, `bin/Show-ObjectInfo.exe` |
| `LLMMGR` | (сервисное) | LLM Manager — выбор и управление LLM-моделями, просмотр баланса и лимитов. **Контракт СТАНДАРТ3**: `--version`/`--help`/`--selftest`/`--json`/`--journal-dir`, единый журнал `Prod\logs\do\Show-LLMs\`, автотест с проверками. Файл: `scripts/Show-LLMs.exe` (C#) |
| `ABBRVI` | (сервисное) | СОКР (Abbreviations) — справочник сокращений проекта. **Контракт СТАНДАРТ3**: `--version`/`--help`/`--selftest`/`--json`/`--journal-dir`, единый журнал `Prod\logs\do\Show-Abbreviations\`, автотест с проверками. Файл: `scripts/Show-Abbreviations.exe` (C#) |
| `OPSTAT` | (сервисное) | ОП Status — график статуса операций ПБ в реальном времени. Файл: `scripts/Show-OpStatus.ps1` |
| `PBSTATE` | (сервисное) | ПБ State — индикатор состояния всех фоновых задач и ПБ. **Контракт СТАНДАРТ3**: `--version`/`--help`/`--selftest`/`--json`/`--journal-dir`, единый журнал `Prod\logs\do\Show-ProgressState\`, автотест с проверками. Файл: `scripts/Show-ProgressState.exe` (C#) |
| `PROMTP` | (сервисное) | Промпты — архив промптов OpenCode: просмотр, поиск, копирование; **контракт СТАНДАРТ3**: `--version`/`--help`/`--selftest`/`--json`/`--journal-dir`, единый журнал `Prod\logs\do\Show-Prompts\`, автотест с проверками. Файл: `scripts/Show-Prompts.exe` |
| `REPORTS` | (сервисное) | Отчёты — просмотр и формирование отчётов по задаче. **Контракт СТАНДАРТ3**: `--version`/`--help`/`--selftest`/`--json`/`--journal-dir`, единый журнал `Prod\logs\do\Show-Report\`, автотест с проверками. Файл: `scripts/Show-Report.exe` (C#) |
| `RULES` | (сервисное) | Правила — просмотр бизнес- и технических правил проекта. **Контракт СТАНДАРТ3**: `--version`/`--help`/`--selftest`/`--json`/`--journal-dir`, единый журнал `Prod\logs\do\Show-Rules\`, автотест с проверками. Файл: `scripts/Show-Rules.exe` (C#) |
| `RESTORE` | (сервисное) | Восстановление — диалог восстановления после аварии или удаления антивирусом. **Контракт СТАНДАРТ3**: `--version`/`--help`/`--selftest`/`--json`/`--journal-dir`, единый журнал `Prod\logs\do\Show-RestoreDialog\`, автотест с проверками. Файл: `scripts/Show-RestoreDialog.exe` (C#) |
| `SETUPSEC` | (сервисное) | SetupSecrets — настройка секретов: Sybase, VSS, Jira, OpenCode API, EWS, MCP токены. **Контракт СТАНДАРТ3**: `--version`/`--help`/`--selftest`/`--json`/`--journal-dir`, единый журнал `Prod\logs\do\SetupSecrets\`, автотест с проверками. Файл: `scripts/Setup-Secrets.exe` (C#) |
| `RPTLNCH` | (сервисное) | Show-Report-Launcher — запуск отчёта по задаче. **Контракт СТАНДАРТ3**: `--version`/`--help`/`--selftest`/`--json`/`--journal-dir`, единый журнал `Prod\logs\do\Show-Report-Launcher\`, автотест с проверками. Файл: `scripts/Show-Report-Launcher.exe` (C#) |
| `TSTMSG` | (сервисное) | Show-TestMsg — тестовый диалог; **эталон контракта СТАНДАРТ3**: `--version`/`--help`/`--selftest`/`--json`/`--journal-dir`, единый журнал `Prod\logs\do\Show-TestMsg\`, автотест с проверками. Файл: `scripts/Show-TestMsg.exe` |
| `APPL2STD` | (сервисное) | Show-Appl2Standard — **эталон дизайна СТАНДАРТ2**; контракт СТАНДАРТ3: `--version`/`--help`/`--selftest`/`--json`/`--journal-dir`, единый журнал `Prod\logs\do\Show-Appl2Standard\`, автотест с проверками. Файл: `scripts/Show-Appl2Standard.exe` |
| `DIAGRAMS` | (сервисное) | Show-Diagrams — просмотр диаграмм AIS: Mermaid/SVG/PlantUML/DOT/HTML. **Контракт СТАНДАРТ3**: `--version`/`--help`/`--selftest`/`--json`/`--journal-dir`, единый журнал `Prod\logs\do\Show-Diagrams\`, автотест с проверками. Файл: `scripts/Show-Diagrams.exe` (C#) |
| `RSTBAK` | (сервисное) | Show-RestoreFromBackup — восстановление файлов из бэкапов. **Контракт СТАНДАРТ3**: `--version`/`--help`/`--selftest`/`--json`/`--journal-dir`, единый журнал `Prod\logs\do\Show-RestoreFromBackup\`, автотест с проверками. Файл: `scripts/Show-RestoreFromBackup.exe` (C#) |
| `OPTIMA` | (сервисное) | OPTIMA — рекомендации LLM для текущей спеки: analyze/da/net/check режимы, live-проверка доступности, ValueScore/OvernightScore. **Контракт СТАНДАРТ3**: `--version`/`--help`/`--selftest`/`--json`/`--journal-dir`/`--quiet`/`--no-topmost`, единый журнал `Prod\logs\do\Optima\`, автотест с проверками. Файл: `scripts/Optima.exe` (C#) |
| `GOVTPT` | (сервисное) | GOVT-пульт (GovtPult) — ДО управления службами «города»: табы 10 служб (карточки + действия), «Мои задания», «Архив»; дизайн СТАНДАРТ2 (МОРДА), C# WPF. **Контракт СТАНДАРТ3**: `--version`/`--help`/`--selftest`/`--json`/`--journal-dir`/`--quiet`/`--no-topmost`, единый журнал `Prod\logs\do\Show-GovtPult\`. Файл: `scripts\Show-GovtPult-CS\bin\Release\net6.0-windows\Show-GovtPult.exe` (C#) |
| `LLMANS` | (сервисное) | Show-LLMAnswer — ДО «ОТВЕТ LLM»: показывает вывод LLM для пользователя (ответ последнего прогона `C:\AIS\data\llm\last_answer.md` и полный журнал `C:\AIS\data\llm\last_run.log`), текст только для чтения, выделяется и копируется; замечание GOVT id=18. **Контракт СТАНДАРТ3**: `--version`/`--help`/`--selftest`/`--json`/`--journal-dir`/`--quiet`/`--no-topmost`, единый журнал `Prod\logs\do\Show-LLMAnswer\`, автотест с проверками. Файл: `scripts\Show-LLMAnswer.exe` (C#) |

---

## Использование в промптах

В промптах для LLM используйте короткое имя в квадратных скобках `[NAME]`:

| Пример | Что обозначает |
|--------|----------------|
| `[MORDAS2]` | МОРДА2 (STANDART2) |
| `[MORDAS1]` | МОРДА (STANDART1) |
| `[TASKPLN]` | TaskPlan GUI |
| `[TIMEFIX]` | TimeFIX Calendar |
| `[PRODBTN]` | ПРОД (ProdObr) |
| `[OBJINFO]` | ObjectInfo GUI |
| `[SQLEXP]` | SQL Export |
| `[PBEXP]` | PB Export |
| `[LLMMGR]` | LLM Manager |
| `[ABBRVI]` | Справочник сокращений |
| `[OPSTAT]` | ОП Status |
| `[PBSTATE]` | ПБ State |
| `[PROMTP]` | Управление промптами |
| `[REPORTS]` | Отчёты |
| `[RULES]` | Правила проекта |
| `[RESTORE]` | Диалог восстановления |
| `[SETUPSEC]` | SetupSecrets — настройка секретов |
| `[RPTLNCH]` | Show-Report-Launcher (запуск отчёта) |
| `[APPL2STD]` | Show-Appl2Standard (эталон дизайна СТАНДАРТ2) |
| `[RSTBAK]` | Show-RestoreFromBackup |
| `[LLMANS]` | Show-LLMAnswer (ответ LLM для пользователя) |
| `[OPTIMA]` | OPTIMA — рекомендации LLM |
