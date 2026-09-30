# Отчёт по задаче AS-1892: Коллективная версия ДО DescribeAIS (N4.Rudiment.Team)

**Дата:** 30.09.2026  
**Ведущий:** Чага Владимир  
**Статус:** Готово к приёмке аналитика  
**Сборка:** 09:41:57 (раунд param.ini), exe 154 987 023 байт, SHA256 `BC06CFCE2DD2023AD35978A9DE49576055952D383D5F2F80D669D0023E55F382`, дистрибутивы: `\\servdev\Software\AI\AS-1892\`, `C:\AIS\Tools\N4.Rudiment.Team\`, `Z:\AI\AS-1892\`

---

## Выполненные пункты (4/4)

| № | Пункт | Статус | Детали |
|---|-------|--------|--------|
| 1 | **Журнал изменений** | ✅ Работает | `BtnJournal` → `JournalWindow`: читает `AS_1892_DescribeAIS_ChangeLog` (TOP 3000), фильтры по пользователю/объекту/датам, копирование строк, экспорт CSV. Пользователь подтвердил. |
| 2 | **Защита ручных правок при обновлении данных** | ✅ Работает | - `SavePending`: итоговые значения из `PendingChange.NewApproved/NewStatus` (устойчиво к перезагрузке)<br>- `ApplyPendingToState()`: восстановление `_approvedSet`/`_manualStatus` после `LoadDictionary`<br>- UIA-тест: правка CheckBox → повторный `BtnTestConn` → `ToggleState=1` (правка сохранилась) + статус «Несохранённых изменений: N»<br>- Закрытие: `MessageBox YesNoCancel` (Да/Нет/Отмена) |
| 3 | **Выявление противоречий «Согласовано» + «Используется в АИС»** | ✅ Работает | - Индикатор `ConflictText` (красный): «⚠ Согласовано + Используется в АИС: N»<br>- Кнопка `BtnConflicts` → `ConflictsWindow`: список объектов, причина (`_confirmReason`), кто/когда согласовал (последний `cl_action='set'` из `ChangeLog`), экспорт CSV/копирование<br>- Предупреждение в `DoApproveRows` (ПКМ) и `SavePending` при согласовании used-объектов<br>- Пользователь открыл окно — работает |
| 4 | **Массовое «Согласовано» для перечня** | ✅ Уже есть | ПКМ по выделенным (`Ctrl`/`Shift`) → «✅ Согласовано: установить выделенным» / «❎ Снять выделенным». Пользователь подтвердил, что это покрывает задачу. |

---

## Раунд 30.09.2026 — пустые окна, кнопка «Обновить данные», сервис «Обновить ПО»

| № | Пункт запроса | Статус | Детали |
|---|--------------|--------|--------|
| 1 | **Исправить пустые окна с данными** | ✅ Исправлено | Причина: `settings.json` имел `Verified=true` при пустом `EncryptedPassword` → ДО уходило на «Параметры» без данных. Два источника: (а) `SaveSettings` перезаписывал сохранённый пароль пустой строкой при **выключенной** галочке «Сохранить пароль» (затёрли UIA-тесты); (б) пароль на этой машине не был сохранён. Исправления: `SaveSettings` больше **не стирает** ранее сохранённый шифрованный пароль; при пустом пароле статусная строка подсказывает «Пароль не сохранён…»; на рабочей машине ведущего `settings.json` предзаполнен DPAPI-паролем. **Проверено UIA: «Загрузка завершена», «Всего объектов: 2 из 8586», окна с данными не пустые.** |
| 2 | **Вернуть кнопку «Обновить данные»** | ✅ Работает | `BtnRefresh` снова **доступна участнику** (была отключена как «кнопка ведущего»). Включается после успешного подключения; `Refresh_Click` — реальная загрузка каталога из `galaxy.golden` **без переподключения и без смены вкладки**. UIA: `BtnRefresh Enabled=True`. |
| 3 | **Сервис «Обновить ПО»** (кнопка внизу) | ✅ Работает | Кнопка **«🆕 Обновить ПО»** (`BtnUpdateSoft`, крайняя справа в нижней панели). Путь: проверка новой версии в `\\servdev\Software\AI\AS-1892\` (SHA256 exe) → предложение обновить (или «Установлена последняя версия» с возможностью принудительно) → проверка «не с сетевого диска» → сохранение несохранённых правок (Да/Нет/Отмена) → запоминание «места работы» → запуск обновлятора (отдельный процесс, копия exe в `%TEMP%\AisUpdater`, флаг `--updater task.json`) → ДО с 5 прогресс-барами → закрытие основной программы → копирование файлов → запуск обновлённой версии с `--restore` → восстановление места работы (≤5 с) → закрытие ДО + передача фокуса. |
| 4 | **Цикл обновления с восстановлением места работы** | ✅ Работает | Проверено E2E (smoke): запуск обновлятора `--updater` → копирование файлов (155 МБ) → рестарт `N4.Rudiment.Team` → «Загрузка завершена», «Всего объектов: 2 из 8586», место работы восстановлено (вкладка «Все объекты»), окно прогресса закрыто, фокус передан. |

### Реализация (новые/изменённые файлы раунда)

- `App.xaml` — убран `StartupUri`; `App.xaml.cs` — маршрутизация `--updater <task.json>` / `--restore <файл>`.
- `WorkplaceDto.cs` — DTO «места работы» (вкладка, подвкладки, поиск/фильтр, сортировка, текущая строка активного грида).
- `UpdateTypes.cs` — `TaskInfo` / `RestoreInfo` (задание обновления и восстановления).
- `UpdateWindow.xaml` / `.xaml.cs` — ДО обновлятора: 5 шагов с прогресс-барами, `WaitMainExitAsync` (60 с), копирование с retry (5×200 мс), ожидание маркера восстановления (≤5 с), `SetForegroundWindow` для передачи фокуса.
- `MainWindow.xaml` / `.xaml.cs` — `BtnRefresh` включена; `BtnUpdateSoft` + сервис; `CaptureWorkplace`/`RestoreWorkplace`/`ActiveGrid`/`FindGrid`/`SafeIdx`/`SetIdx`/`TagOf`/`SetTag`/`SetText`/`IsNetworkPath`/`Sha256Of`; `LoadSettings`/`SaveSettings` — пароль не стирается; режим `--restore` (`ApplyRestoreAndMark` + маркер `restore_done_<pid>.marker`); закрытие без вопроса при обновлении.
- `uia_team_update_check.py` (в `Script\`) — диагностика: загрузка данных + активность кнопок.

### Проверка E2E (smoke, 30.09.2026)

1. Запуск Team → авто-подключение по сохранённому паролю → «Загрузка завершена», счётчик «2 из 8586».
2. Кнопки «Обновить данные», «Обновить ПО», «Сохранить изменения» — Enabled.
3. Запуск обновлятора с фиктивным заданием (MainPid=999999, копия exe в `%TEMP%\AisUpdater`) → окно прогресса → копирование → рестарт с `--restore` → данные загружены, окно прогресса закрыто, окно закрыто корректно.

---

## Раунд 30.09.2026 — файл параметров param.ini: дата версии и место работы

Запрос пользователя: «Сделать файл param.ini (формат: секции `[ИМЯ]`, параметры `ИМЯ=ЗНАЧЕНИЕ`), в секциях и параметрах фиксировать дату версии и параметры текущего места работы; запоминать место работы не только при обновлении ПО, но и при закрытии программы; всегда восстанавливать последнее сохранённое место работы при открытии; перестать использовать ДО с прогресс-барами для восстановления места работы (шаг восстановления из окна обновлятора убрать)».

| № | Пункт запроса | Статус | Детали |
|---|--------------|--------|--------|
| 1 | **Файл `param.ini`** рядом с exe | ✅ Работает | Формат: секции `[ИМЯ]` (наименование в квадратных скобках), параметры `ИМЯ=ЗНАЧЕНИЕ`, комментарии после `;`; UTF-8 без BOM. Секции: `[VERSION]` (дата версии `Date`, `Exe`, `Sha256`, `Installed`), `[UPDATE]` (дата версии, `ShareDir`, `ShareExe`, `WaitExitSec=60`, `WaitStartSec=6`), `[WORKPLACE*]` — параметры места работы, в каждой секции параметр `Date` (дата/время записи). Генератор эталона: `Script\make_param_ini.py` (дата и SHA256 берутся из exe). Парсер/сериализатор: `ParamIni.cs` + статический `ParamStore` (основной путь `AppContext.BaseDirectory\param.ini`, резерв `%LOCALAPPDATA%\N4.Rudiment.Team\param.ini`). |
| 2 | **Место работы при закрытии** | ✅ Работает | `MainWindow.Closing` → `SaveWorkplaceToParamIni()` (секции `[WORKPLACE*]` с `Date`). Проверено UIA: закрытие окна → в `param.ini` записаны `[WORKPLACE] Date` и `MainTab` вкладки, на которой была программа. |
| 3 | **Место работы при обновлении** | ✅ Работает | Перед запуском обновлятора `BtnUpdateSoft_Click` явно вызывает `SaveWorkplaceToParamIni()` (вдобавок к записи при закрытии). |
| 4 | **Восстановление при открытии** | ✅ Работает | После успешной `LoadData()` (в `MainWindow_Loaded` и в `BtnTestConn` при первом подключении) — `RestoreWorkplaceFromParamIni()`: читает `[WORKPLACE*]`, применяет (вкладка, подвкладки, поиск/фильтр, сортировка, текущая строка), статус «Место работы восстановлено из param.ini (сохранено …)». Если сохранённого места работы ещё нет (в эталонном файле `Date` пуст) — обычный переход на «Возможно рудименты» → SQL → По типам → Table. Один раз за сессию (флаг `_workplaceRestored`). Проверено UIA: правка `param.ini` (MainTab=3, поиск «ParamINI-TEST») → запуск → вкладка «Версионные копии» активна, поиск восстановлен, статус подтверждает восстановление. |
| 5 | **Убран шаг восстановления из обновлятора** | ✅ Убрано | `UpdateWindow` (обновлятор): больше нет шага «Восстановление места работы», `WaitRestoreAsync`, маркеров `restore_done_*.marker`, запуска с `--restore`; `RestoreInfo` удалён из `UpdateTypes.cs`; `App.xaml.cs` — только `--updater`. Место работы программа восстанавливает сама при открытии. |
| 6 | **param.ini при обновлении НЕ заменяется** | ✅ Реализовано | Обновлятор исключает `param.ini` из копирования (`CopyFiles` фильтрует по имени). После копирования файлов `UpdateParamIniDate(task)` загружает локальный `param.ini`, `VersionInfo.Write(...)` обновляет ТОЛЬКО дату обновления (на дату обновляемой версии `ShareStamp` из сетевого диска) в `[VERSION]`/`[UPDATE]` и сохраняет — секции `[WORKPLACE*]` и остальные параметры остаются нетронутыми. |

### Реализация (файлы раунда)

- `ParamIni.cs` (новый) — парсер/сериализатор INI (секции/параметры/комментарии; `Get/Set/GetInt/SetInt/GetBool/SetBool/HasSection/HasParams/ReplaceSection/RemoveSection/Parse/Compose/Load/Save`, UTF-8 без BOM) + статический `ParamStore` (`PrimaryPath`/`FallbackPath`/`Load`/`Save`/`Header`).
- `WorkplaceDto.cs` — секции `[WORKPLACE]`, `[WORKPLACE_ALL/CONF/UNCONF/VER/GRID]`, `KeyDate="Date"`, методы `WriteTo(ini, stamp)` / `ReadFrom(ini)`.
- `UpdateTypes.cs` — `TaskInfo` (без `Workplace`), `RestoreInfo` удалён; статический `VersionInfo` (секции `VERSION`/`UPDATE`, ключи `Date/Exe/Sha256/Installed/ShareDir/ShareExe/WaitExitSec/WaitStartSec`, `Write/DateOf/ShareDirOf`).
- `App.xaml.cs` — маршрутизация только `--updater`.
- `MainWindow.xaml.cs` — `SaveWorkplaceToParamIni()` (Closing + перед обновлением), `RestoreWorkplaceFromParamIni()` (после `LoadData` в `Loaded` и `BtnTestConn`), `StampLocalVersion()`; `TeamShareDir` читается из `[UPDATE]/ShareDir` param.ini с fallback на константу; `ShareSha` в задании обновлятору.
- `UpdateWindow.xaml.cs` — шаги: ожидание закрытия → копирование (без `param.ini`) → обновление даты в `param.ini` → запуск обновлённой программы → ожидание окна + передача фокуса + закрытие.
- `make_param_ini.py` (новый, `Script\`) — генератор эталонного `param.ini` (комментарии формата + `[VERSION]`/`[UPDATE]` с датой/SHA exe + пустые `[WORKPLACE*]`).
- `uia_team_param_ini_check.py` (новый, `Script\`) — проверка: запись при закрытии, восстановление из файла (вкладка+поиск), возврат к эталону.

### Проверка E2E (param.ini-раунд, 30.09.2026)

1. Запуск → эталонный `param.ini` (без дат `[WORKPLACE]`) → открывается «Возможно рудименты» (вкладка 2), «Загрузка завершена», «2 из 8586».
2. Закрытие окна → в `param.ini` записано: `[WORKPLACE] Date=… MainTab=2` (место работы при закрытии) + секции `WORKPLACE_*`.
3. Правка файла: `MainTab=3`, `[WORKPLACE_VER] SearchText=ParamINI-TEST` → запуск → вкладка «Версионные копии» активна, поиск `ParamINI-TEST`, статус «Место работы восстановлено из param.ini (сохранено …)». **ИТОГ: OK.**
4. Возврат файла к эталону скриптом (даты версии `[VERSION]`/`[UPDATE]` сохраняются).

---

## Дополнительные улучшения

- Убрано очевидное `MessageBox` «Подключение установлено, данные загружены…»
- Переход на вкладку «Возможно рудименты» → SQL → По типам → Table — **только при первом подключении** (`_isFirstConnect`)
- Прогресс-бар (`ShowProgress`) для длительных операций
- Напоминание о несохранённых правках в `StatusDetails` после загрузки
- Pre-commit исключения для UI-тултипов (`pre-commit.allow.txt`)

---

## Изменённые файлы (commit)

```
NEXT/NEXT4/Script/N4.Rudiment.Team/MainWindow.xaml.cs
NEXT/NEXT4/Script/N4.Rudiment.Team/MainWindow.xaml
NEXT/NEXT4/Script/N4.Rudiment.Team/ConflictsWindow.xaml
NEXT/NEXT4/Script/N4.Rudiment.Team/ConflictsWindow.xaml.cs
NEXT/NEXT4/Describe/INSTRUCTION_DEPLOY_TEAM.md        (v3.0, 30.09.2026)
NEXT/NEXT4/Describe/REPORT_AS-1892.md                  (раунд 30.09.2026)
pre-commit.allow.txt
```

Раунд 30.09.2026 (новые файлы):
```
NEXT/NEXT4/Script/N4.Rudiment.Team/App.xaml / App.xaml.cs   (маршрутизация --updater/--restore)
NEXT/NEXT4/Script/N4.Rudiment.Team/WorkplaceDto.cs          (место работы)
NEXT/NEXT4/Script/N4.Rudiment.Team/UpdateTypes.cs           (TaskInfo/RestoreInfo)
NEXT/NEXT4/Script/N4.Rudiment.Team/UpdateWindow.xaml / .xaml.cs (ДО обновлятора, 5 шагов)
NEXT/NEXT4/Script/uia_team_update_check.py                  (диагностика: данные + кнопки)
```

Раунд 30.09.2026, param.ini (новые файлы):
```
NEXT/NEXT4/Script/N4.Rudiment.Team/ParamIni.cs              (парсер INI + ParamStore)
NEXT/NEXT4/Script/make_param_ini.py                         (генератор эталонного param.ini)
NEXT/NEXT4/Script/uia_team_param_ini_check.py               (проверка записи/восстановления)
NEXT/NEXT4/Describe/INSTRUCTION_DEPLOY_TEAM.md              (v3.1, 30.09.2026)
NEXT/NEXT4/Describe/REPORT_AS-1892.md                       (раунд param.ini)
```

---

## Очистка БД

- Удалены 2 артефакта `ChangeLog` 12:01PM (`aissync_start_sync_change`: `approved` set 1→1 / clear 0→0 — значение не менялось, старая версия exe)
- Журнал чистый, `ObjManual`: 1 запись (`om_approved=0`)

---

## Безопасность (подтверждено)

| Местоположение | Пароль |
|----------------|--------|
| `\\servdev\Software\AI\AS-1892\appsettings.json` | **НЕТ** (шаблон, пустые DefaultServer/Login) |
| `C:\AIS\Tools\N4.Rudiment.Team\appsettings.json` | **НЕТ** (копия шаблона) |
| `%LOCALAPPDATA%\N4.Rudiment.Team\settings.json` | **Только здесь** — DPAPI-зашифрованный (`EncryptedPassword`). 30.09.2026 предзаполнен на рабочей машине ведущего (208 символов шифра). Приложение больше не стирает сохранённый пароль при выключенной галочке «Сохранить пароль». |

---

## Дистрибутив

```
\\servdev\Software\AI\AS-1892\
├── N4.Rudiment.Team.exe      # 154 987 023 байт, 30.09.2026 09:41:57 (single-file, сервис «Обновить ПО»)
├── N4.Rudiment.Team.pdb
├── param.ini                 # Файл параметров: [VERSION]/[UPDATE] (дата+SHA exe) + пустые [WORKPLACE*]
├── appsettings.json
├── README.md                 # = INSTRUCTION_DEPLOY_TEAM.md v3.1 (30.09.2026)
├── CHECKLIST.md
├── conn_example.txt
├── ddl_ais1892.sql
└── seed_statuslist.sql
```
То же в `C:\AIS\Tools\N4.Rudiment.Team\` и `Z:\AI\AS-1892\` (SHA-идентичные копии exe, param.ini).

---

## Инструкция

**Мастер-копия:** `C:\AIS\AI\Prod\NEXT\NEXT4\Describe\INSTRUCTION_DEPLOY_TEAM.md` (v3.1, 30.09.2026)  
**В дистрибутиве:** `\\servdev\Software\AI\AS-1892\README.md`

Обновлено в раунде param.ini (30.09.2026, v3.1):
- Раздел 3: в составе дистрибутива — `param.ini`
- Раздел 5: восстановление места работы из `param.ini` при запуске
- Раздел 9.1: сервис «Обновить ПО» без шага восстановления; `param.ini` не заменяется, меняется только дата обновления
- Раздел 9.1.1 (новый): файл параметров `param.ini` — секции, параметры, порядок ведения
- Раздел 9.2: предупреждение о `param.ini` при ручном копировании
- Раздел 10: путь `param.ini`

---

## Следующие шаги (ожидают команды)

1. **Приёмка аналитика** (Сердюков): открыть `\\servdev\Software\AI\AS-1892\N4.Rudiment.Team.exe`, внести правки (Согласовано/СТАТУС), нажать **«💾 Сохранить изменения»** → фактическая запись в `ObjManual` + `ChangeLog`.
2. **GitHub push — задача СНЯТА** (30.09.2026, по решению пользователя): коммиты только локально, отправка в GitHub не планируется.

---

## Знания (MCP)

- `ais-catalog` — сводная запись раунда param.ini (30.09.2026) — сохраняется после завершения раунда (см. ниже).
- `ais-catalog` id=217: сводная запись раунда 30.09.2026 (пустые окна, «Обновить данные», сервис «Обновить ПО»)
- `ais-catalog` id=211: полная точка возобновления с описанием всех 4 пунктов
- `ais-catalog` id=210: предыдущая точка возобновления (до добавления противоречий)

---

**Готово к приёмке.**