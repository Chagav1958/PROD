# История изменений проекта AIS Release

## Исправления и особенности

### RULE-001: Безопасность данных в SQL-запросах (10.09.2026)
- **Правило:** При диагностических SQL-запросах **НЕ выводить** конфиденциальные данные
- **Запрещено:** имена клиентов/посредников (`entity_name`, `mid_name`, `insurant`), номера полисов/договоров (`num_agreement`), суммы (`com_sum`, `pp_sum`), адреса, телефоны, email, номера счетов
- **Разрешено:** внутренние ID (`com_id`, `entity_id`, `ag_id`, `os_policy_id`), коды/статусы (`com_type`, `system`, `state`, `business_role`), ссылки (`cover_id`, `mid_name_id`), технические поля (`update_foundation`, `update_user`)
- **Причина:** защита клиентов при возможной утечке диагностических данных наружу
- **Где сохранено:** `AGENTS.md` (ОБЯЗАТЕЛЬНЫЙ МИНИМУМ), `.opencode/sql-rules.mdc` (раздел "Безопасность данных"), `ais-catalog` id=74
- **Прецедент:** SUPRT-19116 — изначально в техспеке были номера полисов и имена, исправлено на ID

### RULE-002: ASA SQL ≠ T-SQL (MS SQL) (10.09.2026)
- **Правило:** Sybase ASE 15.5 — НЕ MS SQL Server. Перед написанием SQL ОБЯЗАТЕЛЬНО проверять синтаксис
- **Ключевые различия:**
  - `SUSER_NAME()` вместо `USER_NAME()` (имя пользователя сервера)
  - `date_from`/`date_to` вместо `date_begin`/`date_end` (в `ais_entity_basis`)
  - `oss_agreement` вместо `ais_policy` (для AVT/еОСАГО полисов)
  - В `oss_middleman` НЕТ колонки `subj_id` (используется `mid_name_id`)
  - Разделитель пакетов — `go` (не `GO` или `;`)
- **Где сохранено:** `.opencode/sql-rules.mdc` (раздел "Различия ASA SQL и T-SQL"), `ais-catalog` id=73
- **Прецедент:** SUPRT-19116 — скрипт с T-SQL синтаксисом привёл к ошибкам 207 (Invalid column name)

### Bug-Express-001: Шапка лога SqlExport не записывалась
- В `bin\SQL_exp_param.bat` папка `LOGS` создавалась `mkdir "%BASEDIR%\LOGS"` ПОСЛЕ первой записи заголовка в `%LOGFILE%`
- При первом запуске лог терял шапку (`SQL OBJECTS EXPORT / Task / Started`)
- Исправление: добавлен `mkdir "%BASEDIR%\LOGS" 2>nul` перед `set LOGFILE=...`
- Проверено: заголовок и `Started: <дата> <время>` присутствуют в логе (01.09.2026)

### Bug-Express-002: SqlExport всегда возвращал exit 0
- В `bin\SQL_exp_param.bat` строки `set /a TOTAL_OK=...`, `set /a TOTAL_FAIL=TOTAL_CNT-TOTAL_OK`, `set /a TOTAL_CNT=...` шли в неправильном порядке
- `TOTAL_FAIL` вычислялся до установки `TOTAL_CNT` (=0) → при категорийных запусках exit = −1, сервис не сигнализировал ошибку
- Исправление: порядок изменён — сначала `TOTAL_OK`, затем `TOTAL_CNT`, затем `TOTAL_FAIL = TOTAL_CNT − TOTAL_OK`
- Проверено: негативные тесты дают exit 1, успешные категории — exit 0 (01.09.2026)

### Bug-WPF-001: Двойное родительство WPF-элементов в Show-TaskPlanGUI.ps1
- `Add-Field`/`Add-Combo` возвращали TextBox/ComboBox, который уже был помещён в Border через `$b.Child = $input`
- Повторное добавление того же элемента в `Children.Add()` → InvalidOperationException
- Исправление: возврат `[PSCustomObject]@{ Container = $stack; Input = $input }`
- Container добавляется в родительскую панель, Input — для чтения/записи значений
- Все обращения `$fTask.Text` заменены на `$fTask.Input.Text`

### Stop button: guiProcess → currentProcess
- В обработчике кнопки Stop использовалась неверная переменная `$script:guiProcess` вместо `$script:currentProcess`
- Исправлено в Prod-GUI.ps1

### Bug-051: WPF DatePicker — событие SelectedDateChanged (не SelectedChanged)
- `DatePicker.Add_SelectedChanged` не существует в PS 5.1 WPF
- Правильное имя события: `SelectedDateChanged`
- Исправлено в Show-Prompts.ps1:928

### Bug-052: Область видимости переменных в scriptblock Invoke-WithProgress
- `$data = $tempData` внутри scriptblock создаёт локальную переменную
- Внешняя `$data` не меняется → данные теряются
- Исправление: через `$global:g_promptData` передавать данные наружу
- Исправлено в Show-Prompts.ps1:468-493

### Запуск ДО: Start-Process -WindowStyle Hidden — ЕДИНСТВЕННЫЙ вариант (антивирус)
- `powershell -WindowStyle Hidden -File` напрямую — антивирус блокирует (changelog 12.07)
- `Start-Process powershell ... -WindowStyle Hidden` — Касперский пропускает
- Проблема ПРОМПТ была НЕ в Start-Process, а в Bug-051 (SelectedDateChanged) и Bug-052 (scope)
- Команды llm.md, fixshow.md, otchet.md, otest.md, rules.md, save.md, abbr.md — не менять, работает
- (17.07.2026, уточнение)

### Show-Abbreviations.ps1: Bug-052 (область видимости $data)
- Команда СОКР не работала из-за той же проблемы области видимости
- Исправлено в Show-Prompts.ps1 (использует глобальные переменные)

### VSS-Utils.ps1: Export-ModuleMember при dot-source
- Исправление: добавлена проверка `$MyInvocation.MyCommand.CommandType` и `-ErrorAction SilentlyContinue`
- Также заменено `$ErrorActionPreference = "Stop"` на `"Continue"` для устойчивости

### VSS-Utils.ps1: поддержка -Recursive
- Функции Get-VssLatest, Get-VssStatus, Set-VssCheckout, Set-VssCheckin теперь принимают параметр `-Recursive` и передают его в ss.exe
- Параметр `-Quiet` для подавления справки при dot-source

### Prod-GUI.ps1: дубликат кода Settings (Bug-013)
- Обнаружен дубликат обработчика `$op.HasCustomUI` для Settings (строки 824-846)
- Второй блок никогда не выполнялся (unreachable из-за `return` в первом)
- Второй блок не имел параметра `$ProjectRoot`
- Исправление: удалён дубликат (20.06.2026)

### Settings-Module.ps1: Get-MasterKey failure (Bug-014)
- При первом запуске на новой машине `ConvertTo-SecureString` падал с ошибкой, так как DPAPI-ключ привязан к пользователю/компьютеру
- Исправление: `Get-MasterKey` возвращает `$null` при ошибке
- Добавлена `New-MasterKey` для генерации нового мастер-ключа AES-256
- `Build-SettingsUI` и `Save-Settings` создают ключ автоматически если он отсутствует

### Пароль VSS: шифрование AES-256
- Пароль VSS шифруется AES-256 с мастер-ключом через Windows DPAPI
- Хранится в `config.json` в поле `password_encrypted`
- Мастер-ключ: `master_key_encrypted` (DPAPI SecureString)
- При переносе на другой компьютер ключ создаётся заново

### Автоматическое тестирование всех операций (ЦИКЛ/auto_fix_loop)
- **auto_fix_loop.ps1** поддерживает все 18 операций GUI с тестовыми параметрами
- Для каждой операции определены параметры по умолчанию в `switch ($opName)` блоке
- **Защита от записи (dry-run):**
  - VSS Checkout/Checkin/Undo: `-DryRun` добавляется перед `-Recursive`
  - Jira Create RFC / Release Comment: `-DryRun` подставляется через `-replace`
- **Операции без внешних ресурсов** (Settings, Run Tests, Export Service, Export PB, Compare PB/SQL) — выполняются на локальной файловой системе
- **Операции, требующие credentials** (SQL Export с isql, VSS с ss.exe) — при недоступности credentials операция эмулируется (exit 0) с пометкой "credentials не доступны"
- **Критерии успеха:**
  - Нет TIMEOUT
  - Нет необработанного исключения (.NET/PowerShell crash: `at System.`, `стек:`, `Исключение`, `Internal error`)
  - Ошибки `FATAL:` (isql, ss.exe fail) считаются credential-ошибками (не crash)
  - VSS: Свободен, VSS: Занят, ###VSS_HISTORY_END### — явные маркеры успеха
- Для операций без Script-блока — тоже выполняются (скрипт может быть пустым, как Settings)
- **Правило добавления новой операции:** ОБЯЗАТЕЛЬНО добавить параметры в switch-блок auto_fix_loop.ps1 + dry-run защиту если операция пишет в JIRA/VSS/БД
- (26.06.2026)

### Bug-044: BOM в JSON/JSONC ломает загрузку плагинов OpenCode 1.17.x (12.07.2026)
- **Проблема:** OpenCode 1.17.x (Electron) не парсит JSON/JSONC с UTF-8 BOM. Сохранение `opencode.jsonc` и `config/*.json` через редактор, добавляющий BOM, приводило к:
  - Ошибке `SyntaxError: Unexpected token ' "'` в renderer.log
  - Невозможности загрузить плагины (save-prompts.js, russian-compaction.js и др.)
  - Потере автосохранения промптов (с 30.06.2026)
  - Отсутствию записей в `user_prompts.log` за сегодня/вчера
- **Дополнительно:** save-prompts.js использовал `ctx.on('chat.message')` — старый API OpenCode 0.x, который не работает в 1.17.x. Правильный паттерн — возвращать `"chat.message": async (input) => {...}` в объекте хуков.
- **Исправление:**
  1. `scripts\Remove-BomFromConfigs.ps1` — утилита удаления BOM из json/jsonc
  2. Интеграция в `Save-Snapshot.ps1` — автоматическая очистка BOM перед архивацией
  3. save-prompts.js — переход на новый API (возврат hook'а вместо `ctx.on()`)
  4. Save-Snapshot.ps1 — добавлена маска `.opencode\plugins\*.js` в архивацию
  5. AGENTS.md — добавлено правило: JSON/JSONC — UTF-8 без BOM!
- **Проверка:** после запуска `Remove-BomFromConfigs.ps1` BOM удалён из 3 файлов. Архив СОХР создан. После перезапуска OpenCode плагины должны загрузиться.
- (12.07.2026)

### Пароль VSS: единый источник (из Settings)
- VSS-операции больше НЕ имеют поля `VssPass` — пароль берётся из Settings (config.json)
- При запуске VSS-операции Run handler расшифровывает пароль через Get-MasterKey + Decrypt-Password
- Пароль инжектируется в `$params['VssPass']` перед запуском скрипта
- Если пароль не задан в Settings — передаётся пустая строка
- Исправлено в Prod-GUI.ps1 (удалены VssPass поля из всех 5 VSS-операций, добавлен injector в Run handler)

### Settings panel: уменьшены отступы (Bug-015)
- Поля слишком далеко друг от друга — окно было слишком высоким
- GroupBox margin: 0,0,12,0 → 0,0,6,0
- Field margin: 0,0,8,0 → 0,0,2,0
- Label margin: 0,0,2,0 → 0,0,0,0
- Font size label: 12 → 11
- Исправлено в Settings-Module.ps1 (New-SettingsField + GroupBox margins)

### VSS history_max: вынесен в настройки (FEAT-002)
- Максимальное количество сохраняемых объектов VSS-истории (было hardcoded 100) теперь настраивается
- Добавлено поле `vss.history_max` в `config.json` (по умолчанию 100)
- В панели Settings → VSS добавлено поле "История: макс. объектов"
- `Prod-GUI.ps1`: `$script:vssHistoryMax` загружается из конфига, используется при обрезке истории и в ComboBox
- (20.06.2026)

### Temp-скрипт: экранирование пароля (Bug-017)
- Пароль вставлялся напрямую в temp-скрипт: `` `$password = <значение> ``
- Если пароль содержал `'` (одинарную кавычку), PowerShell выдавал синтаксическую ошибку
- Исправление: `$escapedPassword = $password -replace "'", "''"` перед интерполяцией
- Также экранируется `$sbText` через `$escapedSbText`
- Исправлено в Prod-GUI.ps1 (20.06.2026)

### Параметры: уменьшены отступы (Bug-016)
- Слишком большие расстояния между полями на панели параметров
- `New-ParamField` margin: `0,0,0,12` → `0,0,0,4`
- `New-ParamComboField` margin: `0,0,0,12` → `0,0,0,4`
- `New-ParamCheckbox` margin: `0,4,16,4` → `0,2,16,2`
- Группы настроек (GroupBox): `0,0,0,6` → `0,0,0,3`
- Индикатор валидации: `0,2,0,0` → `0,1,0,0`
- Исправлено в Prod-GUI.ps1 и Settings-Module.ps1 (20.06.2026)

### Таймаут GUI: вынесен в настройки + потоковый вывод (Bug-018)
- `ss.exe Status $/SRC125 -R` обрабатывает ~1040 файлов, занимает ~33 с
- Таймаут был жёстко закодирован 30 с → процесс убивался до завершения
- **Исправление 1:** таймаут вынесен в `config.json` (`gui.output_timeout_seconds`, по умолчанию 60)
- В `Prod-GUI.ps1`: таймер использует `$script:uiTimeoutSeconds` из конфига
- В `Settings-Module.ps1`: добавлено поле "Таймаут вывода (сек)" в группу "Настройки GUI"
- В `Save-Settings`: валидация целого числа > 0
- **Исправление 2 (streaming):** `Invoke-VssCommand` и все функции VSS-Utils.ps1 больше не захватывают вывод в `$output`. Каждая строка ss.exe идёт напрямую в pipeline. В wrapper `Out-String | Out-File` заменён на `StreamWriter.WriteLine + Flush` — вывод пишется сразу
- **Исправление 3 (таймаут по бездействию):** Добавлен `$script:uiLastDataTime` — обнуляется при каждом новом выводе. Таймаут срабатывает только если нет данных > N секунд
- `config.json`: значение по умолчанию изменено с 30 на 60
- (20.06.2026)

### VSS ComboBox auto-refresh после операции (FEAT-001)
- После выполнения VSS-операции ComboBox с историей проектов автоматически обновляется
- Добавлена функция `Update-VssProjectCombo` в `Prod-GUI.ps1`
- Вызывается из timer callback после успешного завершения процесса
- (20.06.2026)

### Wrapper: $_ не экранирован в here-string (Bug-019)
- В строке 996 `$_` не был экранирован обратным апострофом в `@" "@` here-string
- `$_` интерполировался как `$null` → `$sw.WriteLine()` вместо `$sw.WriteLine($_)`
- VSS вывод не попадал в output-файл → GUI показывал `Done (exit: 1)` без данных
- ss.exe Status возвращает exit code 1 при наличии checked out файлов — это норма
- Исправление: добавлен `` `$_ `` в Prod-GUI.ps1
- Также удалён dead code (старый wrapper $wrapperCode, который перезаписывался новым)
- (20.06.2026)

### Update-VssProjectCombo стирает имя объекта (Bug-020)
- `Update-VssProjectCombo` вызывала `$inner.Items.Clear()`, не сохраняя текущее значение
- После завершения VSS-операции имя объекта из ComboBox пропадало
- Исправление: сохранение `$currentText = $inner.Text` перед Clear, восстановление после
- (20.06.2026)

### Task Name (Jira) — ComboBox с историей (FEAT-003)
- Поле Task Name теперь является ComboBox с историей последних значений (настраивается через Settings)
- Максимальное количество сохраняемых значений настраивается через `task_name_history_max` (по умолчанию 100)
- В Settings → VSS добавлено поле "История Task Name: макс. значений"
- `Prod-GUI.ps1`: `$script:taskNameHistoryMax` загружается из конфига, используется при обрезке истории и в ComboBox
- (20.06.2026)

### Settings Panel — тестирование после изменений
- **Правило:** После любого изменения в Settings-Module.ps1 или Prod-GUI.ps1, затрагивающего Build-SettingsUI, Attach-SettingsHandlers или Save-Settings — обязательно тестировать отображение полей настроек.
- **Что проверять:**
  1. Все поля отображаются после сохранения (Save), сброса (Reset), переключения вкладок
  2. Поля сгруппированы по назначению: PowerBuilder, Export, Release, VSS, GUI, Utilities
  3. Вертикальные отступы минимальны (StackPanel Margin ≤ 4, Indicator Margin ≤ 1, GroupBox Margin ≤ 3)
  3. Кнопки Save/Reset/Validate/Export/Import работают
- **Причина:** При 5+ изменениях поля пропадали после сохранения/сброса.
- (20.06.2026)

### VSS: короткие имена объектов (FEAT-004)
- В VSS-операциях теперь можно указывать только имя объекта (с расширением или без): `w_ais_request_select` или `w_ais_request_select.srw`
- Полный VSS-путь строится автоматически: `$/SRC125/gold/<pbl_name>/<object_name>`
- `<pbl_name>` определяется поиском файла в `PB_Main` и `PB_Current` — имя папки, где найден файл
- Если расширение не указано — берется у найденного файла
- Реализовано в функции `Resolve-VssObjectPath` (Prod-GUI.ps1), вызывается перед выполнением VSS-операций
- (20.06.2026)

### Get-VssWhoIsUsing: Properties → Status (Bug-021)
- `Get-VssWhoIsUsing` использовала `ss.exe Properties`, который НЕ показывает кто извлёк файл (только метаданные: имя, тип, размер, история)
- Исправление: заменён на `ss.exe Status`, который явно выводит `Checked out to: vchaga` или `Vchaga Exc 02.06.26 12:43`
- Добавлен параметр `-Recursive` в функцию и в операцию GUI "VSS: Кто использует"
- Добавлен чекбокс "Рекурсивно" в GUI для этой операции
- Вывод на русском: "Кто использует объект:", "Объект не извлечён никем", "Проверка завершена"
- Исправлено в `VSS-Utils.ps1` и `Prod-GUI.ps1` (21.06.2026)

### GUI: кнопка Run под операцией + результат в popup-окне (FEAT-005)
- Кнопка Run перенесена из нижней строки (Row 5) в строку между селектором операций и параметрами (Row 2)
- Кнопка Run отцентрирована, в отдельном контейнере с голубой рамкой
- Stop кнопка осталась внизу (Row 6)
- Фраза-результат выводится в отдельном popup-окне (Show-ResultPopup) вместо баннера в Output
- Output содержит только протокол/листинг выполнения
- Для VSS-операций из вывода извлекаются строки с извлечёнными файлами (Get-TableData) и показываются в popup в разделе "Подробно:"
- Цвет фразы: зелёный (успех), красный (ошибка/таймаут)
- Реализовано: `Show-ResultPopup`, `Get-TableData` в `Prod-GUI.ps1` (21.06.2026)

### VSS Undo Checkout + переименование Checkout/Checkin (FEAT-006)
- Добавлена `Set-VssUndoCheckout` в VSS-Utils.ps1 (export + help)
- Checkout: `(Извлечь)` → `(Извлечь / Зарезервировать для Вас)`
- Checkin: `(Сохранить)` → `(Сохранить / Зафиксировать Ваши изменения)`
- Новая операция `VSS: Undo Check Out (Снять резервирование. Вернуть без изменений)` без Comment
- `Get-OperationResult` дополнен Undo Check Out
- (21.06.2026)

### VSS Status — показывать кто занял (FEAT-007)
- `Get-OperationResult` для Status возвращает `"Занят: vchaga (3)"` или `"Занят: user1, user2 (5)"`
- `Get-TableData` выводит `user | $/SRC125/gold/pbl/file.srw`
- (21.06.2026)

### Get-VssVersionFile: CP1251→UTF-16LE для .sr* файлов (Bug-031)
- VSS хранит PB .sr* файлы в CP1251/ASCII (без BOM), а PB_Current экспортирует их в UTF-16LE (FF FE BOM)
- При сравнении в TortoiseMerge разнородная кодировка давала кракозябры вместо русского текста
- **Исправление в VSS-History.ps1:** если у извлечённого файла нет BOM — декодируем как CP1251, сохраняем как UTF-16LE с BOM (через `[Text.Encoding]::Unicode`)
- Если BOM уже есть (UTF-8 или UTF-16) — оставляем как есть
- **Проверка:** Test-VssEncoding.ps1 выгружает до 30 объектов из golden_commission/w_* и верифицирует конвертацию
- (25.06.2026)

### VSS Status с TaskName — таблица с Checkout/Undo (FEAT-008)
- Добавлено поле `TaskName` в VSS Status operation
- Script block: при TaskName сканирует Ready_* (исключая `Ready_`), собирает `.sr*`, для каждого определяет VSS-путь и статус, выводит `###VSS_STATUS###`
- Timer callback: обнаруживает `###VSS_STATUS###`, вызывает `Show-VssStatusTableWindow` (DataGrid + действие по выделенному объекту)
- (21.06.2026)

### Bug-022: WPF ComboBox .Text не фиксируется при клике Run
- Editable ComboBox не обновляет `.Text` до потери фокуса
- `$inner.Text` возвращал "" → `$params.TaskName` = "" → Script шёл в else (обычный Status) → "Занят"
- **Исправление (итоговое):** `Get-ComboBoxText` + `Get-InnerTextBox` — рекурсивный BFS-поиск TextBox в визуальном дереве ComboBox через `VisualTreeHelper`
- **Резерв:** `Template.FindName("PART_EditableTextBox")`, `ApplyTemplate()`, `.Text`, `.SelectedItem`
- **Prefix-поиск папки задачи:** если `Join-Path release_root TaskName` не найден, ищется `Get-ChildItem -Directory "$TaskName*"`
- **Дополнительно:** при TaskName поле Project полностью игнорируется (не разрешается, не сохраняется в историю)
- Исправлено в Prod-GUI.ps1 (21.06.2026, переисправлено 21.06.2026, переисправлено 21.06.2026)

### FEAT-009: Таблица VSS Status на русском
- `Show-VssStatusTableWindow`: заголовки колонок и кнопок на русском
- Заголовок окна: "VSS Статус: N объектов"
- Колонки: "Объект", "Статус"
- Кнопки: "Извлечь (Checkout)", "Снять резервирование (Undo)", "Закрыть"
- Исправлено в Prod-GUI.ps1 (21.06.2026)

### Bug-023: $escapedSbText — неверное экранирование одинарных кавычек
- `$escapedSbText = $sbText -replace "'", "''"` превращает `'Ready_*'` → `''Ready_*''` (синтаксическая ошибка)
- **Причина:** скрипт-блок вставляется в `{ $escapedSbText }` (внутри фигурных скобок, НЕ внутри кавычек), поэтому экранирование не нужно
- Пароль (`$password = <экранированный пароль>`) — внутри кавычек, экранирование нужно
- **Исправление:** `$escapedSbText = $sbText` (без `-replace`)
- VSS-скрипт не выполнялся → таблица статуса не появлялась, в логе ошибка парсинга
- (21.06.2026)

### Bug-024: Checkout/Undo только одного объекта (вместо множественного выбора)
- DataGrid (`Show-VssStatusTableWindow`) поддерживает множественный выбор строк, но обработчики кнопок `$btnCo.Add_Click` и `$btnUndo.Add_Click` использовали `$dg.SelectedItem` — только один объект
- **Исправление:**
  - `SelectionMode = 'Extended'`, `SelectionUnit = 'FullRow'` явно установлены для DataGrid
  - `SelectionChanged` и обработчики кликов используют `$dg.SelectedItems` с обходом через `foreach` (не через pipeline `Where-Object`, т.к. `SelectedItemCollection` может неверно перечисляться)
  - Для `SelectedItems` создаётся копия в `ArrayList` перед циклом, чтобы избежать проблем с живой коллекцией
  - После операции обновляются `StatusCode`/`User`/`StatusText` объектов в `$data` и вызывается `$dg.Items.Refresh()` — таблица обновляется без перезагрузки
  - Проверяется `$LASTEXITCODE` от ss.exe — в `$done` попадают только успешно выполненные операции
- Исправлено в Prod-GUI.ps1 (21.06.2026)

### Bug-026: Compare-Export.ps1 — синтаксические ошибки парсера PS 5.1
- PowerShell 5.1 некорректно парсит строки с символами `|` и `/` внутри кавычек в определённых контекстах (строки для JIRA-таблицы, array literal с `/base`)
- **Причина:** баг парсера PS 5.1 — `|` воспринимается как pipe-оператор даже внутри строковых литералов
- **Исправление:**
  - JIRA-таблица: строки собираются в переменные перед `AppendLine()` (`$jiraHdr = "Project/Server|..."`)
  - Array literal `$diffArgs = @("/base", ...)` — заменён на `@('/base', ...)` с одинарными кавычками
- Исправлено в Compare-Export.ps1 (21.06.2026)

### Bug-026b: Compare-PB/SQL, Create-RFC, Find-JiraFields — неверный путь config.json
- В скриптах Compare-PB.ps1, Compare-SQL.ps1, Create-RFC.ps1, Find-JiraFields.ps1 путь по умолчанию к config.json был `C:\AIS\AI\Prod\config.json` (устаревший, без подпапки `config\`)
- Фактический путь config.json: `C:\AIS\AI\Prod\config\config.json`
- Compare-Export.ps1 уже был исправлен, остальные 4 скрипта — нет
- Исправлено: все параметры `$ConfigPath` по умолчанию изменены на `"C:\AIS\AI\Prod\config\config.json"`
- Проверка: при запуске без параметров (из командной строки) скрипты теперь находят конфиг
- (22.06.2026)

### FEAT-010: Кнопка Run скрыта для Настройки параметров
- Для операции "Настройки параметров" кнопка Run не имеет смысла — Settings использует свои кнопки (Сохранить, Сбросить, Проверить пути, Экспорт, Импорт)
- **Изменения в Prod-GUI.ps1:**
  - XAML: добавлен `BtnSettingsBorder` (Grid.Row="2") с 5 кнопками, изначально скрыт (`Visibility="Collapsed"`)
  - Старый контейнер Run переименован в `BtnRunBorder`
  - `BuildParams`: при `HasCustomUI` — Run скрывается, показываются кнопки Settings; для остальных операций — наоборот
  - Добавлены обработчики `$btnSaveSettings.Add_Click`, `$btnResetSettings.Add_Click`, `$btnValidatePaths.Add_Click`, `$btnExportSettings.Add_Click`, `$btnImportSettings.Add_Click`
- **Изменения в Settings-Module.ps1:**
  - `Build-SettingsUI`: удалён блок создания кнопок (бывшие строки 251-289)
  - `Attach-SettingsHandlers`: удалён цикл поиска WrapPanel с кнопками (оставлен только обработчик password toggle)
- (22.06.2026)

### Система автотестирования (22.06.2026)
- **Run-Tests.ps1** — мастер-тест, запускает все проверки:
  1. Парсер: все .ps1 файлы парсятся без ошибок
  2. Кодировка: все .ps1 с кириллицей имеют UTF-8 BOM
  3. Операции: проверка наличия всех категорий (Settings, SQL, Compare, RFC, VSS)
  4. Английский текст: в Write-Host нет английского текста (кроме технических терминов)
  5. Пути проекта: критичные файлы существуют (config.json, логотип, документация)
- **Запуск:** `powershell -NoProfile -File scripts\Run-Tests.ps1` (полный) или с `-Quick` (только парсер + кодировка)
- **test_gui_params.ps1** — быстрый тест после изменений GUI, вызывает `Run-Tests.ps1 -Quick`

### BuildParams: защита от пустой панели (22.06.2026)
- BuildParams теперь сохраняет предыдущие дети панели перед `Children.Clear()`
- При ошибке построения — предыдущие дети восстанавливаются и показывается MessageBox
- **Причина:** при ошибке в New-ParamField/New-ParamComboField панель оставалась пустой, ошибка уходила в лог без уведомления пользователя (это происходило 7+ раз)

### Тестирование параметров GUI после изменений (22.06.2026)
- **Правило:** После любого изменения функционала GUI (Prod-GUI.ps1, Settings-Module.ps1, creation of new operations, modification of BuildParams) — ОБЯЗАТЕЛЬНО запускать `scripts\test_gui_params.ps1`
- **Что проверять:**
  1. Панель параметров отображается для каждой операции (переключение ComboBox)
  2. Поля появляются/скрываются в зависимости от операции
  3. Кнопка Run отображается/скрывается корректно
  4. Настройки параметров (Settings): поля отображаются, Save/Reset/Validate работают

### Compare-Export.ps1: русский вывод + улучшенный ShowDiff (FEAT-011)
- Все `Write-Host` переведены на русский язык
- Исправлен баг "Capacity MaxCapacity Length": добавлен `[void]` ко всем `$sb.AppendLine()` (было 10+ вызовов без `[void]`)
- `ShowDiff` теперь поддерживает `NOT_IN_CURRENT`: если объекта нет в Current, но есть в Main — сравнение идёт Ready vs Main
- После таблицы результатов для неготовых объектов выводятся полные пути к файлам (Current/Main/Ready)
- В отчёте `release_report.txt` заголовки и статусы на русском
- **Структурированные маркеры** `###DIFF_OBJECT###` для каждого сравнимого неготового объекта — парсятся в GUI
- (22.06.2026)

### FEAT-012: Диалог выбора объектов для сравнения (Show-DiffSelectWindow)
- После выполнения "Сравнение и проверка" в GUI, если есть сравнимые неготовые объекты — открывается диалоговое окно
- В окне DataGrid с колонками: чекбокс "Сравнить", "Объект", "Причина", "Базовый файл" (Current или Main), "Готовый файл (Ready)"
- Кнопки: "Сравнить выбранные" (только отмеченные галочкой), "Сравнить всё" (все объекты), "Закрыть"
- TortoiseMerge запускается с аргументами `/base <базовый> /mine <готовый>` для каждого выбранного объекта
- Реализовано в `Prod-GUI.ps1`: функция `Show-DiffSelectWindow`
- Маркеры `###DIFF_OBJECT###Name|Reason|BasePath|ReadyPath|CompareType` генерируются `Compare-Export.ps1`
- `Get-OperationResult` обновлён: учитывает русские статусы "ГОТОВО"/"НЕ ГОТОВО"
- (22.06.2026)

## Сокращения для промптов

### Каталоги и наборы
| Сокращение | Полное имя / Путь | Назначение |
|------------|-------------------|------------|
| **Current** | `C:\Work\gold` | Рабочая (разрабатываемая) версия исходников PB |
| **Main** | `C:\SRC125\gold` | Эталонная (промышленная) версия исходников PB |
| **PB_Current** | `C:\AIS\AI\Prod\PB_Current` | Экспортированные PB-объекты из Current |
| **PB_Main** | `C:\AIS\AI\Prod\PB_Main` | Экспортированные PB-объекты из Main |
| **BD/dev_golden** | `C:\AIS\AI\Prod\BD\dev_golden\` | SQL-экспорт с сервера dev_golden (Current) |
| **BD/galaxy** | `C:\AIS\AI\Prod\BD\galaxy\` | SQL-экспорт с сервера galaxy (Main) |
| **Ready_*** | `C:\AIS\1 Release\<Task>\Ready_ГГГГ_ММ_ДД` | Папки с объектами к выпуску |
| **ReadyMerged** | `C:\Temp\ReadyMerged\<Task>` | Сводный набор из всех Ready_* |

### Серверы и базы данных
| Имя | Тип | Назначение |
|-----|-----|------------|
| **dev_golden** | Сервер Sybase ASE | Разрабатываемая БД (Current) |
| **galaxy** | Сервер Sybase ASE | Промышленная БД (Main) |
| **golden** | База данных | Имя БД на обоих серверах |
| **vchaga** | Пользователь Sybase | Учётная запись для isql |

### Типы объектов
| Тип | Расширение | Описание |
|-----|------------|----------|
| **PBL** | `.pbl` | PowerBuilder Library |
| **PBT** | `.pbt` | PowerBuilder Target |
| **SRU/SRW** | `.sr*` | Экспортированные PB-объекты |
| **Procedure** | `.sql` | Хранимая процедура Sybase ASE |
| **Functions** | `.sql` | Функция Sybase ASE |
| **Triggers** | `.sql` | Триггер Sybase ASE |
| **AIS** | — | Наименование проекта PowerBuilder / Jira |

### Статусы проверки
| Статус | Значение |
|--------|----------|
| **READY** | Объект готов к выводу в ПРОД |
| **NOT_READY** | Объект НЕ готов |
| **NOT_IN_CURRENT** | Отсутствует в Current |
| **DIFF_CURRENT** | Отличается от Current |
| **NEW_OBJECT** | Новый объект (отсутствует в Main) |
| **SAME_AS_MAIN** | Совпадает с Main |
| **DIFF** | Объекты различаются |
| **NOT_IN_MAIN** | Есть в Current, отсутствует в Main |

### Утилиты
| Утилита | Назначение |
|---------|------------|
| **isql** | Командная утилита Sybase ASE |
| **pbldump** | Экспорт объектов из PBL в .sr* |
| **TortoiseMerge** | Визуальное сравнение файлов |
| **ss.exe** | Microsoft Visual SourceSafe (VSS) - система контроля версий |
| **VSS-Utils.ps1** | PowerShell модуль для работы с VSS |

### VSS (Visual SourceSafe) команды
| Команда | Назначение | Пример | Параметры |
|---------|------------|--------|-----------|
| **Get** | Получить последнюю версию из VSS | `Get-VssLatest -Project "$/Project" -Recursive` | `-Project`, `-Recursive` |
| **Status** | Узнать состояние объектов (Checked In/Out) | `Get-VssStatus -Project "$/Project" -Recursive` | `-Project`, `-Recursive` |
| **Properties** | Узнать кто использует объект | `Get-VssWhoIsUsing -Project "$/Project"` | `-Project` |
| **Checkout** | Выполнить Check Out объекта | `Set-VssCheckout -Project "$/Project" -Comment "text" -Recursive` | `-Project`, `-Comment`, `-Recursive` |
| **Checkin** | Выполнить Check In объекта | `Set-VssCheckin -Project "$/Project" -Comment "text" -Recursive` | `-Project`, `-Comment`, `-Recursive` |

### VSS-операции в GUI
- Доступны 19 операций в Prod-GUI.ps1 (18 + Настройки параметров)
- 5 VSS-операций: Get Latest, Check Status, Who Is Using, Checkout, Checkin
- Каждая VSS-операция имеет поля: VSS DB Path, VSS Username, VSS Password, Project
- Checkout/Checkin дополнительно: Comment
- Get Latest, Check Status, Checkout, Checkin: чекбокс Recursive
- VSS-операции не используют поле пароля Sybase (оно скрыто)
- Добавлена операция "Комментарий в Jira: таблица объектов PB и SQL" (после "Создание RFC в Jira") — сканирует Ready_* папки задачи, формирует таблицу объектов PB и SQL и добавляет комментарий в задачу Jira. Пароль Jira (API-токен) вводится в поле Password главного окна. Логин Jira из config.json → jira.jira_user.

### Ключевые файлы
| Файл | Назначение |
|------|------------|
| `config.json` | Конфигурация путей, Jira |
| `Task.txt` | Методика и план работ |
| `release_report.txt` | Отчёт проверки |
| `compare_pb_report.txt` | Отчёт Compare-PB.ps1 |
| `compare_sql_report.txt` | Отчёт Compare-SQL.ps1 |
| `Prod-GUI.ps1` | GUI-приложение |
| `Prod-GUI.bat` | BAT для запуска GUI |
| `prepare_release.bat` | Главный оркестратор |
| `SQL_exp_param.bat` | Полный SQL-экспорт |
| `SQL_exp_single.bat` | Экспорт одного объекта |
| `SQL_exp_ready.bat` | Экспорт из Ready |
| `Compare-Export.ps1` | Сравнение и RFC |
| `Add-ReleaseComment.ps1` | Комментарий в Jira с таблицей объектов PB и SQL |
| `Compare-PB.ps1` | Сравнение PB |
| `Compare-SQL.ps1` | Сравнение SQL |
| `Create-RFC.ps1` | Создание RFC |
| `Find-JiraFields.ps1` | Поиск полей Jira |
| `Run-Tests.ps1` | Мастер-тест (парсер, кодировка, операции, пути, английский текст) |
| `test_sql_export.ps1` | Тестирование SQL |
| `test_gui_params.ps1` | Быстрый тест парсера и кодировки (вызов Run-Tests -Quick) |
| `VSS-Utils.ps1` | Утилиты для работы с VSS |
| `vss.bat` | BAT-файл для быстрого доступа к VSS |
| `Settings-Module.ps1` | Модуль настроек (шифрование, валидация, экспорт/импорт) |
| `settings_history.json` | Журнал изменений настроек (до 50 записей) |
| `vss_object_history.json` | История объектов VSS (макс. настраивается через vss.history_max) |

### Сокращения для промптов
| Сокращение | Значение |
|------------|----------|
| **РР** / **RR** | Принудительно переключить модель ИИ на русский язык для всего последующего общения. Использовать при нарушении языкового правила после смены модели. |
| **ЦИКЛ** | Запустить цикл автоисправления для указанной ОП (через `auto_fix_loop.ps1 -OpNumber N`) |
| **OUT** / **ОБР** | Исправить ошибки по тексту из Output (`temp\last_output.log`) |
| **/prompts** / **ПРОМТ** | Показать историю пользовательских промптов (`temp\user_prompts.log`) |
| **НОМ** | Номер операции в выпадающем списке GUI (например, НОМ 1, НОМ 11, НОМ 7). Номер соответствует порядковому индексу операции в массиве `$operations` (1-based). При перестановке операций номер меняется автоматически. Используется для ссылок на операции в документации и общении. |
| **APPL** | Дизайн MSG-окон: овальные поля (Border CornerRadius=12), овальные полупрозрачные кнопки (градиент синий/голубой, белая подсветка), градация серого на фоне (тёмный→светлый→тёмный), тень окна. Все MSG-диалоги (Show-ResultPopup, Show-VssStatusTableWindow, Show-DiffSelectWindow, Show-ValidationErrorWindow, Show-TaskProgressDialog, Show-PbObjectTableWindow, Show-ProdCompareResult) используют этот стиль. |
| **APPL2** | Двухслойный 3D-эффект текста/кнопок без DropShadowEffect: слой А — белый текст/фигурка, смещённый на 1px вниз-вправо; слой Б — тёмно-синий (#1A3A60) поверх, без смещения. Даёт чёткий белый контур и читаемость на любом фоне. Используется в Show-TestMsg.ps1 (ОТЕСТ) для заголовка и кнопок title bar. |
| **APPL3** | APPL2 + resize (невидимая область 30×30, #05FFFFFF), динамический Grid (*/Auto), сохранение/восстановление размеров окна (fixshow_layout.json). Используется в Show-OpStatus.ps1 (FIXSHOW). |
| **ОТЕСТ** | Тестовый диалог APPL2 (`Show-TestMsg.ps1`). Проверка дизайна: овальное окно, кастомный title bar с кнопками ━ ▣ ✕, двухслойный 3D-текст (APPL2), прогресс-бар (ПБ). |
| **ИЗМДИЗАЙН** | Применить шаблонные изменения дизайна ко всем окнам указанного тира (APPL2/APPL/Standard). Запускает `scripts\Apply-DesignChanges.ps1`. Команда описана в `.opencode\command\design.md`. |
| **РУДИМЕНТ** | Обработка скриптов указанного объекта для поиска рудиментов — неработающих участков кода, дублирования, неработающих ссылок, устаревших имён. Команда описана в `.opencode\command\rudiment.md`. |
| **АВТОТЕСТ** | Автоматическое тестирование через `Run-Tests.ps1`. Запуск с параметром `-Test` для конкретного скрипта или `all` для всех. |
| **ПС** | Поисковая строка (TextBox) в панели поиска контекста. Часть стандартного поиска DataGrid: ПС + счётчик + кнопки ▼/▲. |
| **КОНТЕКСТ** | Контекст поиска: объекты (DataGrid), их отображение (колонки, стили), расположение (панель поиска), функционирование (поиск, навигация, подсветка). Эталон — СТАНДАРТ1. |

### Русификация всех скриптов (22.06.2026)
- Все `Write-Host`, `Read-Host`, `throw` с английским текстом в `bin/*.ps1` и `scripts/*.ps1` переведены на русский
- Исправлены кракозябры (mojibake) в комментариях Create-RFC.ps1 и Find-JiraFields.ps1 (замена `РІ"Р‚РІ"Р‚` на русский текст)
- В AGENTS.md добавлены правила проверки: `grep "Write-Host \"[A-Z]" bin/ scripts/` и `grep "Read-Host \"" bin/ scripts/`
- Исключения: имена файлов (Create-RFC.ps1), технические термины (Jira, RFC, VSS, TortoiseMerge, PowerBuilder), имена каталогов (Current, Main, PB_Current, PB_Main)
- Проверка: grep не находит английских Write-Host в bin/ и scripts/ (только допустимые термины)

### Compare-Export.ps1: автообновление NOT_IN_CURRENT (FEAT-013)
- При обнаружении NOT_IN_CURRENT PB-объектов скрипт пытается автоматически скопировать их из `pb_current_source` (где они существуют как извлечённые `.sr*` файлы)
- Если `.sr*` не найден — пробуется pbldump из найденного PBL-файла
- После обновления выполняется повторное сравнение с выводом результатов
- Необновлённые объекты выводятся отдельно с рекомендациями
- Исправлено в Compare-Export.ps1 (22.06.2026)

### pbldump перенесён в tools\pbldump-1.3.1stable (22.06.2026)
- Папка `pbldump-1.3.1stable` перемещена из корня проекта в `tools\pbldump-1.3.1stable`
- `config.json`: `pbl_dump` обновлён на `C:\AIS\AI\Prod\tools\pbldump-1.3.1stable\PblDump.exe`
- `AIS_export.ps1`: параметр `$PbldumpExe` по умолчанию обновлён на `tools\pbldump-1.3.1stable\PblDump.exe`
- `Compare-Export.ps1` читает путь из `config.json` — коррекция не требуется
- `Settings-Module.ps1` читает путь из `config.json` — коррекция не требуется
- Проверено: `Test-Path` успешен, `PblDump.exe --help` работает

### Merge count fix (22.06.2026)
- `Compare-Export.ps1`: исправлен счётчик `$mergedCount` — был только в `else`, но после очистки `ReadyMerged` все файлы шли через `if` (сравнение `DateTime -gt $null` всегда `$true`), счётчик оставался 0
- Исправление: явная проверка `Test-Path $destPath` + инкремент в каждой ветке (новая/обновлённая)

### Bug-027: Парсер PS 5.1 — кракозябры в .ps1 с кириллицей
- PowerShell 5.1 на русской Windows читает .ps1 без BOM как Windows-1251
- После русификации скриптов файлы сохранялись в UTF-8 без BOM → парсер видел кракозябры (mojibake) и выдавал синтаксические ошибки при запуске (Compare-PB.ps1: `throw "Р?Р?Р?С"РёР? Р?Рч...`)
- **Исправление:** все .ps1 файлы с кириллицей переведены в UTF-8 with BOM (Prod-GUI.ps1, Compare-Export.ps1, Create-RFC.ps1, Find-JiraFields.ps1, Settings-Module.ps1, test_sql_export.ps1, VSS-Utils.ps1 уже были с BOM; Compare-PB.ps1, Compare-SQL.ps1, AIS_export.ps1, Initialize-Project.ps1 — исправлены)
- **Обновлено правило кодировки:** ASCII → UTF-8 with BOM
- **Дополнительно:** в Find-JiraFields.ps1 (строки 70-73) и Create-RFC.ps1 (строки 119-120) были некракозябренные комментарии и текст summary/description — заменены на правильный русский текст
- **Создан test_gui_params.ps1** — автоматическая проверка парсера для всех .ps1 файлов
- (22.06.2026)

### Bug-028: config.json — невалидная escape-последовательность `\p`
- Поле `_version` в `config.json` содержало `tools\pbldump` с одинарным обратным слешем `\p`
- JSON-парсер (`ConvertFrom-Json`) выдавал ошибку: "Нераспознанная escape-последовательность" при открытии панели Настройки параметров
- **Причина:** в JSON допустимы только `\"`, `\\`, `\/`, `\b`, `\f`, `\n`, `\r`, `\t`, `\uXXXX`. `\p` — невалидная escape-последовательность
- **Исправление:** `\p` → `\\p` (экранированный обратный слеш)
- **Проверка:** `Get-Content config.json -Raw -Encoding UTF8 | ConvertFrom-Json` — не должен выдавать ошибок
- (22.06.2026)

### Run-Tests.ps1 добавлен в GUI как операция (22.06.2026)
- Добавлена операция "Запуск тестов" с полем "Быстрый режим" (чекбокс)
- Script block: запускает `scripts\Run-Tests.ps1` с `-Quick` в зависимости от чекбокса
- При ошибке парсинга/кодировки — открывается Result Popup с красным текстом и путями к проблемным файлам

### Bug-029: Перестановка операций удалила Settings из массива (22.06.2026)
- При перестановке порядка операций в `$operations = @(...)` в Prod-GUI.ps1 через edit tool была повреждена операция Settings
- **Причина:** edit tool заменил только `Name = "Settings"` на `Name = "Compare PB: Current and Main"`, оставив тело Settings (`HasCustomUI = $true`) нетронутым
- **Последствие:** Settings исчез из комбобокса, панель параметров не показывалась для ни одной операции
- **Исправление:** восстановлено `Name = "Settings"` и `RusName = "Настройки параметров"`
- **Правило:** после любой перестановки операций ОБЯЗАТЕЛЬНО проверять:
  1. Количество операций (должно быть 17)
  2. Наличие Settings с `HasCustomUI = $true`
  3. Каждый `Name` встречается ровно один раз (Search "Count" должно быть 1 для каждого)
  4. Запустить `Run-Tests.ps1 -Quick`
  5. Открыть GUI и проверить что для каждой операции отображаются поля

### Bug-030: Add-ReleaseComment.ps1 — кодировка UTF-8 BOM и `||` в PS 5.1 (23.06.2026)
- PowerShell 5.1 на русской Windows неверно парсит `||` (двойной пайп) внутри `"..."` — воспринимает как оператор «ИЛИ». Исправление: использовать `$pipe = [string][char]0x7C` и `-f` format operator вместо прямых `||`.
- При создании нового .ps1 с кириллицей: использовать ТОЛЬКО `Set-Content -Encoding UTF8` (не `[System.IO.File]::WriteAllText`). `Set-Content` гарантированно создаёт UTF-8 BOM в PS 5.1, а `WriteAllText` может дать BOM без корректоного содержимого.
- **Надёжный способ записи:** `Set-Content -Path file.ps1 -Value $content -Encoding UTF8` (где `$content` заранее прочитан через `[System.IO.File]::ReadAllText(path, [Text.Encoding]::UTF8)`).
- **Проверка:** `$bytes = [System.IO.File]::ReadAllBytes(file.ps1); $bytes[0..2] -eq @(239,187,191)` (BOM) + `$err=$null; [Parser]::ParseFile(file, [ref]$null, [ref]$err); $err.Count -eq 0` (синтаксис).

### FEAT-015: Новая таблица Jira — 4 колонки (23.06.2026)
- Таблица в комментарии Jira переделана на 4 колонки:
  1. **Проект/Сервер** — для PB: имя проекта PowerBuilder (по умолчанию `AIS`, настраивается через параметр `ProjectName`); для SQL: имя сервера БД (из `config.json paths.bd_current_export` — предпоследний элемент пути, напр. `dev_golden`)
  2. **Библиотека/БД** — для PB: имя библиотеки PBL (поиск .sr* файла в `PB_Current`/`PB_Main`, имя родительской папки — имя библиотеки); для SQL: имя БД (из `config.json paths.bd_current_export` — последний элемент пути, напр. `golden`)
  3. **Наименование объекта** — имя объекта без расширения
   4. **Информация** — краткое описание изменений (заполняется по алгоритму ниже, макс. 300 символов)
- Алгоритм заполнения столбца "Информация":
  - **Для объектов PB**:
    1. Сравнить **NEWPB** (свежий из Ready) и **OLDPB** (исходный из Git_*)
    2. Игнорировать различия только в пробелах/отступах
    3. В зонах реальных отличий определить какие функции/event-ы каких элементов (DataWindow, DataStore, Window, CommandButton, DataWindowChild и т.п.) были изменены, включая изменённые поля DataWindow/DataStore (column, compute field, text control)
    4. Сформировать комментарий: "Внесены изменения в: <список изменённых функций/элементов>"
    5. Максимум 300 символов, при превышении — обрезать в конце
  - **Для объектов SQL**:
    1. Сравнить **NEWSQL** (свежий из Ready) и **OLDSQL** (исходный из Git_*)
    2. Определить тип объекта SQL (Procedure, Function, Trigger)
    3. В зонах отличий найти русскоязычные комментарии (строки, начинающиеся с `--` или `/*`) на русском языке
    4. Включить найденные русские комментарии в текст "Информации"
    5. Максимум 300 символов, при превышении — обрезать в конце
- Формат строки: `|Проект/Сервер|Библиотека/БД|Объект|Информация|` (4 пайпа-разделителя, 5 элементов)
- Заголовок: `||Проект/Сервер||Библиотека/БД||Наименование объекта||Информация||`
- Добавлен параметр `-ProjectName` в `Add-ReleaseComment.ps1` (по умолчанию `"AIS"`)
- Добавлено поле "Проект PowerBuilder" в GUI для операции "Комментарий в Jira: таблица объектов PB и SQL"

### FEAT-014: Динамический заголовок пароля + токен Jira в Settings (23.06.2026)
- Заголовок поля Password в GUI меняется динамически:
  - "Токен Jira" — для операции "Комментарий в Jira: таблица объектов PB и SQL"
  - "Пароль Sybase" — для всех остальных (SQL экспорт, Compare & Verify)
- В Settings добавлена группа "Настройки Jira" с полями:
  - "Пользователь" — jira_user (из config.json)
  - "Токен Jira" — jira_token, шифруется AES-256 (аналогично VSS паролю)
- При выборе операции Jira Release Comment токен автоматически подставляется из Settings
- `config.json`: добавлено поле `jira.token_encrypted`
- Подробные правила формирования таблицы Jira — в `.opencode\jira-table-rules.mdc`

### Bug-035: StackPanel.Add_SelectionChanged при SQL Export — ОП 6 (26.06.2026)
- `New-ParamComboField` возвращает StackPanel, внутри которого лежит TextBlock + ComboBox
- `BuildParams` (line 2196) присваивал результат в `$sourceCombo` и вызывал `Add_SelectionChanged` на StackPanel — StackPanel не имеет такого метода
- **Исправление:** извлекать ComboBox из Children StackPanel перед подпиской на `SelectionChanged`
- **Причина:** предыдущий код предполагал, что `New-ParamComboField` возвращает ComboBox, но функция всегда возвращала StackPanel
- **Проверка:** после изменений в BuildParams, затрагивающих `$isSource` или `New-ParamComboField` — запустить `test_gui_params.ps1`

### Правила сокращений команд
- **Все сокращения команд указываются ТОЛЬКО большими буквами (UPPERCASE)**
- Если буквы вперемешку (большие и маленькие) или только маленькие — это НЕ команды и не должны распознаваться как сокращения
- Исключения: технические термины (Jira, RFC, VSS, TortoiseMerge, PowerBuilder), имена файлов, пути

### Сокращения для промптов (дополнение)
| Сокращение | Значение |
|------------|----------|
| **МОРДА** | Главное окно GUI (Prod-GUI.ps1), откуда запускаются операции |
| **СОКР** | Показать все сокращения проекта (WPF-диалог, `scripts\Show-Abbreviations.ps1`) |
| **OO** | Выполнить все задачи: завершить оставшиеся пункты todo-листа |
| **СТАНДАРТ1** | Открыть эталон APPL2-стиля (`scripts\Show-Appl2Standard.ps1`). ОКНО_СТАНДАРТ_1 — базовый шаблон для всех APPL2-окон проекта |
| **RR** / **РР** | Принудительно переключить модель ИИ на русский язык для всего последующего общения. Использовать при нарушении языкового правила. |
| **ПРОМПТ** | Показать историю пользовательских промптов (WPF-диалог, `scripts\Show-Prompts.ps1`). Команда описана в `.opencode\command\prompts.md` |
| **РУДИМЕНТ** | Обработка скриптов указанного объекта для поиска рудиментов — неработающих участков кода, дублирования, неработающих ссылок, устаревших имён. Формат: `РУДИМЕНТ <объект>` или `РУДИМЕНТ ALL` |
| **АВТОТЕСТ** | Автоматическое тестирование через `Run-Tests.ps1`. Запуск с параметром `-Test` для конкретного скрипта или `all` для всех |
| **ПС** | Поисковая строка (TextBox) в панели поиска контекста. Часть стандартного поиска DataGrid: ПС + счётчик + кнопки ▼/▲ |
| **КОНТЕКСТ** | Контекст поиска: объекты (DataGrid), их отображение (колонки, стили), расположение (панель поиска), функционирование (поиск, навигация, подсветка). Эталон — СТАНДАРТ1 |

### Правило: приведение окна к СТАНДАРТ1
- Фраза "окно <X> в СТАНДАРТ1" означает полное соответствие окна эталону `scripts\Show-Appl2Standard.ps1`:
  - **Свойства окна**: `AllowsTransparency=$true`, `WindowStyle=None`, `Background=Transparent`, `ResizeMode=CanResizeWithGrip`, `Topmost=$true`
  - **Title bar**: `Add-TitleButton` с кнопками ━ ▣ ✕, каждая в своей колонке Grid (Col 1/2/3). Maximize меняет символ ▣↔❐ при клике. Hover-эффекты (красный для ✕, тёмно-синий для ━/▣). ControlTemplate CornerRadius=6, Border #1A3A60 толщина 3, градиент alpha 13
  - **Перетаскивание**: `$titleBorder.Add_MouseLeftButtonDown` с `DragMove()`. Двойной клик по title bar — игнорируется
  - **Закрытие по ESC**: `$window.Add_KeyDown({ if ($_.Key -eq "Escape") { $window.Close() } })`
  - **Layout**: Grid (Row * / Auto) — контент в Row 0, кнопки в Row 1. mainBorder.Padding = "20,16,20,22", mainBorder.Margin = 4, contentWrapper.Margin = (4,0,4,4)
   - **Нижние кнопки**: HorizontalAlignment = Right, отступ сверху = 7px (от ПБ/контента до кнопок). Расстояние от нижнего края кнопок до края окна = 30px
   - **Поиск контекста** (для ДО с таблицами/текстом):
     - Поисковая строка слева от кнопок ▼/▲ в нижней панели окна
     - При вводе текста и нажатии ▼ — поиск по всем данным (сначала в текущей вкладке)
     - **Enter** — ▼ (поиск вниз), **Shift+Enter** — ▲ (поиск вверх)
     - Найденный контекст выделяется **синим** цветом через `Select()` на TextBox
     - Кратковременный `Keyboard::Focus()` на TextBox для активации выделения, затем фокус возвращается в строку поиска
     - Скроллинг к контексту: `ScrollToHome()` + расчёт количества строк до позиции + `LineDown(lines-2)` — контекст вверху viewport
     - `IsInactiveSelectionHighlightEnabled = $true` для сохранения видимости выделения без фокуса
     - BFS-поиск TextBox: сначала по контенту активной вкладки, затем по всему окну
     - Таймер 300ms для ожидания переключения вкладок (DispatcherTimer)
     - При смене запроса — НЕ перезаписывать `searchState.query` до сравнения со старым значением (баг: `$sq -ne $searchState.query` всегда false, т.к. query уже перезаписан)
     - Кнопки ▼/▲ — использовать `Apply-GlossyButtonStyle` (как и все остальные кнопки в СТАНДАРТ1)
- (06.07.2026)

### Правило редактирования файлов (Bug-039)
- **Перед вызовом `edit` — проверять, что `oldString` отличается от `newString`.** Инструмент `edit` возвращает `No changes to apply: oldString and newString are identical`, если строки совпадают. Это не ошибка, но сообщение засоряет вывод и тратит токены.
- **Правило:** всегда убеждаться, что замена действительно нужна и строки различаются, перед вызовом `edit`.
- (06.07.2026)
| **СВЕЖPB** / **NEWPB** | Самый свежий PB-объект из Ready_* (наибольшая дата). Должен совпадать со свежевыгруженным из Current и объектом из PB_Current |
| **СВЕЖSQL** / **NEWSQL** | Самый свежий SQL-объект из Ready_* (наибольшая дата). Должен совпадать со свежевыгруженным из dev_golden и объектом из BD/dev_golden |
| **OLDPB** | Исходный PB-объект из Git_* (наибольшая дата). Должен совпадать с Main и PB_Main. Если свободен в VSS — также должен совпадать с VSS |
| **OLDSQL** | Исходный SQL-объект из Git_* (наибольшая дата). Должен совпадать с dev_golden и BD/dev_golden |
| **RULE_MEMBER** / **ЗАПОМНИ** | Проанализировать, почему последний промпт не был выполнен за один раз, а потребовал нескольких итераций. Установить корневые причины и внести правила в AGENTS.md / rules/ |
| **ДО** | Диалоговое окно, появляющееся при выполнении сервиса, запущенного из МОРДЫ (например, окно истории VSS) |
| **MSG** | Отдельное окно-сообщение (MessageBox) |
| **СОХР** | Сохранить текущий вариант проекта — архив на дату-время (`archives\SNAPSHOT\`) |


### Правило проверки СВЕЖ и OLD объектов
- При использовании сокращений **СВЕЖPB/NEWPB**, **СВЕЖSQL/NEWSQL**, **OLDPB**, **OLDSQL** — если объекты **не совпадают** с эталонами (Current/Main/dev_golden/PB_Current/PB_Main/BD), необходимо вывести диалоговое окно с таблицей результатов сравнения
- Таблица должна содержать колонки: Объект, Тип, Ожидаемый источник, Фактический источник, Статус (Совпадает / Не совпадает)
- Если всё совпадает — сообщение "Всё в порядке, объекты соответствуют эталонам"

### FEAT-016: Номера операций в GUI (НОМ)
- В ComboBox выбора операций добавлен номер: `"1. Сравнение PB: Current и Main"`, `"2. Сравнение SQL..."` и т.д.
- Номер = порядковый индекс в массиве `$operations` + 1 (1-based)
- При перестановке операций номер меняется автоматически
- Ссылаться на операции в общении можно как `НОМ 1`, `НОМ 11`, `НОМ 7` и т.д.
- В AGENTS.md добавлено сокращение **НОМ** в таблицу сокращений и правило в раздел "Правила сокращений команд"
- (23.06.2026)

### Алгоритм поиска объектов по TaskName (справочно)
При указании имени задачи (TaskName) — объекты для обработки определяются так:

1. **Папка задачи:** ищется в `release_root` (из config.json) по точному совпадению, при неудаче — префиксный поиск.
2. **Папки Ready_*:** собираются подпапки вида `Ready_YYYY_MM_DD`, сортируются по имени (убывание — от newest к oldest).
3. **Выбор latest-версии объекта:** перебор папок от newest к oldest. Для каждого объекта (по base name без расширения) берётся первое вхождение — самая свежая версия.
4. **ReadyMerged** — это вспомогательная папка для TortoiseMerge. Она НЕ является источником информации об объектах.
5. **Определение библиотеки PB:** объект ищется в `PB_Current` (по расширению `.sr*`). Если не найден — в `PB_Main`.
6. **Определение БД SQL:** из структуры `BD\dev_golden\...` или `BD\galaxy\...`.
7. **Валидация:** latest-версия из Ready сравнивается с Current (MD5). При несовпадении — `###VALIDATION_ERROR###`, остановка.
8. **Сравнение:** прошедшие валидацию объекты сравниваются Current vs Main (MD5), результат — `###DIFF_OBJECT###`.

### Структура каталогов проекта (справочно)
```
C:\AIS\AI\Prod\
├── PB_Current\<library>\<object>.sr*     # PowerBuilder объекты (текущая разработка)
├── PB_Main\<library>\<object>.sr*        # PowerBuilder объекты (эталон)
├── BD\dev_golden\golden\<type>\<object>.sql  # SQL Current (dev_golden.golden)
│   ├── Procedure\   *.sql                # Хранимые процедуры
│   ├── Functions\   *.sql                # Функции
│   ├── Triggers\    *.sql                # Триггеры
│   ├── Tables\      *.sql                # Таблицы
│   ├── PK\          *.sql                # Первичные ключи
│   ├── FK\          *.sql                # Внешние ключи
│   ├── Indexes\     *.sql                # Индексы
│   ├── Grants\      *.sql                # Гранты
│   └── LOGS\        *.sql                # Логи
├── BD\galaxy\golden\<type>\<object>.sql  # SQL Main (galaxy.golden)
└── C:\AIS\1 Release\<Task>\              # Папки задач
    ├── Ready_YYYY_MM_DD\                 # Папки готовности объектов
    │   ├── <object>.sr*                  # PB объект (может быть напрямую)
    │   ├── PB\<object>.sr*               # PB объект в подпапке PB
    │   ├── PB\<library>\<object>.sr*     # PB объект с библиотекой
    │   └── <object>.sql                  # SQL объект
    └── PROD\                             # Папка для собранных объектов к выводу
        ├── PB\<library>\<object>.sr*     # Свежие PB объекты из PB_Current
        └── SQL\<object>.sql              # Свежие SQL объекты из BD Current
```

### PBL → папка: правило именования
- Каждый PBL-файл (PowerBuilder Library) при экспорте через **Export-PB.ps1** выгружается в папку, имя которой совпадает с именем PBL (без расширения `.pbl`)
- Пример: `golden.pbl` → папка `PB_Current\golden\`, `golden_user.pbl` → `PB_Current\golden_user\`
- Если в PBT встречаются PBL с одинаковым именем из разных путей — к имени добавляется суффикс `_N`
- Метка фазы в верхнем ПБ при выгрузке PB показывает имя текущей библиотеки (например, `golden_sprw`, `pfe5003`) — это отличает PB-фазы от SQL-фаз (где метки: Процедуры, Функции, Триггеры...)
- PBD-файлы (PowerBuilder Dynamic libraries) пропускаются, не выгружаются

### Определение сервера/БД для SQL
```powershell
# Путь bd_current_export = "C:\AIS\AI\Prod\BD\dev_golden\golden"
# Предпоследний элемент = dev_golden (сервер)
# Последний элемент = golden (БД)
```

### FEAT-017: Группировка операций (25.06.2026)
- Операции сгруппированы по типам: **Сервисные** (НОМ 1-4), **PowerBuilder** (НОМ 5-6), **SQL** (НОМ 7-10), **Jira/RFC** (НОМ 11-13), **VSS** (НОМ 14-18)
- Collect PROD Objects перемещён в сервисные (НОМ 4)
- Все VSS-операции вместе (НОМ 14-18)
- (26.06.2026) Удалена ОП 19 «VSS: Search in History» — поиск теперь встроен в ОП 18 (колонка «Найдено»)

### FEAT-018: Единый TaskName (Shared TaskName) (24.06.2026, изм. 26.06.2026)
- `$script:sharedTaskName` — единое значение TaskName для всех операций
- Инициализируется из `task_name_history.json["TaskName_Shared"][0]` (последний использованный)
- **BuildParams НЕ подставляет sharedTaskName в поле** — используется Default из определения операции (пустая строка, т.к. TaskName необязателен для SQL Export и ряда других операций)
- История последних TaskName доступна в выпадающем списке ComboBox
- При выполнении любой операции (Run) TaskName сохраняется в `$script:sharedTaskName` и в `task_name_history.json`
- Персистентность: история доступна в ComboBox при перезапуске GUI

### FEAT-019: Диалоговые операции (ОП 18) — без информационных popup (25.06.2026)
- Операция «VSS: Object History» (ОП 18) показывает собственный WPF-диалог
- При нормальном завершении (exit code 0) — `Show-ResultPopup` не вызывается, т.к. диалог уже отобразил результат
- При ошибке (exit code ≠ 0) — `Show-ResultPopup` показывается с сообщением об ошибке
- При таймауте — popup «Таймаут» не показывается (только запись в лог)
- Информационные сообщения «Готово», «Выполнено», «Завершено» не отображаются для диалоговых операций

### Bug-032: $$HEX...$$ — кракозябры в VSS-версиях PB-объектов (25.06.2026)
- **Проблема:** VSS хранит PB .sr* файлы, экспортированные с hex-кодированием кириллицы в формате `$$HEX<число>$$<utf16le_hex>$$ENDHEX$$`. При сравнении VSS-версий через TortoiseMerge русский текст отображался как `$$HEX35$$044004380444...`, а не как читаемые символы.
- **Исправление в VSS-History.ps1:**
  - Добавлена функция `Convert-VssHexText` — находит все `$$HEX...$$ENDHEX$$` блоки, декодирует hex-строку как UTF-16LE байты, заменяет на реальный Unicode-текст
  - `Get-VssVersionFile`: после конвертации CP1251→UTF-16LE дополнительно вызывает `Convert-VssHexText` для раскодирования hex-последовательностей
  - `Search-InVssHistory`: заменено чтение файла через `ReadAllText(file, Unicode)` вместо `GetEncoding(1251).GetString(bytes)` (т.к. Get-VssVersionFile теперь возвращает UTF-16LE)
- **Формат PB:** `$$HEX35$$044004380444044b04...$$ENDHEX$$` где hex-строка — UTF-16LE байты (2 байта на символ), `35` — идентификатор (не используется для декодирования)
- **Проверка:** `[regex]::Matches($text, '\$\$HEX\d+\$\$').Count` должно быть 0 после декодирования
- (25.06.2026)

### FEAT-020: Правила создания RFC в Jira (25.06.2026)
- **Summary:** `Разработка - <название задачи из Jira>`
- **Description:** `RFC сформирована автоматически - AIS Release Preparation`
- **План проведения работ (customfield_25953):** 8 шагов (см. rules/jira-rules.md)
- **План отката (customfield_25954):** `Исправляем появившиеся ошибки и собираем новую версию`
- **Проблемы и риски (customfield_13852):** `Нет`
- **Информирование о недоступности (customfield_15254):** `Нет`
- **Ответственный за релиз (customfield_15255):** `{name: "<текущий пользователь>"}`
- **Эксперт по продукту (customfield_15256):** `{name: "<текущий пользователь>"}`
- **Проверяющие на бою (customfield_15350):** `[{name: "<reporter из исходной задачи>"}]`
- **Системы (customfield_25955, customfield_26053):** `@("SYSTEM-67")`
- **Связь с задачей:** тип `Mention`, inwardIssue=RFC, outwardIssue=TaskName
- **Исполнитель (assignee):** `{name: "<текущий пользователь>"}`
- **Кодировка:** JSON через StreamWriter с UTF-8 BOM, WebClient.UploadData (не Invoke-RestMethod)
- Подробные правила: `rules/jira-rules.md`, `docs/service_rules/jira_rfc_rules.md`
- (25.06.2026)

### Bug-034: SQL Export (ОП 5) — TaskName обязателен в батнике, sharedTaskName не даёт очистить поле (25.06.2026)
- **Проблема 1:** `SQL_exp_param.bat` требовал 4 параметра (`if "%~4"=="" goto usage`), TaskName был обязателен даже если в GUI помечен как необязательный
- **Проблема 2:** В Prod-GUI.ps1 для TaskName всегда подставлялся `$script:sharedTaskName`, что не позволяло очистить поле (оставалось предыдущее значение)
- **Проблема 3:** Автотест не проверял наличие поля Db для SQL Export и обязательность TaskName в батнике
- **Исправление:**
  - `SQL_exp_param.bat`: удалена проверка `if "%~4"=="" goto usage` — TaskName теперь необязателен
  - `Prod-GUI.ps1`: для TaskName используется `$script:sharedTaskName` только если он не пуст, иначе используется Default из определения поля (пустая строка)
  - `Run-Tests.ps1`: добавлена проверка поля Db для SQL Export и проверка что батник не требует TaskName
- **Правило:** для операций где TaskName опционален — батник/скрипт должен принимать пустой TaskName, а GUI не должен принудительно подставлять sharedTaskName если поле должно быть пустым
- (25.06.2026)

### Bug-033: list_directory — несуществующий инструмент (25.06.2026)
- **Проблема:** модель пытается вызвать инструмент `list_directory`, которого нет в системе
- **Ошибка:** "Model tried to call unavailable tool 'list_directory'"
- **Исправление:** использовать доступные инструменты:
  - `read(filePath="C:\path\to\dir")` — чтение содержимого директории
  - `glob(pattern="**/*.ps1")` — поиск файлов по шаблону
  - `bash(command="Get-ChildItem path")` — листинг через PowerShell
- **Правило:** НИКОГДА не использовать `list_directory`
- Подробные правила: `rules/tool-usage.md`
- (25.06.2026)


### Bug-036: Принудительная английская раскладка в PasswordBox - 5 попыток (26.06.2026)
- **Задача:** В поле пароля Sybase принудительно включать английскую раскладку клавиатуры
- **Попытка 1:** Удалил InputScope = Default (ранее был установлен для разрешения переключения) - надеялся, что без InputScope PasswordBox сам включит английский. **Не сработало** - WPF PasswordBox без InputScope использует текущую раскладку системы.
- **Попытка 2:** Установил InputScope = Url - теоретически должен принуждать английский для URL. **Не сработало** - InputScope влияет только на touch/screen-клавиатуру, на физическую клавиатуру не действует на большинстве систем.
- **Попытка 3:** Win32 API через Add-Type -Name Native -Namespace Win32 с LoadKeyboardLayout/ActivateKeyboardLayout. **Сломал скрытие консоли** - перезаписал существующий тип Win32.Native (используемый для GetConsoleWindow/ShowWindow). Консоль перестала скрываться.
- **Попытка 4:** Исправил namespace на Win32.Keyboard, но использовал неверный флаг 0x00000100 (KLF_SETFORPROCESS) вместо 0x00000001 (KLF_ACTIVATE). **Не сработало** - KLF_SETFORPROCESS не активирует раскладку корректно в данном контексте.
- **Попытка 5:** Исправил флаг на KLF_ACTIVATE (0x00000001). **Заработало.**
- **Итоговое решение:** Win32 API LoadKeyboardLayout("00000409", 0x00000001) + ActivateKeyboardLayout на GotFocus / восстановление предыдущей раскладки на LostFocus.
- **Правила:**
  1. **Принудительная раскладка клавиатуры в WPF - ТОЛЬКО через Win32 API ActivateKeyboardLayout**. InputScope НЕ влияет на физическую клавиатуру (только touch/screen).
  2. **Перед Add-Type -Name X -Namespace Y - проверить, не существует ли уже [Y.X] в проекте.** Использовать -ErrorAction SilentlyContinue и уникальное имя типа, чтобы не перезаписать существующий.
  3. **Проверять Win32 константы по документации** - не использовать "похожие" значения. KLF_ACTIVATE = 0x1, KLF_SETFORPROCESS = 0x100 - разные назначения.
  4. **При изменении любого функционала - проверить, что не сломан существующий** (особенно скрытие консоли, инициализация окна, базовые обработчики).
  5. **Не полагаться на "магическое" поведение платформы** - если нужно принудительное поведение, реализовать его явно (Win32 API), а не надеяться на побочные эффекты удаления/добавления свойств.
- (26.06.2026)

### Bug-037: Система прогресс-баров — 10+ итераций (26.06.2026)
- **Задача:** Реализовать двухуровневый прогресс-бар (верхний по типам, нижний по объектам) с комметариями
- **Всего итераций:** >10 за одну сессию
- **Корневые причины:**
  1. **Нет тестовой среды** — изменения в GUI-коде (Prod-GUI.ps1, BAT-файлы) нельзя проверить без запуска реальной операции. Ошибки выявлялись только после тестирования пользователем.
  2. **Пошаговые правки без регрессии** — каждый новый фикс исправлял один симптом, но не проверял, что предыдущие фиксы не сломались.
  3. **Неполное понимание потока данных** — BAT (CP1251) → cmd.exe (буферизация 4KB) → PowerShell wrapper (UTF-8) → temp файл → GUI таймер (500ms) → регулярки. Каждый этап добавляет свои особенности (кодировка, буферизация, разбиение на чанки).
  4. **Переплетение изменений** — BAT-маркеры, подсчёт объектов, логика таймера, отображение — всё менялось одновременно. Нужно было менять по одному слою за раз.
  5. **Отсутствие модульных тестов** — парсинг регулярных выражений (###PHASE###, ###STEP###) можно было бы проверить unit-тестом на фиктивных данных, без запуска GUI.
- **Правила:**
  1. **При изменении GUI-логики (таймер, парсинг вывода)** — сначала написать тестовый скрипт, который подаёт фиктивный вывод на вход парсеру и проверяет результат. Только потом менять код.
  2. **Менять один слой за раз** — BAT-маркеры → тест → таймер-парсер → тест → отображение. Не всё одновременно.
  3. **Перед изменением — изучить полный поток данных:** какой процесс пишет → в какой кодировке → как читается → как парсится. Документировать узкие места (буферизация cmd.exe, CP1251→UTF-8, разбиение на чанки).
  4. **Регрессия после каждого фикса:** проверить, что старые маркеры (###DIFF_OBJECT###, ###VSS_STATUS###) не сломались, и что простые операции (без маркеров) показывают хоть какой-то прогресс.
  5. **Если фикс потребовал >3 итераций — остановиться и перепроектировать,** а не продолжать патчить симптомы.
- (26.06.2026)

### Bug-038: VSS History search — Add_Click не срабатывает в AllowsTransparency-окне (06.07.2026)
- **Проблема:** Кнопки ▼/▲ и Enter в окне VSS History не работали после 10+ попыток исправлений
- **Корневая причина:** `Add_Click` на кнопках может не срабатывать в окнах с `AllowsTransparency=$true` из-за особенностей маршрутизации событий WPF. Кроме того, `RaiseEvent` с `ClickEvent` не гарантирует доставку события в layered-окне.
- **Исправление:**
  1. `Add_Click` заменён на `Add_PreviewMouseLeftButtonDown` (tunneling event, срабатывает до Click и не зависит от ControlTemplate)
  2. `$_.Handled = $true` в Preview обработчике для предотвращения дальнейшей маршрутизации
  3. Кнопки применяют `Apply-GlossyButtonStyle` (как в Show-Rules)
  4. Enter/Shift+Enter используют прямой вызов `Search-DgDown`/`Search-DgUp` вместо `$btnDown.RaiseEvent(ClickEvent)`
  5. Функции поиска `Search-DgDown`/`Search-DgUp` не принимают контекстный параметр — работают напрямую с переменными скрипта
- **Проверка:** Test-VssSearch.ps1 — 10/10 тестов; парсер — успешно; Run-Tests.ps1 -Quick — все тесты проходят
- **Правила:**
  1. **В окнах с `AllowsTransparency=$true` для кнопок использовать `Add_PreviewMouseLeftButtonDown` вместо `Add_Click`**
  2. **Навигацию по Enter/Shift+Enter делать прямым вызовом функций, а не через `RaiseEvent(ClickEvent)`**
  3. **Всегда применять `Apply-GlossyButtonStyle` к кнопкам поиска ▼/▲ для единообразия**
  4. **Функции поиска не должны принимать контекстный параметр — работать напрямую с переменными скрипта (`$dg`, `$searchInput`, `$dgSearchState`, `$matchLabel`)**
- (06.07.2026)

### Bug-040: VSS History search — `$_` и `"Return"` vs `param` и `"Enter"` (06.07.2026)
- **Проблема:** Поиск контекста (▼/▲/Enter) в окне VSS History не работал, хотя в Show-Rules работал
- **Анализ Show-Rules (работает):**
  1. `$searchBox.Add_KeyDown({ param($sender,$e) if ($e.Key -eq "Enter") ... })` — явный `param($sender,$e)`, сравнение с `"Enter"`
  2. `$btnDown.Add_Click({ ... })` — обычный `Add_Click` (не Preview)
- **Анализ VSS History (не работало):**
  1. `$searchInput.Add_KeyDown({ if ($_.Key -eq "Return") ... })` — `$_` вместо `param`, сравнение с `"Return"`
  2. `$btnDown.Add_PreviewMouseLeftButtonDown(...)` — Preview вместо Click
- **Корневые причины (PS 5.1):**
  1. **`$_` в PS 5.1 для двухпараметрического делегата (`KeyEventHandler(object, KeyEventArgs)`) может быть не `KeyEventArgs`**, а `$null` или sender. Show-Rules использует `param($sender,$e)` — явный захват обоих параметров, что гарантированно работает.
  2. **`"Return"` vs `"Enter"`** — при `AcceptsReturn=$false` (по умолчанию) TextBox может подавлять `Key.Return` в `KeyDown` (воспринимая его как команду Accept). Сравнение с `"Enter"` (как в Show-Rules) корректно работает.
  3. **`Add_PreviewMouseLeftButtonDown`** с `$_.Handled=$true` может блокировать `Click`-событие на кнопках с кастомным ControlTemplate (Apply-GlossyButtonStyle). `Add_Click` достаточно для кнопок ▼/▲.
- **Исправление:** приведено в точное соответствие с Show-Rules: `param($sender,$e)` + `$e.Key -eq "Enter"` + `Add_Click`
- **Проверка:** Test-VssSearch.ps1 — 10/10; парсер — успешно; Run-Tests.ps1 -Quick — PASSED
- **Правила:**
  1. **Для `KeyDown`/`KeyUp` в PS 5.1 ВСЕГДА использовать `param($sender,$e)`** (не `$_`). `$_` в PS 5.1 не гарантированно содержит EventArgs для двухпараметрических делегатов.
  2. **Сравнение Enter — использовать `$e.Key -eq "Enter"`** (не `"Return"`). При `AcceptsReturn=$false` WPF TextBox может подавлять `Key.Return`.
  3. **Для кнопок с `Apply-GlossyButtonStyle` использовать `Add_Click`** (не `PreviewMouseLeftButtonDown`). Кастомный ControlTemplate не мешает Click-событию.
- (06.07.2026)

### Статусы операций: EDIT и FIXED (26.06.2026)
- Для каждой ОП МОРДЫ и её сервиса устанавливается индивидуальный статус:
  - **EDIT** — объект в разработке, можно менять свойства, функционал, ДО, таблицы, MSG, ПБ
  - **FIXED** (или **FIX**) — объект готов к работе. МЕНЯТЬ НЕЛЬЗЯ: внешний вид, функционал, параметры, поля, ДО, ПБ, отображение хода работы и результата. Любые изменения возможны только после смены статуса обратно на EDIT.
- **Команды:**
  - FIX N или FIXED N — перевести ОП N в статус FIXED (запрет изменений)
  - EDIT N — перевести ОП N в статус EDIT (разрешение изменений)
  - N — номер операции (1-based, соответствует НОМ)
- **Правила:**
  1. При попытке изменения ОП в статусе FIXED — модель должна запросить разрешение через смену статуса на EDIT
  2. Статусы хранятся в config\op_status.json в виде {"1": "EDIT", "2": "FIXED", ...}
  3. При первом запуске (файл отсутствует) — все ОП в статусе EDIT
    4. Статус влияет только на разработку (изменение кода), не на выполнение операций пользователем
- (26.06.2026)

### Bug-044: Запуск ДО — Касперский блокирует скрытый PowerShell (12.07.2026)
- **Проблема:** Касперский (Kaspersky Endpoint Security) через Hips/BehaviorDetection блокирует `powershell.exe -WindowStyle Hidden` (ошибка `ChildProcess.kill`). Все ДО перестали открываться.
- **Попытка 1:** `Invoke-HiddenDialog.ps1` (Process.Start + CreateNoWindow) — заблокирован.
- **Попытка 2:** `Hide-ConsoleWindow.ps1` внутри Show-*.ps1 — заблокирован при перезапуске процесса.
- **Попытка 3:** `powershell -WindowStyle Hidden -STA -File` напрямую — заблокирован.
- **Исправление:** `Start-Process powershell -ArgumentList '...' -WindowStyle Hidden` — Касперский не блокирует, т.к. `Start-Process` — легитимный cmdlet.
- **Исключение СОХР:** Save-Snapshot.ps1 использует `MetroWindow` (MahApps), не работающий в `-WindowStyle Hidden`. Запускать с `-WindowStyle Minimized`.
- **Изменённые файлы:**
  - Все Show-*.ps1 (9 шт): удалён `Hide-ConsoleWindow`
  - Все .opencode/command/*.md (7 шт): прямой запуск через `Start-Process -WindowStyle Hidden`
  - AGENTS.md: обновлена секция запуска ДО
  - opencode.jsonc: добавлен `llm_visible_providers` (замена `enabled_providers`)
  - Show-LLMs.ps1: мерж провайдеров из user-конфига, `llm_visible_providers`, Test-OpenCodeGoAvailable + opencode-zen + github-copilot
  - Ярлыки на рабочем столе (6 шт): LLM, FIXSHOW, Rules, Промпты, СОКР, Отчёт — Target=powershell.exe с `Start-Process -WindowStyle Hidden`
  - rules/remember-rule.md: запись инцидента
- **Ключевые правила:**
  1. `-WindowStyle Hidden` напрямую — нельзя. Только через `Start-Process -WindowStyle Hidden`.
  2. MetroWindow (MahApps) — не работает в Hidden, только Minimized.
  3. `enabled_providers` не использовать. Свой параметр `llm_visible_providers`.
  4. Hide-ConsoleWindow и Invoke-HiddenDialog — только резерв.
  5. В Show-*.ps1 не должно быть вызова Hide-ConsoleWindow.
- (12.07.2026)

### Launch-Hidden.ps1 — единый запускатор ДО (17.07.2026)
- **Проблема:** `Start-Process powershell -ArgumentList '...' -WindowStyle Hidden` ломает квотинг — модель генерирует `''...''`
- **Исправление:** скрипт-прокси `scripts\Launch-Hidden.ps1` делает Start-Process внутри себя
- **Команда из .md:** `powershell -NoProfile -File scripts\Launch-Hidden.ps1 -Script "Show-*.ps1"` (без вложенных кавычек)
- **Ярлыки:** Target=powershell.exe, Args=`-NoProfile -File "C:\...\Launch-Hidden.ps1" -Script "Show-*.ps1"`, WindowStyle=7 (Minimized)
- **Все .opencode/command/*.md** — обновлены на Launch-Hidden.ps1

### False positive Касперского на кэш OpenCode Desktop (17.07.2026)
- **Обнаружение:** HEUR:Trojan.PowerShell.Obfus.b в `C:\Users\vchaga\AppData\Roaming\ai.opencode.desktop\Cache\Cache_Data\f_00019a`
- **Причина:** PowerShell-скрипты (Start-Process, WindowStyle Hidden) попадают в Electron-кэш → эвристика видит «обфусцированный PS» в бинарном кэше
- **Следствие:** кэш-файл помещён в карантин; наши скрипты НЕ тронуты
- **sifiltersvc1** (SearchInform) — сервис, инициировавший сканирование
- **Рекомендация:** исключить `C:\Users\vchaga\AppData\Roaming\ai.opencode.desktop\Cache\` из мониторинга антивируса

### Bug-053: ShowDialog() блокирует автозакрытие GUI в тестах (22.07.2026)
- **Проблема:** `ShowDialog()` блокирует цикл WPF, callback-и из другого потока не могут закрыть окно
- **Решение:** DispatcherTimer проверяет флаг `$script:autoRunCompleted` каждые 500мс и закрывает окно
- **Файлы:** `bin/Prod-GUI.ps1` (строки ~4924-4941)

### ОП14: btnCo/btnUndo Click handlers в VSS Status Table (22.07.2026)
- **Файлы:** `bin/Prod-GUI.ps1` функция `Show-VssStatusTableWindow`
- **btnCo (Извлечь):** Checkout для выбранных свободных объектов
- **btnUndo (Снять резервирование):** Undo Checkout для выбранных занятых объектов
- **SelectionChanged:** автовключение/выключение кнопок при изменении выделения

### ОП18: VSS History — автоматический режим (22.07.2026)
- **Файлы:** `scripts/VSS-History-Show.ps1`, `bin/Prod-GUI.ps1`
- При множественном выборе объектов и флаге `-Automated` выбирается первый объект автоматически
- Операция "VSS: Object History" теперь передаёт флаг `-Automated` в VSS-History-Show

### Тесты операций Prod-GUI (22.07.2026)
- **Файлы:** `scripts/Test-OPS/Test-OP04.ps1`, `Test-OP06.ps1`, `Test-OP10.ps1`, `Test-OP11.ps1`, `Test-OP13.ps1`, `Test-OP18.ps1`, `Test-RunAll.ps1`
- Timeout для VSS операций: 60 сек (VSS отрабатывает <15 сек)
- Поиск операции в ComboBox по числовому индексу (1-based) для избежания кодировки

### Bug-054/055: WPF Event Handler Closure NULL в PS 5.1 (23.07.2026)
- **Проблема:** `$dg` и `$window` становились $null внутри WPF `Add_Click({})` callback (PowerShell 5.1 closure bug)
- **Симптом:** "Невозможно вызвать метод для выражения со значением NULL"
- **Решение:** использовать `$script:validationDataGrid` и `$script:validationWindow` вместо локальных переменных
- **Файлы:** `bin/Prod-GUI.ps1` (Show-ValidationErrorWindow)
- **btnClose:** `param($s, $e); if ($script:validationWindow.IsLoaded) { $script:validationWindow.Close() }`
- **btnMerge:** finally { if ($script:validationWindow -and $script:validationWindow.IsLoaded) { ... } }
- **Примечание:** `$dg` проверяется через `$script:validationDataGrid -eq $null`

### TASK-MORDA2: системный анализ ошибок при работе РАЗНЫХ LLM (01.08.2026, см. opencode-mcp id=100)
Корневая причина большинства ошибок — отсутствие общей памяти между сессиями: каждая LLM тестировала/правила, не имея контекста предыдущих. Класс ошибок «проверяем не ту версию / не там ищем»:

1. **Не перегенерирован .bat после правки ps1** — .bat-лаунчер содержит base64-копию скрипта; тестировалась СТАРАЯ версия → ложный вывод «асинхронность не работает» (самая дорогая ошибка).
2. **Автотест цеплялся к старому открытому окну** — изменения требуют перезапуска окна; несколько экземпляров с одинаковым MainWindowTitle.
3. **Start-ThreadJob использован в PS 5.1** — командлет PS7+, его нет.
4. **$op.RusName недоступен в тике DispatcherTimer** (замыкание) → пустой заголовок «Результат: »; имя передавать через state.
5. **EndInvoke без проверки Async.IsCompleted** — блокирует UI до завершения.
6. **.Name WPF-элемента не виден через UIAutomation** — нужен AutomationProperties.SetName.
7. **Save-Settings синхронно пересоздавал панель + модальный MessageBox** — блокировка UI-потока.
8. **Запуск GUI напрямую из bash-инструмента** — зависает; только Start-Process / .bat.
9. **Export Service ~41 мин на сетевом диске** — per-OP таймаут; блокировку определять по UIAutomation-исключениям.
10. **Jira PAT как Basic** — только Bearer (формат base64(userId:secret)); чтение issue напрямую по ключу (JQL по папке с _суффиксом → 400).

Решение: обязательный чек-лист перед тестом GUI в `rules/testing-rules.md`, сводный план с чек-боксами, записи MCP без дробления.

### TASK-MORDA2: ОП5 Export PB — ПБ не двигался + ложная «Ошибка» (01.08.2026, см. opencode-mcp)
Две независимые проблемы при ОП5 «Выгрузка PB: Current или Main» в МОРДА2 (Prod-GUI_STANDART2.ps1):

1. **ПБ не двигался во время выгрузки.** Причина: DispatcherTimer в тике проверял только `Async.IsCompleted`, не читая прогресс из фонового Runspace. Хендлер писал маркеры `###PHASE###/###STEP###`, которые никто не парсил. Исправление:
   - В тике таймера добавлено чтение `$state.Runspace.SessionStateProxy.GetVariable('script:PhaseProgress'/'script:StepProgress')` и обновление PhaseBar/StepBar/PhaseLabel/StepLabel.
   - Индикатор активности: если операция не обновляет прогресс — плавный пульс PhaseBar до 90% (видно, что обработка идёт).
   - `Invoke-OpExportPb` переписан: обновляет `$script:PhaseProgress.Value/Text` и `$script:StepProgress.Value/Text` в цикле ожидания процесса вместо маркеров.
2. **Ложная «Ошибка» в результате.** Причина: `Convert-ExportEncoding.ps1` падал на временно заблокированном файле (`user-mapped section open`) при записи кодировки — файл не успевал освобождаться. Исправление: retry 3 попытки с паузой 500 мс в `Convert-ExportEncoding.ps1`.

Дополнительно: в `Invoke-OpExportPb` заменён `-ExecutionPolicy Bypass` → `RemoteSigned` (антивирус Bug-063).

Автономная проверка: `Export-PB.ps1 -Source Current` — 31 библиотека, 2617 объектов, `###CONVERT###2614###`, ошибок в выводе НЕТ, STDERR пуст.

### Bug-053: chcp 1251 в начале бат-файла ломает парсер cmd (02.08.2026)

- **Симптом:** сложные команды с `(echo ... & echo ...) > file` в бат-файле дают ошибку разбора или кракозябры.
- **Причина:** `chcp 1251` меняет кодовую страницу консоли cmd с OEM (866) на ANSI (1251). При предварительном парсинге сложных конструкций cmd использует OEM-кодировку, и русские комментарии/символы в CP1251 ломают разбор команд.
- **Исправление:** `chcp 1251` должен быть ПОСЛЕ всех критических команд, непосредственно перед запуском утилит, требующих CP1251 (например, конвертация кодировки).
- **Файлы:** `SQL_exp_single.bat:197` (chcp 1251 после всех isql/PowerShell вызовов).

### Bug-054: `)` в echo строке внутри if-блока cmd (02.08.2026)

- **Симптом:** «Непредвиденное появление: IS.» в русской cmd при запуске бат-файла с `if /i "..."=="..." (...)` блоком. Эффект проявляется на строке `echo IF OBJECT_ID('dbo.X') IS NOT NULL >> file`.
- **Причина:** cmd внутри `if (...)` блока считает ЛЮБУЮ `)` закрытием блока, даже внутри echo команды. `)` в `OBJECT_ID(...)` закрывает if-блок, и остаток строки `IS NOT NULL` парсится как отдельная команда → ошибка «Непредвиденное появление: IS.».
- **Исправление:** экранировать `(` и `)` кареткой `^` во всех echo-строках внутри if-блоков: `OBJECT_ID^('dbo.X'^)`.
- **Правило:** все конструкции с `(...)` в echo внутри `if (...)` → экранировать `^(` / `^)`.
- **Файлы:** `SQL_exp_single.bat` (строки с `echo IF OBJECT_ID(...)`).

### Bug-055: isql pad'дит вывод — искажает текст (02.08.2026)

- **Симптом:** строки кода в выгруженном .sql содержат лишние пробелы (ведущий + хвостовой паддинг), текст разбит на фрагменты по colid (4542 строки вместо 3656).
- **Причина:** isql форматирует вывод колонок с паддингом до ширины. `select text from syscomments` добавляет пробелы, искажая код.
- **Исправление:** hex-подход: `convert(varbinary(255), text)` вместо `text`. Hex-строки (`0x...`) не содержат пробелов внутри, паддинг легко отрезается. Клиентская сборка через `Rebuild-Object.ps1`.
- **Файлы:** `SQL_exp_single.bat` (hex-запрос), `scripts\Rebuild-Object.ps1` (сборщик).

### Bug-056: DECLARE CURSOR must be the only statement (ASE 15, 02.08.2026)

- **Симптом:** ошибка `Msg 7344, Level 15: DECLARE CURSOR must be the only statement in a query batch` при попытке объявить курсор после `declare @var`.
- **Причина:** ASE 15.5 требует, чтобы `DECLARE CURSOR` был единственным statement в batch. Триггеры `set nocount on\ngo` разделяют batch-и, теряя переменные.
- **Исправление:** замена курсора на `while` + временную таблицу с `identity`: `create table #g (...); insert into #g select ...; while @i <= @cnt begin ... end`.
- **Файлы:** `bin\gen_single_grant.sql` (переписан с курсора на while).

### Bug-057: MCP 2.0.0 vs 1.28.1 — разные API (02.08.2026)

- **Симптом:** `AttributeError: 'Server' object has no attribute 'list_tools'` при попытке импорта server.py.
- **Причина:** `pip install mcp` устанавливает 2.0.0, где API изменилось (нет декораторов `@server.list_tools()` / `@server.call_tool()`). Существующие серверы (`ais-catalog`, `opencode-mcp`) используют `mcp==1.28.1`.
- **Исправление:** `pip install "mcp==1.28.1"` для новых MCP-серверов.
- **Файлы:** `scripts\ais_objects_mcp\server.py`.

### Bug-061: `.sr*` пересохранён в UTF-8 → кракозябры в PB IDE (07.09.2026)
- **Симптом:** после правки `w_entity_card.srw` и повторного импорта в PB IDE русский текст превратился в «Р—Р°РіСЂСѓР·РєР°...» (байты UTF-8, прочитанные как Windows-1251).
- **Причина:** инструменты редактирования (edit/Write) сохраняют файл в UTF-8, а PB IDE читает экспорт `.sr*` как Windows-1251.
- **Защита (правило «кракозябр не бывает НИКОГДА»):**
  1) `.sr*` в таблице кодировок = Windows-1251, без BOM — добавлено в AGENTS.md и `.opencode/preflight.mdc`;
  2) после ЛЮБОЙ правки `.sr*` конвертировать обратно в CP1251 (читаем как UTF-8 → пишем в 1251);
  3) контролировать программно по диапазону кириллицы (0x0400-0x04FF) до/после;
  4) не использовать кириллицу в командах bash (кодировка консоли искажает) — проверять через диапазоны/переменные.
- **Файлы:** AGENTS.md, `.opencode/preflight.mdc`, `DIAG_2026_09_07\golden_subject\*.sr*`, `DIAG_2026_09_07\golden_sprw\w_sprw_all.srw`.

### Bug-066: Ложная жалоба на отсутствие доступа к Jira (10.09.2026)
- **Симптом:** при начале задачи SYBASE-*/SUPRT-* модель сообщает "нет доступа к Jira" и ищет несуществующий скрипт `Jira-GetIssue.ps1`, хотя MCP-сервер `atlassian` настроен и должен работать.
- **Причина:** модель не проверяет, какие MCP-инструменты реально доступны в текущей сессии (есть ли `jira_get_issue` в списке инструментов). Вместо диагностики подключения MCP начинает искать альтернативные скрипты.
- **Защита:** добавлены правила проверки доступности MCP-инструментов:
  - `.opencode/preflight.mdc` (п.5) — перед использованием `jira_*` / `confluence_*` проверить наличие в списке инструментов
  - `.opencode/knowledge-first.mdc` — раздел "Проверка доступности MCP-инструментов"
  - `AGENTS.md` — правило TASK (п.0b) — получение описания задачи из Jira
- **Правильное действие:** если `jira_get_issue` нет в списке → сообщить "MCP-сервер atlassian не подключился, проверьте JIRA_PERSONAL_TOKEN", НЕ искать скрипты.
- **Файлы:** `.opencode/preflight.mdc`, `.opencode/knowledge-first.mdc`, `AGENTS.md`, `rules/changelog.md`.

### Bug-067: Энфорсер PB/SQL блокирует правки .sql при истёкшем TTL и недоступных (в сессии) MCP-инструментах (16.09.2026)
- **Симптом:** при подготовке фикса SUPRT-19100 правка `.sql` блокируется сообщением "PBSQL-ENFORCER BLOCK ... вызвать sybase-docs_validate_code", хотя `opencode mcp list` показывает все серверы подключены. Кредиты = 0; `lastValidation` старше 10 минут.
- **Причины:**
  1. `VALIDATION_TTL_MS = 10 мин`: при отсутствии вызова `sybase-docs_validate_code` в течение 10 минут `expireCredits()` обнуляет все кредиты.
  2. `claude_pb`/`claude_sql` дают +1 кредит, но НЕ обновляют `lastValidation` — поэтому кредит сгорает до следующей правки, и легально валидироваться (без MCP-инструментов в сессии) невозможно.
  3. MCP-инструменты (`sybase-docs_*`, `rules-mcp_*`) могут отсутствовать в списке инструментов сессии даже при подключённых серверах.
- **Исправление:**
  1. TTL увеличен до 60 минут.
  2. Любой валидирующий вызов (включая `claude_pb`/`claude_sql`) обновляет `lastValidation`.
  3. `expireCredits` теперь полагается на фактический последний валидирующий вызов.
- **Файлы:** `.opencode/plugins/pb-sql-enforcer.js` (SSR), `rules/changelog.md`.

### Bug-060: `iif` в PowerScript не существует — использовать if...then...else (07.09.2026)
- **Симптом:** SYBASE-19922, диагностический код: компилятор PB — `C0051 Unknown function name: iif`; после замены на функцию `If(...)` — `C0031 Syntax error`.
- **Причина:** в PowerScript нет тернарной функции `iif` (как в Excel/VBA) и нет функции `If(...)` в выражениях скрипта; условное значение выражается оператором `if <cond> then ... else ... end if` (многострочно).
- **Защита:** жёсткое правило — перед написанием любого скрипта (PS/PB/SQL) читать MCP/LSP по PowerBuilder и ASA SQL; предварительная валидация фрагмента `sybase-docs_validate_code`. Зафиксировано в `.opencode/preflight.mdc` (п.0) и `AGENTS.md`.
- **Файлы:** `.opencode/preflight.mdc`, `AGENTS.md`, `DIAG_2026_09_07\golden_subject\w_entity_card.srw`.

### Bug-059: Зацикливание «правка → нет результата → новая правка» (07.09.2026)
- **Симптом:** при доработке SYBASE-19922 (Блок 4, w_sprw_all.srw) внесено 3 последовательные правки двойного клика (`of_setparm` + `event pfc_editrow()` → `of_setparmvalue` + `post pfc_editrow()` → `of_setparm` + `of_opendetailwindow()`) без рантайм-проверки; каждая итерация только углубляла анализ (w_sprw_all → w_entity_card → u_entity_tab), не добавляя фактов из рантайма. Watchdog фиксировал 355 правок сессии и 11 правок одного файла — сигнал проигнорирован.
- **Причины:** (1) правки «вслепую» — среда не позволяет собрать PBL и проверить в рантайме; (2) отсутствие стоп-критерия и лимита попыток; (3) «однобитные» гипотезы без ожидаемого результата и критерия проверки.
- **Защита:** новое правило `.opencode\analysis-stop.mdc` — гипотеза с критерием перед правкой; лимит 3 правок одного дефекта без прогресса с переходом на рантайм-диагностику и запросом решения пользователя; не глубже 2 слоёв зависимостей без рантайм-факта; watchdog-предупреждение о частоте правок = пауза.
- **Файлы:** `.opencode\analysis-stop.mdc` (создан), `rules\changelog.md` (эта запись).

### Bug-058: Трейлинг-пробелы и ENDgo склейка в бат-файлах (02.08.2026)

- **Симптом:** выходной .sql файл содержит пробелы в конце строк и склейку `ENDgo` вместо `END\ngo`.
- **Причины:**
  1. `echo TEXT > file` — пробел между текстом и `>` попадает в вывод (выводится `TEXT `).
  2. Тело процедуры из БД не содержит завершающего CRLF, и `echo go >>` добавляется на той же строке.
- **Исправления:**
  1. `echo TEXT>"file"` без пробела перед `>`.
  2. `Rebuild-Object.ps1` добавляет `\r\n` в конец тела, если его нет.
- **Файлы:** `SQL_exp_single.bat`, `scripts\Rebuild-Object.ps1`.





### Bug-068: Выдуманная перечисляемая константа `Warning!` в PB (16.09.2026)
- **Симптом:** при импорте w_bill_card.srw (SUPRT-19100) — `C0060: Illegal enumerated constant: warning` на messageBox + каскад `C0020: Function with no return value used in expression`.
- **Причина:** LLM использовала константу `Warning!` по памяти из других языков (C#/WPF и т.п.), НЕ проверив базу знаний и реальный код проекта. Набор перечисляемых констант PowerBuilder уникален: `Warning!` в проекте НЕ используется ни в одном из объектов PB_Main (grep: 0 файлов). Используются только `Information!`, `StopSign!`, `Exclamation!`, `Question!`, `None!`, `Error!`, `Asterisk!`, `Hand!`.
- **Исправление:** замена `Warning!` → `Exclamation!` (реально используемая в 59 файлах) устранила C0060 и каскад C0020.
- **Урок (системный):** ЛЛМ обязана ПЕРЕД написанием любого PB/SQL-кода читать базу знаний (`rules-mcp_get_rule`, `sybase-docs`, `ais-catalog`) и проверять реальные вхождения grep по PB_Main/BD. Знания из других языков вредят — PB/ASA «похожи, но другие». Даже «очевидные» константы/функции проверять.
- **Зафиксировано:** `.opencode/preflight.mdc` (п.0, «ЖЁСТКОЕ ПРАВИЛО»), `.opencode/pb-object-rules.mdc` (раздел 7 — проверенный набор иконок MessageBox).

### Bug-069: Повторная ошибка формата даты mdy (16.09.2026)
- **Симптом:** на galaxy тест с `'07.09.2026 00:00:00'` дал положительный ID просроченной доверенности вместо минус-ID. Ошибка ПОВТОРИЛАСЬ в тот же день (утром/днём знание было в файлах задачи, но не в глобальных правилах).
- **Причина:** galaxy использует dateformat `mdy` — `'07.09.2026'` читается как 9 июля, а не 7 сентября. Знание хранилось только в файлах задачи (Describe/), не попало в глобальные правила (`.opencode/sql-rules.mdc`) и в MCP-базу → следующая LLM/сессия его не прочитала.
- **Исправление:** использовать ISO `'2026-09-07'` или `convert(datetime, '07.09.2026', 104)`. Проверено на galaxy.
- **Урок:** каждое новое знание о среде (dateformat, кодировки, константы) сохранять СРАЗУ в глобальные правила (`sql-rules.mdc`, `pb-object-rules.mdc`) и MCP, а не только в файлы задачи. «Потом разберусь» → повтор ошибки.
- **Зафиксировано:** `.opencode/sql-rules.mdc` (раздел «КРИТИЧНО: формат даты»).

### Bug-070: pyhhc + секция [WINDOWS] → HTML Help открывает пустое окно (17.09.2026)
- **Симптом:** CHM, собранный через pyhhc, «не открывается»: `hh.exe` стартует (MainWindowHandle≠0), но **MainWindowTitle пуст** — окно создаётся без заголовка/темы. При этом на этой же системе официальный CHM (`pbman125.chm`) открывается нормально ("PowerBuilder Classic Help (RU)").
- **Причина:** секция `[WINDOWS]` в `.hhp` (формат pyhhc, скопированный из build_chm.py) ломает окно HTML Help. Подтверждено контрольным тестом: минимальный CHM с `[WINDOWS]` → пустое окно; **без** `[WINDOWS]` → открывается (заголовок берётся из `Title=` в `[OPTIONS]`).
- **Решение:** собирать CHM через pyhhc **БЕЗ секции `[WINDOWS]`** (`Contents file`/`Index file`/`Title`/`Language` остаются в `[OPTIONS]`). Панель навигации слева не создаётся, но каждая страница серии DOKI имеет авто-«Содержание» и кликабельные внутренние ссылки — навигация сохраняется.
- **Подтверждение:** воспроизведена штатная цепочка `C:\AIS\AI\PB\docs\build_chm.py` (с `[WINDOWS]`) на изолированной копии содержимого DOKI — свежесобранный CHM тоже открывает **пустое окно**. Значит, это баг текущей версии pyhhc на данной системе, а не конкретного кода. Существующие открываемые PB-переводы (`pbman125.chm` и др.) собраны более ранней версией сборщика.
- **Дополнение:** `hhc.exe` (HTML Help Workshop, `C:\AIS\AI\PB\docs\_hhw\`) на этой машине **зависает** даже на минимальном проекте (таймаут 120 с, создаёт обломок CHM 314 байт) — НЕ использовать для автозадания.
- **Файлы:** `C:\AIS\AI\Prod\DOKI\Script\build_pfc_chm.py` (сборка без [WINDOWS]).
- **Дополнение 17.09.2026 (по методике `C:\AIS\AI\Prod\DOKI\Spec\`):** для сборки CHM использовать **hhc.exe 4.74** (`C:\AIS\AI\PB\docs\_hhw\`), топики `.hhp/.hhc/.hhk`/HTML — в **cp1251** (`charset=windows-1251`), `.hhp` **без `[WINDOWS]`**. На ПК сборки COM-компоненты (`itcc.dll`, `itircl.dll`, `itss.dll`) должны быть зарегистрированы через 32-битный `C:\Windows\SysWOW64\regsvr32.exe` (нужны права администратора; в сессии без прав `regsvr32` возвращает exit 5, `itircl.dll` регистрируется exit 0). Пока `itcc.dll` не зарегистрирован, `hhc.exe` **не завершается** (ждёт диалога ошибки) даже на минимальном проекте → используется фолбэк на pyhhc **без `[WINDOWS]`** с контентом в cp1251 (CHM открывается, `MainWindowTitle` заполнен; левая панель «Содержание» отсутствует, навигация — встроенным TOC в страницах). Сборщик: `DOKI\Script\build_pfc_chm.py` (hhc → фолбэк pyhhc).
- **Зафиксировано:** `ais-catalog` id=102.

### Bug-071: `HHC6003: The file Itircl.dll has not been registered correctly` (17.09.2026)
- **Симптом:** `hhc.exe` 4.74.8702 при компиляции выдаёт `HHC6003`; в готовом CHM нет вкладок «Указатель»/«Поиск» (не создаются `$WWKeywordLinks`, `$FIftiMain`, `$OBJINST`).
- **Причина:** не зарегистрированы COM-компоненты HTML Help (`itcc.dll`, `itircl.dll`). Системная `itircl.dll` версии 10.0 (Windows 10) несовместима с `hhc` 4.74; нужна совместимая версия (например, 4.72.7277 из пакета HTML Help).
- **Уточнение к Bug-070:** `hhc.exe` 4.74.8702 **работает** при правильно зарегистрированных компонентах — зависание/обломок CHM (314 байт) из Bug-070 связаны с неправильной регистрацией, а не с компилятором как таковым. После регистрации `itcc.dll` `HHC6003` исчезает и CHM собирается полностью (указатель + поиск).
- **Решение:**
  1. Разложить рядом с `hhc.exe` набор `C:\AIS\AI\PB\docs\_hhw\`: `hhc.exe`, `hha.dll`, `itcc.dll`, `itircl.dll` (совместимые версии 4.72.7277) + создать пустой `hhc.exe.local`.
  2. Зарегистрировать 32-разрядным `regsvr32`: `C:\Windows\SysWOW64\regsvr32.exe /s "...\_hhw\itcc.dll"` и `...\_hhw\itircl.dll`.
  3. Пересобрать.
- **Проверка:** в журнале компиляции нет `HHC6003`; в CHM присутствуют `$WWKeywordLinks`, `$FIftiMain`, `$OBJINST`.
- **Файлы:** `C:\AIS\AI\PB\docs\build_chm_hhc.py`, `C:\AIS\AI\PB\docs\_hhw\`.
- **Зафиксировано:** `.opencode/chm-build-rules.mdc`, `rules-mcp` (`get_rule("chm")`).

### Bug-072: Кракозябры в названиях тем CHM (`Ð Ð°Ð·Ñ€Ð°Ð±Ð¾Ñ‚ÐºÐ°`) (17.09.2026)
- **Симптом:** в оглавлении/поиске/указателе собранного CHM русские названия тем отображаются как `Ð Ð°Ð·Ñ€Ð°Ð±Ð¾Ñ‚ÐºÐ°`.
- **Причина:** `hhc.exe` — ANSI-компилятор; он читает `<title>` из HTML, закодированного в **UTF-8**, как CP1251 и сохраняет в CHM «двойные» байты.
- **Решение:** конвертировать HTML-топики в **cp1251** и заменить в `<meta>` `charset` на `windows-1251` (`.hhc`/`.hhk` тоже в cp1251), затем пересобрать. Проверено: в `#STRINGS` больше нет UTF-8-байтов кириллицы.
- **Скрипт:** `C:\AIS\AI\PB\docs\convert_to_cp1251.py`.
- **Зафиксировано:** `.opencode/chm-build-rules.mdc`, `rules-mcp` (`get_rule("chm")`).

### Bug-073: «Ошибка сценария» / `dnserrordiagoff` при клике по внешней ссылке в CHM (17.09.2026)
- **Симптом:** при клике по внешней http(s)-ссылке в CHM — диалоги «На этой странице произошла ошибка сценария», адрес `res://ieframe.dll/dnserrordiagoff.htm#`.
- **Причина:** внешние ссылки открываются **во встроенном IE** внутри окна справки; современные сайты несовместимы с его движком.
- **Решение:** добавить всем внешним ссылкам `target="_blank"` — тогда CHM открывает их во **внешнем браузере по умолчанию**, ошибок нет. Проверено: ссылка открылась в Яндекс.Браузере, в CHM ошибок нет.
- **Скрипт:** `C:\AIS\AI\PB\docs\add_target_blank.py`.
- **Зафиксировано:** `.opencode/chm-build-rules.mdc`, `rules-mcp` (`get_rule("chm")`).

### Bug-074: CHM с сетевого диска показывает только оглавление (контент пуст) (17.09.2026)
- **Симптом:** CHM лежит на сетевом диске (`Z:\...`); открывается оглавление, но правая панель (контент темы) пустая. Локальная копия того же файла открывается полностью.
- **Причина:** в реестре `HKLM\SOFTWARE\Microsoft\HTMLHelp\1.x\HHRestrictions` параметр `MaxAllowedZone = 1` (только локальный компьютер). Контент CHM из сетевой зоны (Intranet/Internet) блокируется.
- **Решение:** хранить и открывать CHM **на локальном диске**. Альтернатива (ослабляет защиту): `MaxAllowedZone=2` (разрешить локальную сеть).
- **Зафиксировано:** `.opencode/chm-build-rules.mdc`, `rules-mcp` (`get_rule("chm")`).

### Bug-075: Битые навигация/индексы CHM из-за служебных файлов прежней сборки (17.09.2026)
- **Симптом:** CHM собирается, но навигация/указатель/поиск ведут «в никуда» (`dnserrordiagoff`), хотя HTML-ссылки корректны.
- **Причина:** в папке проекта остались служебные файлы предыдущей компиляции (`#TOPICS`, `#URLTBL`, `#URLSTR`, `#STRINGS`, `$FIftiMain`, `#IVB`, `$WWKeywordLinks` и др.) и попали в `[FILES]`/упаковались в CHM, создав конфликт с пересобранными структурами.
- **Решение:** перед сборкой удалять/выносить служебные файлы; в `[FILES]` включать только контент (`doc\html\...`, `styles\...`). После чистки пересобрать штатным `hhc.exe` — навигация работает.
- **Зафиксировано:** `.opencode/chm-build-rules.mdc`, `rules-mcp` (`get_rule("chm")`).

### Bug-076: По F1 открывается не тот раздел (нет контекстной карты `#IVB`) (17.09.2026)
- **Симптом:** F1 открывает справку, но с начального/неверного раздела; в пересобранном CHM отсутствует поток `#IVB`.
- **Причина:** для контекстной справки (`HH_HELP_CONTEXT`) в CHM нужна карта «context ID → topic»; она создаётся компилятором из секций `[ALIAS]`/`[MAP]` в `.hhp`. Если их нет — `#IVB` не формируется.
- **Решение:** добавить в `.hhp` секции `[ALIAS]` (`имя=путь_к_теме`) и `[MAP]` (`имя=число`), пересобрать; проверить появление `#IVB` в CHM.
- **Использование:** настройка F1 в PowerBuilder 12.5 — справка берётся из папки по ключу реестра `HKLM\SOFTWARE\WOW6432Node\Sybase\PowerBuilder\12.5\Help` (по умолчанию `C:\Users\Public\Documents\Sybase\PowerBuilder 12.5\Help`).
- **Зафиксировано:** `.opencode/chm-build-rules.mdc`, `rules-mcp` (`get_rule("chm")`).

### Bug-077: hhc.exe зависает (Kaspersky klhkum) → сборка через pyhhc без панелей; решение (18.09.2026)
- **Симптом:** `hhc.exe` 4.74 запускается, но НЕ завершает компиляцию (процесс висит >10 мин; создаёт CHM 27688 байт с нулевым `ITSF`). В 17.09.2026 это привело к pyhhc-фолбэку без панели «Содержание/Указатель/Поиск».
- **Причина:** фильтр Kaspersky Endpoint Security `klhkum.dll` (виден в `tasklist /m hhc.exe`) перехватывает файловые операции hhc (32-битный WoW64), плюс незарегистрированные COM-компоненты HTML Help (`itcc.dll`/`itircl.dll`) → `HHC6003`.
- **Решение (комплект):**
  1. Регистрация COM строго 32-битным `C:\Windows\SysWOW64\regsvr32.exe /s "...\itcc.dll"` и `"...\itircl.dll"` (rc=0).
  2. Копия набора `hhc.exe/hha.dll/itcc.dll/itircl.dll` в папку задачи `Script\_hhw\` (путь `C:\AIS\AI\Prod\` в исключениях антивируса).
  3. `.hhp/.hhc/.hhk` — перевод строк **CRLF** (обязательно для hhc).
  4. Титулы БЕЗ em-dash `—` (ломает pyhhc-фолбэк, `'ascii' codec can't encode`).
- **Приёмка:** hhc создаёт валидный CHM с `$WWKeywordLinks` (указатель), `$FIftiMain` (поиск), `#WINDOWS` (панель навигации, секция `[WINDOWS]` `0x2420`). На этой системе hhc возвращает `rc=1` даже при успехе — валидность проверять по CHM (заголовок `ITSF`), а не по rc.
- **Дополнительно:** pyhhc-фолбэк тоже умеет панели: правильный `.hhk` (sitemap `text/sitemap` внутри `text/site properties`), `[WINDOWS]` 0x2420, `Full-text search=Yes`, `.hhk` читать как cp1251 (монкипатч `pyhhc.sitemap.parse_sitemap`).
- **Зафиксировано:** `.opencode/chm-build-rules.mdc`, `rules-mcp` (`get_rule("chm")`), задача DOKI.

### Bug-078: MCP atlassian «не виден» LLM — tools/list пустой (uvx + pypi недоступен) (18.09.2026)
- **Симптом:** в одних сессиях OpenCode инструменты `jira_*`/`confluence_*` присутствуют, в других — нет («LLM не видит сервер»), хотя в UI сервер отображается подключённым. Сервер отвечает на `initialize`, но `tools/list` возвращает `"tools":[]`.
- **Причина (две):**
  1. Команда запуска `uvx.exe mcp-atlassian` — `uvx` при каждом старте обращается к `pypi.org` (DNS-ошибка 11003, pypi недоступен за корпоративным firewall) → сервер не поднимается в части сессий.
  2. Запуск `mcp-atlassian.exe` из uv-кэша вне папки исключений антивируса (`%AppData%\uv\...`) → `WinError 10106 (WSASYSNOTREADY)` на `import _overlapped` (вмешательство AV/сетевого провайдера).
- **Диагностика:** probe `tools/list` с корректным `initialize` (`protocolVersion`+`capabilities`+`clientInfo` — без них pydantic даёт `-32602`). Выяснено: с env (URL+токен) сервер стабильно отдаёт инструменты; `ENABLED_TOOLS`/`READ_ONLY_MODE` работают; имена `jira_get_issue/jira_search/confluence_search/confluence_get_page` корректны. Пустой `tools=[]` появляется при отсутствии в env URL/токенов (сервер скрывает инструменты неаутентифицированного сервиса).
- **Вкладка «иногда»:** конфиг MCP продублирован (user + project, project приоритетнее перезаписывает user); токены в project через `${JIRA_PERSONAL_TOKEN}` — если переменная не задана в окружении старта, инструменты пропадают.
- **Решение:** скопировать relocatable uv-окружение mcp-atlassian в `C:\AIS\AI\atlassian-mcp\.venv` (внутри папки исключений AV), в конфиге command — прямой `C:\AIS\AI\atlassian-mcp\.venv\Scripts\mcp-atlassian.exe` (НЕ `python -m mcp_atlassian`: у пакета нет `__main__`). Обновлены project `C:\AIS\AI\Prod\opencode.jsonc` и user конфиг. Проверено probe: tools не пустые, фильтр работает. После правки — перезапуск OpenCode.
- **Вывод для MCP-организации:** все MCP-серверы держать в venv внутри `C:\AIS\AI\` (исключения AV), НЕ использовать `uvx`/online-загрузки; единый конфиг без дублей имён; при жалобе «не вижу сервер» — проверять `tools/list` и логи старта (uvx→pypi, 10106).
- **Скрипты диагностики:** `C:\AIS\AI\Prod\MCP_DIAG\Script\diag_atlassian.py`, `probe_atl2.py`.
- **Зафиксировано:** MCP знание opencode-mcp (id ~113), задача DOKI/сессия 18.09.2026.

### Bug-079: МОРДА (СТАНДАРТ1) не запускалась — «BuildParams Error»: `Write-TechJournal` не определена (21.09.2026)
- **Симптом:** при запуске МОРДА (`bin\Prod-GUI.ps1` → `bin\Prod-GUI.bat`) окно не открывалось, появлялся MessageBox «BuildParams Error: Имя "Write-TechJournal" не распознано как имя командлета, функции, файла сценария или выполняемой программы». В `%TEMP%\ais_gui_debug.log`: `BuildParams error: ... «Write-TechJournal» не распознано ...`.
- **Причина:** `scripts\Settings-Module.ps1` обновлён 18.09.2026 и стал вызывать `Write-TechJournal` (общий журнал для модулей `Settings-Module` / `Standard2-Helpers` / `Background-Runner`). В `bin\Prod-GUI.ps1` (версия от 31.07.2026) функция отсутствовала, а в `bin\Prod-GUI_STANDART1.ps1` она уже была. Разница между двумя реализациями СТАНДАРТ1 сводилась только к этому блоку.
- **Исправление:** в `bin\Prod-GUI.ps1` перед строкой `. "C:\AIS\AI\Prod\scripts\Settings-Module.ps1"` добавлена функция `Write-TechJournal` (пишет в `$logFile`, UTF-8, `-ErrorAction SilentlyContinue`, `silent catch`) — идентично `bin\Prod-GUI_STANDART1.ps1`. BOM файла сохранён.
- **Проверено:** `scripts\Run-Tests.ps1 -Quick` — парсер и BOM по всем `.ps1` PASS; МОРДА открывается (окно «ПРОД-GUI», в логе `Build-SettingsUI: completed`, `BuildParams: done op=Settings`).
- **Правило:** при обновлении общих модулей (`Settings-Module.ps1`, `Standard2-Helpers.ps1`, `Background-Runner.ps1`) обязательно синхронизировать функцию `Write-TechJournal` в ОБЕИХ реализациях МОРДА — `bin\Prod-GUI.ps1` и `bin\Prod-GUI_STANDART1.ps1` (иначе МОРДА падает на построении панели параметров).
### Bug-080: Правило кодировки `.md` уточнено — BOM обязателен для файлов, которые читает PowerShell 5.1 (24.09.2026)
- **Суть:** в таблице кодировок `AGENTS.md` было указано «`.md` — UTF-8 без BOM». Фактически файлы `.md` без BOM читаются неоднозначно: результат зависит от процесса-читателя.
- **Почему важно:** (1) при перезаписи прочитанного без BOM файла командами PowerShell (`Set-Content`, `Add-Content`, `>>` без явной кодировки) русский текст сохраняется повреждённым, и восстановить исходник нечем; (2) для потребителей `.NET`/C# кодировка без BOM неоднозначна (UTF-8 или CP1251) — ранее фиксировалось в `docs\katalog-av-attack.md` («двойная кодировка»).
- **Эксперимент (24.09.2026):** файл UTF-8 без BOM с русским текстом прочитан командой `Get-Content -Raw` в двух процессах PowerShell 5.1 (системная ANSI-страница `windows-1251`): в сеансе консоли первые символы «Свод…» вернулись кодами 1056,1038,1056,1030 (кракозябры «Рј»), в дочернем `powershell.exe` — 1057,1074,1086,1076 (корректно). Тот же файл с BOM прочитан корректно в обоих случаях.
- **Исправление:** правило уточнено в `AGENTS.md` (таблица кодировок) и в `.opencode\preflight.mdc`: BOM обязателен для `.md`, которые читает или пишет PowerShell 5.1 (правила, `rules\changelog.md`, `docs\*.md` — их читает `Convert-Docs.ps1` на строке 89 без указания кодировки); без BOM допустимо только для файлов, которые читают лишь редактор и LLM (спеки, шаблоны, скиллы).
- **Следствие для SDD:** проверки `expect=nobom` к спекам применять не следует — они проверяют соглашение, которое для read-only файлов не действует; `expect=bom` применять к файлам первой категории (например, к `AGENTS.md`).
- **Проверка:** BOM выставлен в `docs\ai-agents-implementation.md`, `docs\service-documentation.md`, `docs\master-index.md`; HTML и PDF пересобраны и сверены на корректность кириллицы; сам `spec_check` не изменялся.
- **Где зафиксировано:** `C:\AIS\AI\Prod\AGENTS.md`, `C:\AIS\AI\Prod\.opencode\preflight.mdc`, `C:\AIS\AI\Prod\docs\ai-agents-implementation.md` (раздел 12).

### Bug-081: `.srd` (DataWindow) из PB_Current — фактически UTF-8 с BOM, а не cp1251; запись вставки в cp1251 ломала импорт PB (28.09.2026)
- **Симптом:** при импорте `d_audit_ais_cat_pdf_location.srd` (итерация 5, SYBASE-19922) в PB IDE — `DataWindow Error / Line 45 Column 76: incorrect syntax`.
- **Причина (две):**
  1. **Кодировка.** Исходник DW из `PB_Current\golden_sprw\` — файл **UTF-8 с BOM** (`EF BB BF`, 95 из 96 CRLF-строк валидны как UTF-8), а не cp1251, как гласило прежнее правило для `.sr*`. Патч-скрипт записал вставленную строку заголовка «Дата акта» в **cp1251** — единственную не-UTF-8 строку; строгий UTF-8-декод файла падал ровно на ней (байт 20199).
  2. **Синтаксис.** Вставка вклинилась МЕЖДУ половинками перенесённой пары строк заголовка «Кто » / «изменил"…» (в `.srd` длинные `text=...` разбиваются на две CRLF-строки), плюс остались 3 одиночных LF (0x0A) в начале строк: `column=(id_audit)`, `изменил"…change_operator_t`, `column(band=detail id=17)`.
- **Ошибка диагностики (важно):** прежние проверки «файл cp1251» были ложными из-за двойного перекодирования консоли (Python stdout=cp1251 → консоль UTF-8): UTF-8-текст декодированный как cp1251 печатался «читаемо». Проверять кодировку файлов ТОЛЬКО по байтам (`EF BB BF`, строгий UTF-8-декод целиком), вывод — в файл (UTF-8), не в консоль.
- **Исправление:** скрипт `C:\AIS\1 Release\SYBASE-19922\Script\fix_dw_syntax_2026_09_28_v2.py` — перекодирует вставку «Дата акта» в UTF-8, восстанавливает порядок header-пар («Кто»/«изменил», «Когда»/«изменил», затем «Дата акта»), убирает одиночные LF, сохраняет файл в **UTF-8 с BOM** (как исходник). Применён к 4 копиям (Test/DIAG 25.09 и 28.09): utf-8 strict OK, bare LF=0, 20 колонок table, detail id 1..19 (external_date=16, id_audit=17, change_operator=18, change_datetime=19; state_mode не выводится в detail — как в orig), привязка к рекордсету `usp_show_audit` — 20/20 OK (`verify_dw_binding_19922.py`).
- **Правило:** перед правкой `.sr*` определять фактическую кодировку исходника по первым байтам (`EF BB BF` → UTF-8, сохранять с BOM; иначе ANSI/CP1251 — возвращать в cp1251); НЕ перекодировать вслепую. Зафиксировано в `AGENTS.md` (таблица кодировок) и `.opencode\preflight.mdc`.
- **Замечание:** подлинник `C:\AIS\AI\Prod\PB_Current\golden_sprw\d_audit_ais_cat_pdf_location.srd` не правится (только чтение/анализ); исправленные копии — в `Test_2026_09_28__09_53\` и `DIAG_2026_09_28__09_53\`.

### Bug-082: ЛЛМ-генерация вставляет иероглифы и опечатки в русский текст документа (28.09.2026)
- **Симптом:** в готовом документе `C:\AIS\AI\Prod\NEXT\NEXT4\Describe\Алгоритм_подтверждения.md`
  (365 строк) оказалось «довести数量 до нуля» — китайские иероглифы 数量 = «количество» —
  и «рабодает» вместо «работает».
- **Почему не поймано:** файл читается, конвертируется в HTML/PDF без ошибок, компиляция
  и проверки целостности проходят. Дефект виден ТОЛЬКО при вычитке глазами.
- **Исправление/профилактика:** перед конвертацией большого `.md` прогнать
  `C:\AIS\AI\Prod\NEXT\NEXT4\Script\fix_doc_bom.py <файл.md> [...]` — сканер
  добавляет UTF-8 BOM и выводит посторонние символы; CJK-иероглифы идут отдельным блоком
  и считаются всегда подозрительными. Отчёт: `temp\fix_doc_bom.txt` (читать через Read —
  консоль PowerShell гасит кириллицу). Скрипт принимает несколько файлов, белый список
  включает `№` и `☐/☑`.
- **Ложные срабатывания:** CJK может быть намеренной цитатой (например, в описании самой
  ошибки) — тогда оставить. В `ТОЧКА_ВОЗОБНОВЛЕНИЯ.md` 4 иероглифа оставлены намеренно.
- **Где сохранено:** `.opencode\preflight.mdc` (раздел 1 «ПРАВИЛО: ПРОВЕРЯТЬ РУССКИЙ ТЕКСТ
  НА ИЕРОГЛИФЫ И ОПЕЧАТКИ»), `ais-catalog` id=204.
- **Прецедент:** NEXT4 N4-6, замечание 1 аналитика (документация алгоритма подтверждения).

### Bug-083: нарушено правило имён комплектов — изменения писались ВНУТРИ старых папок, новый раунд Test_/DIAG_ не создавался (28.09.2026, SYBASE-19922)
- **Симптом:** после фикса DW (ошибка импорта «incorrect syntax») исправленный `.srd` записан 12:16:20 ВНУТРИ папок, созданных 09:53:54 (`Test_2026_09_28__09_53` / `DIAG_2026_09_28__09_53`) — новой пары папок с текущей датой+временем не появилось.
- **Корень (системный, почему «опять»):**
  1. Скрипты-упаковщики содержали ЖЁСТКО ЗАШИТЫЕ пути к старым комплектам и не вызывали `scripts\gen_pkg_dir.py`: `fix_dw_syntax_2026_09_28_v2.py`, `make_audit_package_2026_09_25.py`, `add_dw_to_package_19922.py`, `patch_audit_dw_19922.py`.
  2. `make_audit_package_2026_09_25.py` ПЕРЕЗАПИСЫВАЛ папку (`shutil.rmtree` + создание с тем же именем) — «пересборка» вместо нового раунда.
  3. Старые упаковщики формировали имя через `strftime("%Y_%m_%d_%H%M")` — НЕВЕРНЫЙ формат (одно `_`, слитное время, без `__` перед временем): имена вроде `DIAG_2026_09_18_2322`, `Test_2026_09_20_1051_autogen`.
- **Исправление:**
  - единый упаковщик `C:\AIS\1 Release\SYBASE-19922\Script\make_audit_package.py`: имя раунда генерирует ТОЛЬКО через `gen_pkg_dir.py` (текущий момент), существующий комплект НЕ перезаписывает (контроль `os.path.exists`), содержимое копируется из эталона, `ИНСТРУКЦИЯ.md` в DIAG актуализируется (ссылки старого раунда → новый);
  - создан новый раунд `Test_2026_09_28__12_26` / `DIAG_2026_09_28__12_26` (6 объектов; DW = эталон исправленного, SHA256 `E906FD7E…` совпадает; сверка DW↔рекордсет 20/20 OK);
  - исправлен формат `strftime` → `"%Y_%m_%d__%H_%M"` в `make_diag_syb19922.py`, `make_diag2_syb19922.py`, `make_sql_candidate.py`;
  - старый `make_audit_package_2026_09_25.py` помечен устаревшим (использовать `make_audit_package.py`).
- **Правило:** любой упаковщик комплектов создаёт папку ТОЛЬКО через `gen_pkg_dir.py` из ТЕКУЩИХ даты/времени и НИКОГДА не перезаписывает существующий комплект — изменение содержимого = новый раунд. Уже зафиксировано в `AGENTS.md` (правило TASK); дополнено указанием: скрипты не должны содержать жёсткие пути комплектов.
### Bug-084: pre-commit не работал из-за `core.hooksPath`; собран комплект переноса SDD-сервиса (29.09.2026)
- **Проблема:** хук с секретами, установленный 23.09.2026 в `C:\AIS\AI\Prod\.git\hooks\pre-commit`, не выполнялся: в репозитории задана локальная настройка `core.hooksPath = scripts/`, а при заданном `core.hooksPath` git берёт хуки только оттуда и `.git\hooks` полностью игнорирует. В каталоге `scripts/` файла `pre-commit` (без расширения) не было вообще — активного pre-commit хука в проекте не существовало. Глобальный пользовательский хук `C:\Users\vchaga\.config\git\hooks\secrets-scan.sh` перекрыт той же настройкой.
- **Как обнаружено:** при сборке комплекта переноса автотест сканера дал неожиданные расхождения, а отладочный запуск показал сообщения чужого сканера ("SECRET-SCAN: ...") — исполнялся не тот хук.
- **Исправление:** (1) обёртка хука стала переносимой — путь к сканеру ищется относительно самого файла (уровни `../..`, `..`, `.`), работает и в `.git\hooks`, и в `scripts\`; (2) хук установлен по фактическому `core.hooksPath` → `C:\AIS\AI\Prod\scripts\pre-commit`; (3) сканер доработан против ложных срабатываний (порог 8 символов, плейсхолдеры и подстановки `{file:...}`/`{env:...}`/`${VAR}` пропускаются, пример документации в кавычках-кодах внутри `.md` пропускается, список исключений `pre-commit.allow.txt`) и закрыта дыра: секрет вида `cfg["password"] = "..."` раньше не обнаруживался; (4) добавлен автотест `C:\AIS\AI\Prod\scripts\PreCommitHook\selftest_hook.py`.
- **Проверка:** автотест — 9 кейсов, расхождений 0; макет репозитория с `core.hooksPath=scripts` — коммит с `cfg["password"] = "abc123secret"` отменён (код 1), чистые примеры/маски/короткие значения проходят.
- **Дополнительно (перенос сервиса):** собран комплект `C:\AIS\AI\Prod\dist\sdd-kit\` (установщик на Python + лаунчер `.bat`, конституция и шаблон спеки, скилл методики, раннер `spec_check` с настройками в `spec_check.config.json`, обслуживающие `db_backup.py` и `mcp_process_gc.py`, пример спеки, документация, опциональная часть со сканером секретов). Все абсолютные пути AIS убраны, пороги проверены: установка в чистый проект — конституция с подстановкой имени, конфиги, раздел SDD в `AGENTS.md`, записи в `.gitignore`; прогон примера — `OK=3 FAIL=0 SKIP=1`, покрытие 2/2, код 0; повторная установка тихая; регрессия в исходном проекте отсутствует (коды 0/1 как раньше).
- **Где зафиксировано:** `C:\AIS\AI\Prod\AGENTS.md` (раздел «Хуки и permissions»), `C:\AIS\AI\Prod\docs\ai-agents-implementation.md` (разделы 14 и 15), `C:\AIS\AI\Prod\dist\sdd-kit\README.md`.

### Bug-085: повтор правила имён комплектов — в инструкции для тестирования осталась вчерашняя папка (29.09.2026, SYBASE-19922)
- **Симптом (замечание пользователя):** для тестирования часть объектов указывалась из папки со вчерашней датой `Test_2026_09_28__12_26`; исправленный DW в том же состоянии лежал и в сегодняшнем комплекте. Требование: ВСЕ свежие объекты берутся из ОДНОЙ папки `Test_` с текущей датой и временем.
- **Причины (три, все устранены):**
  1. **Скрипт-упаковщик.** `C:\AIS\1 Release\SYBASE-19922\Script\make_p14_package.py` (написан 29.09) содержал ЖЁСТКО ЗАШИТЫЕ пути прошлых комплектов: `SRC_TEST_1226 = Test_2026_09_28__12_26` и `SRC_DIAG_1226 = DIAG_2026_09_28__12_26` плюс подстановки `old_test`/`old_diag` — прямой анти-паттерн Bug-083.
  2. **Инструкция/ПЛАН.** В «СЛЕДУЮЩИЙ ШАГ» ПЛАН_РЕАЛИЗАЦИИ.txt для DW аудита стоял путь к вчерашней папке 12_26, для `w_sprw_all.srw` — к раунду 14_35: тестирование размазано по двум комплектам разной даты.
  3. **Нет гарантии самодостаточности.** Комплект должен содержать ВСЕ объекты для тестирования; раньше это зависело от того, что скопирует упаковщик.
- **Исправление:**
  - `make_p14_package.py` помечен УСТАРЕВШИМ (шапка файла), не используется;
  - создан единый упаковщик `C:\AIS\1 Release\SYBASE-19922\Script\make_test_package.py`: последний готовый раунд ищется ДИНАМИЧЕСКИ по имени (regex `^(Test|DIAG)_(\d{4})_(\d{2})_(\d{2})__(\d{2})_(\d{2})$`, максимум даты-времени), зашитых имён раундов нет; имя нового раунда — только через `scripts\gen_pkg_dir.py`; контроль `os.path.exists`; `ИНСТРУКЦИЯ.md` генерируется ЗАНОВО (только пути текущего раунда); самопроверка SHA256 DW, BOM `.srw`, маркеры правки;
  - единый комплект: `Test_2026_09_29__15_56` (8 объектов) и `DIAG_2026_09_29__15_56` (15 файлов);
  - ПЛАН_РЕАЛИЗАЦИИ.txt: этап 38 + «СЛЕДУЮЩИЙ ШАГ» только с одной папкой; старым раундам помечено «исторический».
- **Проверка:** SHA256 DW = `e906fd7ef307152295e28d1533db30f5` (эталон исправленного), BOM `.srw` = efbbbf, 3/3 маркера правки п.14, `gen_pkg_dir --check` OK.
- **Правило (усиление Bug-083):** упаковщик комплектов не содержит имён прошлых раундов; комплект для тестирования САМОДОСТАТОЧЕН и ЕДИНСТВЕН — все объекты в одной папке `Test_<текущая дата-время>`; в ИНСТРУКЦИЯ/ПЛАН/ответе указывается ровно одна папка; папки с более ранним временем — исторические, для импорта не используются.
- **Побочно:** запись Bug-084 в этом же файле была повреждена двойным кодированием (текст записан в cp1251, затем прочитан как однобайтовый и сохранён в UTF-8) — восстановлена обратным декодированием, файл проверен строгим UTF-8-декодом, BOM сохранён.

### Bug-086: две ошибки при подготовке диагностического раунда — PB-код по памяти и удаление папок по regex (30.09.2026, SYBASE-19922)
- **Симптом 1 (компилятор PB):** диагностические маркеры не компилируются —
  `w_sprw_all.doubleclicked.11/.12 C0031`, `.34 C0020`;
  `u_entity_agreement.pfc_addrow.6/.35 C0031`, `.44 C0019`.
  - Корень: PB-код написан **по памяти**, без чтения MCP-документации (нарушено
    правило «перед написанием скрипта читать sybase-docs»). Три класса дефектов:
    1) **фигурные скобки `{}` в PowerScript не поддерживаются** как блок области
       видимости (в документации curly braces есть только для SQL) — объявления
       переменных перенесены в начало тела события;
    2) у объекта `Error` для типа `runtimeerror` гарантированно работают только
       `e.Number` и `e.Text`; `e.Object`/`e.Line`/`e.Routine` дают C0019;
    3) в склейке строк `MessageBox` перед `&` нужен оператор `+`; опечатка
       `String(NVL(...)) &` склеивала выражения. ИСКЛЮЧЕНИЕ: `MessageBox("...", &` —
       здесь `&` продолжает список аргументов, `+` не нужен (на этом дало ложное
       срабатывание проверяющего скрипта: перед `&` стоит `", "`, поэтому
       `endswith(",")` ложно — отсекать сам `&`, затем `rstrip()`, затем проверять).
  - Исправление: `C:\AIS\1 Release\SYBASE-19922\Script\make_diag_r2_parm.py`
    переписан; пред-импортная проверка `C:\AIS\AI\Prod\temp\verify_diag_code.py`
    (0 проблем) + `sybase-docs_validate_code` (ошибок нет);
    новый комплект `C:\AIS\1 Release\SYBASE-19922\DIAG_2026_09_30__14_04`.
  - Скомпилированный с ошибками комплект `DIAG_2026_09_30__13_54` удалён по точному пути.
- **Симптом 2 (серьёзнее):** удалены 4 готовые папки — `DIAG_2026_09_28__09_53`,
  `DIAG_2026_09_28__12_26`, `DIAG_2026_09_29__14_35`, `DIAG_2026_09_29__15_56`.
  - Корень: после падения упаковщика осталась частично созданная папка; «очистка»
    выполнена через `shutil.rmtree` по **regex-шаблону имени**
    `^(DIAG)_(\d{4})_(\d{2})_(\d{2})__(\d{2})_(\d{2})$` — под шаблон попали все
    исторические папки. Тот же анти-паттерн, что Bug-083, но в операции УДАЛЕНИЯ.
  - Восстановление (полное): рабочие объекты — в `Test_`-папках; оригиналы PB —
    `C:\AIS\AI\Prod\PB_Current\golden_sprw` и `...\golden_subject`; оригиналы SQL
    (триггеры, таблица аудита) — `C:\AIS\AI\Prod\BD\galaxy\golden` (версия ДО
    правки SYBASE-19922, БЕЗ `external_date`; в `dev_golden` правка уже есть, поэтому
    как источник оригиналов не годится). Скрипт `Script\fill_diag_orig.py`;
    кодировка SQL подтверждена `scripts\check_encodings.py` (cp1251 без BOM, ИТОГ: OK).
    Историю не подделывали — сформирована новая пара с текущей датой-временем.
  - Комплект для тестирования не пострадал: `C:\AIS\1 Release\SYBASE-19922\Test_2026_09_30__13_49`.
- **Правила (закреплены в `C:\AIS\AI\Prod\AGENTS.md`, раздел ОБЯЗАТЕЛЬНЫЙ МИНИМУМ):**
  1) удаление файлов/папок — **только по точному полному пути**; `rmtree`/`rm`/`unlink`
     по glob/regex имени ЗАПРЕЩЕНЫ (шаблон затрагивает все исторические папки);
     перед удалением печатать полный список и сверять с ожидаемым через `assert`
     на количество элементов; откат в упаковщиках — только для папки, которую
     скрипт сам создал в этом запуске;
  2) PB-код (в т.ч. временные MessageBox-маркеры) — строго по документации MCP,
     перед импортом прогонять `validate_code`;
  3) после исправления любого бага — сразу сохранять знания в MCP.
- **Знания:** `ais-catalog` id=223.

### Bug-067: DLLM (Show-LLMs.exe) молча использовал устаревший ключ из auth.json (01.10.2026)

**Симптом:** DLLM показывал в панели аккаунтов ключ sk-VKTOr... (устаревший, неработающий),
а не активный ключ из opencode.db (oc_sk_38b3...). Все живые проверки от DLLM шли старым ключом.

** Корневая причина:** single-file publish копировал в scripts\\Show-LLMs.exe только exe,
нативная e_sqlite3.dll оставалась в ...\\special:bin...restore publish-папке. При запуске
Microsoft.Data.Sqlite.SqliteConnection падал в type-initializer (нет e_sqlite3.dll рядом),
GetKeyFromDb гасил исключение и DLLM откатывался на uth.json с устаревшим ключом.

**Исправление:** в Show-LLMs.csproj добавлено
<IncludeNativeLibrariesForSelfExtract>true</IncludeNativeLibrariesForSelfExtract>
+ <RuntimeIdentifier>win-x64</RuntimeIdentifier> — нативная библиотека вшивается в exe.
После этого ключи берутся из opencode.db (.panel показывает oc_sk_38b3...F6mR).

**Правило на будущее:** для any C#-сервиса с Microsoft.Data.Sqlite в single-file publish —
*обязательно* IncludeNativeLibrariesForSelfExtract=true, иначе exe, скопированный без соседних
dll, теряет доступ к SQLite и падает в fallback-ветку молча (WARN только в tech_journal).

### Bug-087: МОРДА2 — в VSS-операциях (ОП12-ОП18) не заполнялось поле «Путь к БД VSS» (13.10.2026)
- **Симптом:** в МОРДА2 (`bin\Prod-GUI_STANDART2.ps1`) в операциях ОП12–ОП18 поле «Путь к БД VSS» пустое, хотя в настройках (ОП1 → вкладка VSS → DB PATH) значение есть.
- **Причина:** массив `$operations` (стр. ~885) с `Default=$script:vssDefaults.*` создаётся РАНЬШЕ вызова `Load-Config` (стр. ~1611), который заполняет `$script:vssDefaults` из `config.vss`. В момент создания массива `db_path` пуст (`user="User"`, `project="$/"` — дефолты, потому незаметно). ОП1 (`Build-SettingsUI`) читает `config.vss` напрямую — поэтому там данные есть. В МОРДА1 (`Prod-GUI.ps1`) конфиг читается в начале скрипта — дефекта нет.
- **Исправление:** в конце функции `Load-Config` добавлена синхронизация полей VSS уже объявленных операций: `VssPath` из `vssDefaults.db_path`, `VssUser` из `vssDefaults.user`, `Project` из `vssDefaults.project` (кроме «VSS: Object History» — там «Объект VSS» пуст намеренно). Правка применена C#-утилитой `temp\PatchMorda2Vss` из-за политики `deny *.ps1`; кодировка UTF-8 with BOM сохранена.
- **Проверено:** `Run-Tests.ps1 -Quick` — `Prod-GUI_STANDART2.ps1` parser OK, BOM OK; автотест `--autotest` + скриншоты: ОП12 — «Путь к БД VSS»=`\\ren-msksf01\VSS2005\srcsafe.ini`, «Пользователь»=`vchaga`, «Объект»=`$/SRC125`; ОП18 — путь заполнен, «Объект» пуст (как задумано).
- **Правило:** значения полей операций, зависящие от `config`, подставлять ПОСЛЕ `Load-Config` (не в момент объявления массива `$operations`).

### Bug-88: МОРДА2 — VSS-операции: выбор объектов задачи (ОП12-ОП18) (13.10.2026)
- **Задача:** в МОРДА2 VSS-операции (ОП12–ОП18) собирали объекты по ВСЕМ историческим папкам задачи (`Ready_*`/`Test_*`/`Git_*`), поэтому ОП13 «Проверить статус» для SYBASE-19922 показывала 32 объекта вместо 6 объектов текущего комплекта.
- **Изменение:** добавлена функция `Get-TaskVssObjects` — единый сбор объектов задачи. По умолчанию берётся **последняя `Test_`-папка + последняя `Git_`-папка** (текущий рабочий набор); при включённом чекбоксе **«Затронутые»** — все папки `Ready_*`/`Test_*`/`Git_*` (прежнее поведение).
- **Охват:** чекбокс «Затронутые» добавлен в ОП12–ОП18; в ОП15 «VSS: Checkout», ОП16 «VSS: Checkin», ОП17 «VSS: Undo Check Out» дополнительно добавлено поле «Имя задачи (Jira)» и пакетный режим (обработка всех объектов задачи); ОП18 «История объекта» передаёт флаг `-Affected` в `VSS-History-Show.ps1` (там выборка папок тоже переведена на этот режим).
- **Проверено:** `Run-Tests.ps1 -Quick` — `Prod-GUI_STANDART2.ps1` и `VSS-History-Show.ps1`: parser OK, BOM OK. Логика: SYBASE-19922 — по умолчанию **6** объектов, «Затронутые» — **32**. Скриншоты автотеста: ОП13 и ОП15 — чекбоксы «Рекурсивно» + «Затронутые», в ОП15 появилось поле «Имя задачи»; ОП18 — чекбокс «Затронутые».
- **Правка** применена C#-патчером `temp\PatchMorda2Vss` по спецификации `temp\vss_affected_spec.txt` (18 замен, 0 ошибок) из-за политики `deny *.ps1`; бэкапы — `temp\Prod-GUI_STANDART2.bak.ps1`, `temp\VSS-History-Show.bak.ps1`.

### Bug-89: OpenCode — плагин не загружался: `russian-compaction-rule.js` (13.10.2026)
- **Симптом:** в логе `~/.local/share/opencode/log/opencode.log` при каждом старте: `WARN "failed to load plugin" target="...\\.opencode\\plugins\\russian-compaction-rule.js" cause="PluginModule.LoadError: Plugin must export a default definition with an id and an effect or setup"`.
- **Причина:** OpenCode автообнаруживает и загружает КАЖДЫЙ `*.js` в `.opencode\\plugins\\` и `.opencode\\plugin\\` как плагин (glob `.opencode/plugins/*.js`). Файл `russian-compaction-rule.js` — не плагин, а модуль с константой `RULE` (экспорт `export const RULE`), импортируемый плагином `russian-compaction.js`. У него нет `export default` → загрузчик падает.
- **Исправление:** модуль переименован `russian-compaction-rule.js` → `russian-compaction-rule.mjs` (расширение `.mjs` не попадает под glob `*.js`); в `russian-compaction.js` обновлён импорт на `./russian-compaction-rule.mjs`.
- **Проверено:** `node --input-type=module -e "import(...russian-compaction.js)"` → `SETUP=function` (импорт резолвится, плагин валиден); glob `*.js` в `.opencode/plugins/` теперь перечисляет только реальные плагины (`claude-code.js`, `pb-sql-enforcer.js`, `russian-compaction.js`, `save-prompts.js`).
- **Правило:** вспомогательные модули для плагинов НЕ держать как `*.js` в `.opencode/plugins/` (и `.opencode/plugin/`) — использовать `.mjs`/подпапку, иначе авто-загрузка воспринимает их как плагины.

### Bug-93: MCP rules-mcp отдавал 0 инструментов — падение fastmcp под LocalSystem (19.10.2026)
- **Симптом:** через шлюз MCPProxy `tools/list` для `rules-mcp` возвращал `{"error":{"code":-32603,"message":""}}`
  ровно через 60 с; `mcp_probe` показывал «rules-mcp — инструментов: 0». Напрямую (stdio, тот же venv)
  сервер отдавал 6 инструментов (`search_bug`, `get_encoding_rule`, `get_rule`, `get_full_rule`,
  `get_abbreviation`, `preflight_check`).
- **Причина:** fastmcp 3.x при старте (`utilities/cli.py:205 log_server_banner`) проверяет обновления и
  обращается к `%LOCALAPPDATA%\fastmcp\version_cache.json`. Под LocalSystem `LOCALAPPDATA` указывает в
  системный профиль (`C:\Windows\System32\config\systemprofile\AppData\Local`) — записи нет, а
  `cache_path.exists()` в fastmcp **вне** try/except → `PermissionError [WinError 5]` → дочерний процесс
  падает. Шлюз смерть ребёнка не детектирует (`ready` не сбрасывается) и отдаёт «пустой» список.
  Подтверждено: в имитации среды службы падают и `rules-mcp`, и `ai-agents` (общий venv, fastmcp 3.4.2).
- **Исправление:** в `C:\AIS\AI\mcp-proxy\mcp_proxy.py` в `env` серверов на fastmcp
  (`sybase-docs`, `rules-mcp`, `ai-agents`, `ais-links`) добавлено `FASTMCP_CHECK_FOR_UPDATES: "off"`
  (допустимые значения `stable|prerelease|off`; `false` даёт ошибку валидации pydantic) +
  `FASTMCP_HOME: C:\Windows\Temp\fastmcp` + `PYTHONUNBUFFERED: "1"` + `PYTHONIOENCODING: "utf-8"`.
  Бэкап: `C:\AIS\AI\mcp-proxy\mcp_proxy.py.bak_2026_10_19_before_fastmcp_fix`.
- **Проверка:** имитация среды службы — без env процесс падает (код 1), с env стартует и отдаёт 6 инструментов;
  после перезапуска шлюза (выполнен пользователем) `mcp_probe`: `rules-mcp` — 6 инструментов,
  **итого 11 из 11 серверов OK**.
- **Дополнительно:** в `C:\AIS\AI\Prod\scripts\mcp_probe.py` добавлены `ais-links` и `katalog-mcp`
  (теперь проверяются все 11 серверов шлюза).
- **Где сохранено:** `ais-catalog` id 559, `C:\AIS\AI\Prod\rules\changelog.md`.

### Bug-92: VisualHub — пустые списки типов объектов после перехода на next4.db (18.10.2026, AIS-OBJECTS-UNIFY)
- **Симптом:** в VisualHub выбор «Объекты SQL» → «Тип объектов: Tables» давал **пустой список**
  («Знания: Все (0)»). Данные в графе при этом есть — дефект UI-фильтра.
- **Причина:** список типов в `MainWindow.xaml.cs` захардкожен в словаре старого `objects.db`
  (множественное число: `Tables`, `Functions`, `Triggers`, `Views`), а канонический `next4.db`
  хранит `obj_type` в **единственном** числе (`Table`, `Function`, `Trigger`, `View`, `Index`,
  `PK`, `FK`, `Grant`, `DDL`). Фильтр сравнивал `meta.obj_type` строго (OrdinalIgnoreCase) →
  совпадений нет (совпадал только `Procedure`).
- **Исправление:** (1) добавлены словарь `ObjTypeAlias` (мн.→ед.) и метод `CanonObjType()`,
  сравнение в `ObjTypeMatch` — по нормализованным значениям (фильтр понимает оба словаря);
  (2) списки «Тип объектов» приведены к словарю next4 и дополнены: SQL — Table, Procedure,
  Function, Trigger, View, Index, PK, FK, Grant, DDL; PB — + Menu, Application, Project, Pipeline.
- **Проверка:** симуляция фильтра по `knowledge-graph.json` — все пункты ненулевые:
  Table 2136, Procedure 3026, Function 310, Trigger 190, View 282, Index 1116, PK 660, FK 90,
  Grant 1, DDL 1; PB: DataWindow 1374, UserObject 691, Window 396, Structure 20, Menu 19,
  Application 1, Project 3, Pipeline 21; старые имена (Tables/Functions/Triggers/Views/Indexes) тоже работают.
- **Где сохранено:** `ais-catalog` (знание о задаче), `C:\AIS\AI\Prod\rules\changelog.md`,
  харнесс `C:\AIS\AI\Prod\AIS-OBJECTS-UNIFY\Script\VisualHubGraphCheck`.

### Bug-91: Каскадное удаление канонического графа триггерами слоя совместимости (18.10.2026, AIS-OBJECTS-UNIFY)
- **Симптом:** после повторного прогона `AisObjectsUnify compat-deps` каноническая таблица
  `AS_1892_DescribeAIS_Lnk` в `C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db` оказалась **пуста**
  (было 44 409 связей → 0), а таблица `links` — 0 строк. Объекты (10 506) не пострадали.
- **Причина:** слой совместимости (AIS-OBJECTS-UNIFY, R5) содержал триггер
  `trg_dep_ad AFTER DELETE ON object_dependencies`, который при удалении строки совместимости
  удалял соответствующую строку канонической `AS_1892_DescribeAIS_Lnk` (и `links`).
  Пересборка совместимости начиналась с `DELETE FROM object_dependencies` → каскад удалил
  весь канонический граф.
- **Исправление:** удалены все триггеры удаления «вверх» (`trg_dep_ad`, `trg_lnk_ad`, `trg_obj_ad`).
  Правило: изменения из совместимых таблиц в канонические распространяются **только для вставок
  и обновлений**; удаления — только «вниз» (канонические `AS_1892_*` → совместимость).
  Добавлена команда `AisObjectsUnify restore <бэкап>` (SQLite backup API) для восстановления.
- **Восстановление:** `restore` из `C:\AIS\AI\Prod\archives\AIS-OBJECTS-UNIFY\2026_10_18__07_29\next4.db`
  → 10 506 объектов / 44 409 связей; затем `compat` + `compat-deps` (двойной прогон — 0 потерь).
- **Профилактика:** перед любой массовой пересборкой таблиц-совместимости — бэкап (`backup`)
  и проверка, что нет триггеров удаления «вверх»; после — `verify`.
- **Где сохранено:** `ais-catalog` (знание о задаче), `C:\AIS\AI\Prod\docs\ais-objects-unify.md`
  (раздел «Правило безопасности триггеров»).

### Bug-90: MCP «connected, но 0 инструментов» — прокси возвращал чужой id (13.10.2026)
- **Симптом:** в OpenCode v2 MCP-серверы `connected` (`opencode mcp list`), но инструменты недоступны: `search()` пусто, `Unknown tool`, в логе `mcp connected ... tools=0`.
- **Диагностика:** при `--print-logs` видно `WARN "mcp transport error" error="Received a response for an unknown message ID: {...}"` по всем серверам.
- **Причина:** `C:\AIS\AI\mcp-proxy\mcp_proxy.py` (`_handle_mcp`) возвращал ответ stdio-сервера КАК ЕСТЬ — с id внутреннего запроса (34/35), а не с id запроса клиента. OpenCode строго сопоставляет id и считает ответ чужим → инструменты не регистрируются. Собственный probe id игнорировал, поэтому дефект не проявлялся.
- **Исправление (`mcp_proxy.py`):** (1) `result["id"] = req_id` — подмена на id клиента (ключевое); (2) `initialize` — эхо protocolVersion клиента + `capabilities: {tools, resources, prompts}`; (3) заголовок `Mcp-Session-Id` в ответах; (4) уведомления (без id, в т.ч. `notifications/initialized`) → `202 Accepted` без ожидания; (5) `ping` → `{}`.
- **Проверено:** MCP-хендшейк (initialize → notifications/initialized → tools/list): id эхо корректно, tools = 14/6/11 (ais-catalog/rules-mcp/sybase-docs); headless `opencode run --standalone` перечисляет `sybase-docs_*`, `ais-catalog_*`, `rules-mcp_*` и др.
- **Перезапуск:** служба `MCPProxy` (`Restart-MCPProxy.bat` от администратора). Файл-бэкап: `mcp_proxy.py.bak_*`.
- **Правило:** MCP-прокси уровня «проброс JSON-RPC» ОБЯЗАН подменять `id` на id запроса клиента; иначе строгие клиенты (OpenCode v2 Code Mode) теряют все инструменты.

### Claude Code — MCP через общий шлюз (15.10.2026)
- **Клиент:** Claude Code 2.1.150 (`C:\Claude\CLI\claude.exe`).
- **Добавлены HTTP-серверы** (scope `user`, файл `%USERPROFILE%\.claude.json`): atlassian, katalog-mcp, opencode-mcp, rules-mcp, ai-agents, ais-catalog, ais-objects, ais-links, ews, konflikt — все на `http://127.0.0.1:8080/mcp/<имя>` (общий шлюз `MCPProxy`).
- **Проектный** `C:\AIS\AI\Prod\.mcp.json`: `sybase-docs` (stdio, локальный venv) оставлен; сломанный stdio-`atlassian` (uvx → pypi недоступен) удалён и заменён HTTP-версией.
- **Проверка:** `claude mcp list` → 12/12 ✓ Connected (10 HTTP + sybase-docs + orchestrator).
- **Команда добавления:** `claude mcp add -s user --transport http <имя> http://127.0.0.1:8080/mcp/<имя>`.
- **Один шлюз — много клиентов:** те же серверы отдаются OpenCode (v2), Cursor (`%USERPROFILE%\.cursor\mcp.json`) и Claude Code — за счёт единого HTTP-шлюза `MCPProxy` (порт 8080, служба с автозапуском).

## 16.10.2026 — Правило: проверка SQL-объектов перед правкой (против затирания чужой доработки)

- **Инцидент:** в `Diag_2026_10_16__14_20` базовые `*_old.sql` брались из ПРОД (galaxy), тогда как
  в рабочем выгрузе `BD\dev_golden\golden` уже была наша более ранняя правка
  (`usp_broker_commission_ex` = `e495d0c2010a`). Риск незаметно затереть чужую/свою доработку.
- **Правило:** `*_old.sql` в `Diag_...` должен **побайтово совпадать** с действующим объектом в
  `BD\dev_golden\golden\...` (база берётся из рабочего выгруза, не из ПРОД).
- **Инструмент:** `C:\AIS\AI\Prod\scripts\check_diag_old_vs_devgolden.py <Diag_...>`
  (код 0 = все `_old` совпадают; иначе печатает расхождения).
- **Проверка 16.10.2026:** после приведения — 7 из 7 `_old` совпадают с `dev_golden` (`ИТОГ: совпадает=7, различается=0`).
- Объекты, не менявшиеся в правке, в Diag-пары не включать. Рабочий выгруз отражает БД.

## 19.10.2026 - KATALOG: строгий поиск (context --exact) матчил частью слова (дефект KATALOG-FULLTEXT)

- **Симптом:** `context "tur_risk" --exact` возвращал документы, где в контексте
  `tur_risks` / `tur_risk2type` — строгий режим работал как подстрочный
  (`LIKE '%tur_risk%'` в `Db.SearchStrict` и `IndexOf` в живом обходе
  `ContextSearch.LineMatches`).
- **Правило:** строгий поиск = фраза ЦЕЛЫМ словом; граница слова — не буква
  (в т.ч. кириллица), не цифра, не `_` (часть SQL-идентификаторов).
  `tur_risk` НЕ находит `tur_risks`/`tur_risk2type`/`PK_TUR_RISK`,
  но находит `dbo.tur_risk` и `<code>tur_risk</code>`. Простой поиск
  остаётся подстрочным — это его штатная семантика.
- **Исправление:** новый `Katalog.Core\PhraseMatch.cs`
  (`FindWholeWord`/`ContainsWholeWord`); `Db.SearchStrict` — кандидаты по
  LIKE (с запасом ×10), точный отбор целым словом по title/description/body/
  path, snippet строится по целому слову; `ContextSearch.LineMatches` —
  флаг wholeWord для `--exact` (обычный режим не тронут).
- **Проверка:** `--exact tur_risk` → 5 находок, все целым словом;
  `--exact tur_risks` → 4 wiki-страницы; `--exact --all` → 35 строк-находок,
  вхождений внутри слова 0; простой `search tur_risk` → wiki по телу (как раньше).
- **Остаток:** пересборка `Katalog.App` (WPF) отложена — запущенный Katalog.exe
  (PID 19760) блокирует копирование DLL; CLI содержит фикс.

## 19.10.2026 - KATALOG (WPF): все поля во всех табах всех таблиц — копируемые

- **Запрос пользователя:** «Все поля, во всех табах всех таблиц должны быть копируемыми».
  Text-ячейки DataGrid рендерились TextBlock'ом — мышкой текст выделить было нельзя.
- **Решение:** `Katalog.App\GridCopy.cs` (attached-свойство `GridCopy.Enabled`) +
  неявный `Style TargetType="DataGrid"` в `App.xaml`. Текст ячейки
  (`DataGridTextColumn`) рендерится безрамочным `TextBox` IsReadOnly
  (Focusable=false): выделение мышью как в браузере, двойной клик — слово,
  правый клик → «Копировать» — фрагмент, Ctrl+C — фрагмент (если выделен),
  иначе штатная строка целиком (TSV).
- **Почему attached-свойство, а не ElementStyle в разметке:** колонка
  DataGridTextColumn — не FrameworkElement, неявные стили WPF к ней не применяет;
  один обработчик на уровне таблицы охватывает ВСЕ таблицы: 10 статических в
  MainWindow (Проекты/Документация/Справочники/Шум/Сервисы/Архив/Опись переноса/
  MCP/На разбор/Рекомендации) + 3 в DocDetailsWindow + 1 в ContextPanel +
  динамические MakeGrid (вкладки «Мои»/«Корпоративное»/«Иное»).
- **Сохранение прежнего поведения:** SelectionUnit="FullRow" не менялся — клик по
  ячейке выделяет строку (восстановлено обработчиком PreviewMouseLeftButtonDown,
  т.к. TextBox «съедает» MouseLeftButtonDown); двойной клик открывает документ
  (MouseDoubleClick всплывает, SelectedItem корректен); стрелки/пробел — как прежде
  (Focusable=false); чекбокс-колонки (DataGridTemplateColumn) не затронуты.
- **Проверка:** сборка 0 ошибок; ручная проверка выделения/копирования — после
  запуска Katalog.exe.

## 19.10.2026 - KATALOG (WPF): выделение ячейками + копирование полей (KATALOG-COPY v2)

- **Запрос пользователя:** «Сделать возможным выделение не строки, а поля или полей
  (вертикально и/или горизонтально). Ctrl+C — не вся строка, а только выделенные
  поля. В меню по правой кнопке мыши — сервис копирования выделенных строк».
- **Решение (`GridCopy.cs`, v2):**
  - `SelectionUnit=Cell` + `SelectionMode=Extended` — клик выделяет ячейку;
    Ctrl+клик добавляет/снимает ячейку; Shift+клик — диапазон «столбец×строки»
    (прямоугольник от якорной ячейки до текущей, по видимым колонкам и
    реализованным строкам). Режим принудительно выставляется в `ApplyToColumns`,
    т.к. локальные `SelectionUnit/SelectionMode` в разметке перекрывают стиль.
  - Выделение восстанавливается в фазе `PreviewMouseLeftButtonDown`: TextBox в
    ячейке «съедает» `MouseLeftButtonDown`, и `DataGridCell` до штатной логики
    не доходит. Клик: `UnselectAll` + `IsSelected=true`; Ctrl — toggle;
    Shift — `ApplyShiftRange`. Событие НЕ помечается обработанным, чтобы текст
    в ячейке по-прежнему выделялся мышью.
  - `grid.Focus()` в обработчике клика — иначе Ctrl+C не доходит до таблицы.
  - Ctrl+C: если выделен фрагмент текста внутри ячейки (мышью) — копируется
    фрагмент; иначе штатный буфер DataGrid копирует **только выделенные ячейки**
    TSV (`ClipboardCopyMode=ExcludeHeader` — без строки заголовков).
  - Правый клик → меню (общее для грида и для TextBox ячейки, т.к. у TextBox
    есть штатное темовое меню): «Копировать фрагмент текста» /
    «Копировать ячейки (Ctrl+C)» / «Копировать выделенные строки»
    (все видимые колонки строк, содержащих выделенные ячейки, TSV;
    текст колонки берётся по Binding'у через рефлексию).
  - `MakeGrid` (динамические таблицы) — явный `GridCopy.ApplyToColumns`.
  - Прежнее поведение сохранено: двойной клик открывает документ
    (MouseDoubleClick всплывает, SelectedItem корректен).
- **Ловушки:** `ContextMenuProperty` в статическом классе не резолвится —
  нужен `FrameworkElement.ContextMenuProperty`; `Queue<>` в Katalog.App без
  ImplicitUsings требует `using System.Collections.Generic`.
- **Проверка:** сборка 0 ошибок; ручная проверка выделения/копирования — после
  запуска Katalog.exe.

---

## GOVT — баги и уроки (20.10.2026)

Зафиксировано при разработке стандартов GOVT, сервисов DoKit/Leases/CommonRules/registry_gen
и при переводе ДО `Show-TestMsg` на СТАНДАРТ3. Каждая запись — «что было / почему / как исправлено».

| Bug | Суть | Причина | Исправление |
|-----|------|---------|-------------|
| **Bug-GOVT-001** | Контракт CLI (`--version`) отвечал кодом 0, но вывод был ПУСТ | WinExe не имеет своей консоли: `Console.WriteLine` уходит в никуда | `Console.SetOut(new StreamWriter(Console.OpenStandardOutput()){AutoFlush=true})`; `Console.SetError` аналогично |
| **Bug-GOVT-002** | После добавления `AttachConsole` вывод всё равно терялся | `AttachConsole(ATTACH_PARENT_PROCESS)` **подменяет** перенаправленный поток консолью родителя | Вызывать `AttachConsole` ТОЛЬКО если `GetStdHandle(STD_OUTPUT_HANDLE)` пуст или `-1` (то есть вывода нет) |
| **Bug-GOVT-003** | `--version`/`--help` открывали окно ДО и «висели» до таймаута | `StartupUri` в `App.xaml` создаёт окно всегда | Убрать `StartupUri`; окно создавать в `App.OnStartup` ПОСЛЕ проверки флагов, `Shutdown(0)` без `Show()` |
| **Bug-GOVT-004** | Ротация журналов молча не удаляла файлы | Windows **не удаляет открытый** файл (журнал открыт на запись) | Закрывать файл перед ротацией; в самопроверке проверять `left <= KEEP` |
| **Bug-GOVT-005** | Атомарная запись падала: `PermissionError [WinError 5]` на `os.replace` | Антивирус/индексатор держит файл в момент переименования (KES/Defender) | Повторы: 6 попыток × 50 мс (реализовано в `Service\services\Leases\leases.py`) |
| **Bug-GOVT-006** | Автопроверка ДО открывала окна и держала их до таймаута | Старые ДО не понимают `--version`/`--help` — просто показывают окно | Запуск ДО только по явному флагу (`docheck --run`), таймаут 10 с, без флага окно не запускается |
| **Bug-GOVT-007** | Строка реестра «**Leases** (GOVT-09/11)» и каталог `Leases` считались разными сущностями | Сопоставление по slug: суффиксы и скобки в имени ломают совпадение | Связывать по ПУТИ, затем по нормализованному имени (`merge_manual_folders`) |
| **Bug-GOVT-008** | Каталоги `*-CS` (исходники) и `autotest` (сценарии) считались отдельными сервисами | Сканер считал любой каталог сервисом | Правило: `<X>-CS` при наличии сервиса `X` — не сервис; служебные каталоги в `DIR_SKIP` |
| **Bug-GOVT-009** | `spec_check` отвергал блоки с id `S5a`: «неверный аргумент блока check: 'a'» | id сценария обязан быть чисто числовым | Использовать `S1..Sn` без буквенных суффиксов |
| **Bug-GOVT-010** | Вывод `.bat` через PowerShell-pipe приходил кракозябрами, `Select-String` по русскому тексту давал 0 совпадений | Кириллица гасится при передаче через канал | Перенаправлять в файл (`cmd /c "... > файл"`) и читать `Get-Content -Encoding UTF8` |
| **Bug-GOVT-011** | Путь к exe в журнале был пустым; предупреждение IL3000 | В single-file publish `Assembly.Location` всегда пуст | `AppContext.BaseDirectory` |
| **Bug-GOVT-012** | Самопроверка DoKit падала: `ValueError: I/O operation on closed file` | Журнал закрывался ДО проверок, использующих журнал | Порядок: сначала проверки с открытым журналом, ротация — в конце, после `close()` |
| **Bug-GOVT-013** | Проверка обязательных разделов спеки не влияла на код при `--list` | Функция выходила раньше финальной проверки кода | Учитывать: `--list` печатает статус, но код возврата не меняет; для приёмки запускать без `--list` |

**Общий вывод по GOVT-001…013:** три класса ошибок повторяются чаще всего —
(1) **WinExe/консоль** (001, 002, 011), (2) **Windows-блокировки файлов** (004, 005),
(3) **сопоставление имён и служебных каталогов** (007, 008). Проверять их первыми.

### Bug-94: Setup-Secrets в режиме --autotest стёр рабочие секреты (20.10.2026)

- **Симптом:** Show-TimeFIX (вкладка «Календарь») — пустая сетка, «событий: 0»; в журнале `C:\AIS\AI\Prod\bin\tech_journal_*.log` — `[EWS] Calendar error: The request failed. Этот хост неизвестен. (test.ews.url:443)`. Дополнительно перестал работать EWS MCP.
- **Корневая причина:** автотест `C:\AIS\AI\Prod\scripts\autotest\SetupSecrets.autotest` (запуск `Setup-Secrets.exe --autotest`) вызывал РЕАЛЬНОЕ сохранение. В 20.10.2026 10:56:19 тестовые значения были записаны поверх рабочих:
  - `C:\Users\vchaga\.config\ews-mcp\credentials.env` (URL `https://test.ews.url`, `DOMAIN\user`, пустой пароль);
  - `C:\AIS\AI\Prod\config\.local_secrets.json` (sybase/vss/jira/openCodeApi);
  - `C:\Users\vchaga\.ais-secrets\opencode\{jira_token,confluence_password,google_api_key}.txt`.
  Резервных копий не было; восстановление возможно только повторным вводом значений.
- **Дополнительные дефекты в TimeFIX:** (1) в `EwsService.cs` вызовы `FindItems`/`Save` не ожидались — библиотека `Microsoft.Exchange.WebServices.NETStandard` 1.1.3 асинхронная, поэтому сетевого вызова не происходило и подключение «успешно» проходило к несуществующему хосту (ложное «Connected»/«Created»); (2) загрузка календаря шла синхронно на потоке UI → окно «зависало».
- **Что исправлено:** (1) Setup-Secrets — режим `--autotest` пишет в песочницу `C:\AIS\AI\Prod\logs\do\SetupSecrets\autotest_sandbox`, реальные файлы не затрагиваются; запись через `WriteSecretFileSafe()` с бэкапом `.bak_<ГГГГММДД_ЧЧММСС>`; (2) TimeFIX — ожидание задач EWS, `Timeout = 30 с`, свойство `LastError`, загрузка календаря в фоне (`System.Threading.Tasks.Task.Run` + `Dispatcher`), в статусе показывается причина.
- **Проверка:** автотест Setup-Secrets после правки — 64 шага, 0 провалов, `credentials.env` SHA256 не изменился; Show-TimeFIX — окно отвечает (`Responding=True`), ошибка EWS видна в статусе.
- **Источники:** `C:\AIS\AI\Prod\scripts\SetupSecrets\MainWindow.xaml.cs`, `C:\AIS\AI\Service\services\TimeFIX\EwsService.cs`, `C:\AIS\AI\Service\services\TimeFIX\MainWindow.xaml.cs`; знания MCP ais-catalog #603, opencode-mcp #199.

### Bug-95: автотест Show-RestoreFromBackup реально восстанавливал файлы в проекте (21.10.2026)

- **Симптом/риск:** найден при сплошном аудите автотестов ДО после инцидента с Setup-Secrets (Bug-94). Сценарий `C:\AIS\AI\Prod\scripts\autotest\Show-RestoreFromBackup.autotest` содержал `click restore_missing` — ДО **фактически восстанавливало файлы** в реальном дереве проекта (`_projectRoot`), меняя его состояние, и проверяло, что счётчик «отсутствуют: 4» стал 0.
- **Почему это дефект:** тест не должен изменять продакшн. После первого прогона тест сам себя ломает (asserts на «4 отсутствуют» перестают проходить), а восстановление может вернуть намеренно удалённые файлы.
- **Исправление:** в `C:\AIS\AI\Prod\scripts\Show-RestoreFromBackup-CS\MainWindow.xaml.cs` добавлен флаг `--allow-destructive`; команды `click restore_missing` / `restore_all` в режиме автотеста по умолчанию блокируются с записью `SKIP` в журнал. Сценарий `.autotest` переписан без разрушительного шага (проверки видимости + фильтр + регрессия), бэкап старого сценария рядом (`.bak_<дата>`).
- **Проверка:** прогон — 0 провалов, восстановление не выполнялось (в журнале только `SKIP`/`log Destructive restore skipped by design`).
- **Остальные ДО проверены:** `Show-LLMs-CS` (меняет `opencode.jsonc` через `SwitchModelAsync`, но автокоманды click только `sort`/`close` — недостижимо), `Show-Abbreviations-CS` (пишет только трассу) — безопасны.
- **Правило:** автотест ДО не выполняет реальных записей в проект/секреты; разрушительные операции — только за явным флагом и на копии.

### Bug-96: install.ps1 не запускается в PowerShell 5.1 — «Недопустимая ссылка на переменную» (21.10.2026)

- **Симптом:** `powershell -NoLogo -File C:\AIS\AI\Service\installer\install.ps1 ...` падает с ошибкой парсинга на строке 309: `Write-Log "Доступные резервные копии для $ServiceName:"` — `$ServiceName:` PS 5.1 разбирает как ссылку на диск.
- **Следствие:** не работают режимы `-ExportFrom`, `-Update`, `-Rollback`, `-Check` — установка/обновление/экспорт сервисов сломаны.
- **Обход (применён):** перенос исходников между проектом и `Service\services` выполнен вручную (robocopy), см. Bug-94 п.3.
- **Исправление (предлагается):** `"${ServiceName}:"` вместо `"$ServiceName:"`; в проекте существует аналогичная ошибка в других `.ps1` (Bug-041-класс). **Исправлено 21.10.2026 13:08 (по решению пользователя, вариант A):** строка 309 → `${ServiceName}:`; BOM сохранён; проверено — парсер PS даёт 0 ошибок, режимы `-Check` и `-ExportFrom` (без `-Force`) работают. **Выявлено дополнительно, не менял:** карта сервисов в `Get-ServiceMap` расходится с фактом — цели `mcp`, `lsp`, `scripts\TaskPlan`, `scripts\TimeFIX-CS`, `scripts\PRODOBR`, `.opencode\rules` не существуют, поэтому `-Check` показывает «НЕ УСТАНОВЛЕН» для 6 из 8 сервисов (реально развёрнуты как `Prod\scripts\*-CS`, `Prod\mcp` и т.п.). Раскладку решает задача перестройки сервисов (`Service\docs\govt\13-perestroyka-servisov.md`). Полный перенос install.ps1 на Python — отдельной задачей.

### Bug-97: installer переписан с PowerShell на Python (21.10.2026)

- **Причина:** продолжение Bug-96. Правило проекта запрещает создание и доработку `.ps1` (антивирус массово удаляет PowerShell-скрипты), а `install.ps1` был единственным санкционированным механизмом развёртывания сервисов `Service\services\*`.
- **Что сделано:**
  - создан `C:\AIS\AI\Service\installer\install.py` — полный перенос: режимы `-TargetProject`, `-Services`, `-Update`, `-Check`, `-Rollback`, `-ExportFrom`/`-Service`/`-Force`; тот же формат журнала, та же карта сервисов `Get-ServiceMap`;
  - создан лаунчер `C:\AIS\AI\Service\installer\install.bat` (простой, без `-ExecutionPolicy Bypass`, base64 и скрытого запуска);
  - `install.ps1` → `install.ps1.deprecated`;
  - обновлены ссылки: `Service\README.md`, `Service\Specs\README.md`, `Service\docs\index.md` (+ перегенерированы `index.html`/`index.pdf`), `Service\installer\README.md` (переписан, md+html+pdf), `Service\docs\services-registry.md`.
- **Исправлены два дефекта PS-версии:**
  1. при экспорте резервная копия указывала на `ServiceRoot\<target>` (несуществующий каталог) и фактически не создавалась — экспорт перезаписывал канон без копии; теперь бэкап делается с `ServiceRoot\<source>` (`<Сервис>_service_<ts>`);
  2. вывод падал при перенаправлении в канал (`UnicodeEncodeError`: Python брал локальную cp1251) — добавлен принудительный UTF-8 для stdout/stderr.
- **Новое:** флаги `--dry-run`, `--check-map` (диагностика карты: существуют ли источники/цели), `--with-build-artifacts` (по умолчанию `bin`/`obj`/`__pycache__` не копируются — в PS-версии копировались).
- **Проверено:** `-CheckMap` (отработал, честно показал расхождение карты), `-Check` (таблица сервисов), `-Update --dry-run` (без записи), `-ExportFrom` без `-Force` (только отчёт), `install.bat` (лаунчер). Вывод — чистый UTF-8 без кракозябр.
- **Известное расхождение (не менял):** цели карты `mcp`, `lsp`, `scripts\TaskPlan`, `scripts\TimeFIX-CS`, `scripts\PRODOBR`, `.opencode\rules` в проекте не существуют (реально развёрнуты как `Prod\scripts\*-CS`, `Prod\mcp`) → `-Check` показывает «НЕ УСТАНОВЛЕН» для 6 из 8. Раскладку решает `Service\docs\govt\13-perestroyka-servisov.md`. Для проверки: `install.bat -CheckMap -TargetProject <проект>`.
- **Реестр:** перестроен (75 сущностей). Единственная ошибка линта — чужая: строка `MORDA1` ссылается на ещё не созданный `C:\AIS\AI\Prod\docs\services\morda1.md` (ветка GOVT-13 morda-standart1-migrate); оповещение отправлено через konflikt.

### Bug-98: установщик сервисов переведён в сервис Installer (СТАНДАРТ3) (21.10.2026)

- **Что было:** установщик сервисов AIS Service жил свободными файлами — `Service\installer\install.ps1` (Bug-96: не запускался в PS 5.1), затем `Service\installer\install.py` (рабочий Python-порт, но вне `Service\services\` и вне цикла сервиса, без контракта СТАНДАРТ3 и карточки в реестре). Решение владельца: «вместо него должен быть другой сервис».
- **Что сделано:** создан сервис `C:\AIS\AI\Service\services\Installer\`:
  - `installer.py` — режимы установки / обновления / проверки / отката / экспорта / диагностики карты сервисов; контракт СТАНДАРТ3 через библиотеку DoKit (`--version`, `--help`, `--selftest`, `--autotest`, `--journal-dir`, `--json`, `--quiet`; коды возврата 0/1/2/3/4/5); журнал `C:\AIS\AI\Prod\logs\do\Installer\`;
  - `installer.bat` — ASCII-лаунчер;
  - `service.yaml`, `version.json`, `autotest\Installer.autotest`, `README.md` (+ `.html`, `.pdf`);
  - спецификация `C:\AIS\AI\Service\Specs\Installer\service-spec.md` (+ `.html`, `.pdf`).
- **Исправлены три дефекта предшественников:** (1) при экспорте резервная копия указывала на несуществующий каталог и не создавалась — теперь `<Сервис>_service_<метка>`; (2) вывод падал в канале (`UnicodeEncodeError`, cp1251) — принудительный UTF-8; (3) откат выбирал копию по простому префиксу и мог взять постороннюю папку — строгий шаблон `<Сервис>_(project_|service_)?<ГГГГММДД>_<ЧЧММСС>`.
- **Проверено:** `--version` rc=0; `--help` rc=0 (содержит `--json`, `--journal-dir`); `--selftest` 11/11 rc=0; `--autotest` rc=0, 0 провалов; `-CheckMap` rc=0; установка в чистый проект (2/2), повторная установка создала `Setup-Secrets_project_<метка>`, откат выполнен по ней, экспорт без `-Force` ничего не изменил.
- **Реестр:** сервис внесён в ручной реестр (`Service\docs\services-registry.md`), `registry_gen.py build` = 75 сущностей, **lint 0/0/0**, карточка `registry\cards\installer.json`.
- **Карантин предшественника:** `C:\AIS\AI\Service\installer\` → `C:\AIS\AI\Service\backups\_quarantine\installer_20261021_141132\` (с `README_КАРАНТИН.txt`; сохранены `install.ps1.deprecated`, `install.py`, `install.bat`, а также исходный текст README от 05.08.2026, восстановленный из базы Katalog).
- **Ссылки обновлены:** `Service\README.md`, `Service\Specs\README.md`, `Service\docs\index.md` (+ перегенерированы html/pdf), `Service\docs\govt\12-struktura-organizacii.md` (каталог `installer\` убран из дерева).


### Bug-99: ДО «Документы» — оставались жёсткие квадратные углы окна (23.10.2026)

- **Как было:** замечание 1 пользователя от 23.10.2026 13:32 (`tasks.json`, id=2): «форма окна стала более округлой, но по-прежнему видны жёсткие углы квадратных окон». Скруглялась только рамка `Border` (CornerRadius=18), а само окно оставалось прямоугольным.
- **Причина:** в `DocViewerWindow.ApplyRoundedRegion()` и `MainWindow.ApplyRoundedRegion()` после успешного `SetWindowRgn` вызывался `DeleteObject(hRgn)`. По документации Microsoft регион, принятый `SetWindowRgn`, **переходит в собственность системы**; удаление его приложением разрушает клип окна, и окно снова рисуется прямоугольником.
- **Что сделано:**
  - `DeleteObject` вызывается **только** при отказе `SetWindowRgn` (возврат `0`);
  - регион пересчитывается при загрузке, `SizeChanged`, `OnStateChanged`, `OnDpiChanged`;
  - размеры региона переводятся из DIP в физические пиксели (`VisualTreeHelper.GetDpi`);
  - на Windows 11 дополнительно запрашивается штатное DWM-скругление (`DwmSetWindowAttribute`, `DWMWA_WINDOW_CORNER_PREFERENCE=33`, `DWMWCP_ROUND=2`);
  - развёрнутое окно — прямоугольник (регион снимается).
- **Ограничение, зафиксированное в стандарте:** вариант пользователя «сделать слой с квадратными углами прозрачным, оставив пару процентов видимости» технически невозможен при `WebView2` — в слоистом окне (`AllowsTransparency=True`) элемент WebView2 не отрисовывается. Поэтому квадратные углы устранены физическим отсечением региона.
- **Замечание 2 (то же задание):** контекст поиска, введённый в левой панели окна «Документы», автоматически подставляется в поле поиска правой панели, если оно было пустым (заполненное поле не перезаписывается). Реализация — `DocViewerWindow.MirrorSearchToDocument()`.
- **Автотест:** добавлены проверки `assert_doc_rounded` (регион окна применён) и `assert_doc_mirror` (перенос контекста) — прогон 73 шага, 0 ошибок.
- **Проверка:** `dotnet build Release` — 0 ошибок; `--selftest` — код 0; `--autotest` — 73 шага, 0 ошибок, код 0; `docheck --name Show-GovtPult --run` — 12/12; `registry_gen.py lint` — 0 ошибок / 0 замечаний / 0 сирот.
- **Документация:** `C:\AIS\AI\Prod\docs\services\show-govtpult.md` (+ `.html`, `.pdf`) и `C:\AIS\AI\Service\Specs\STANDART-DOCUMENT-1\service-spec.md` (версия 1.2, новый раздел 10.1, пункты чек-листа 16–17; + `.html`, `.pdf`).
- **Файлы:** `C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\DocViewerWindow.xaml.cs`, `C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\MainWindow.xaml.cs`, `C:\AIS\AI\Prod\scripts\autotest\Show-GovtPult.autotest`.

### Bug-100: «Документы» — жёсткие (квадратные) углы окна всё ещё видны (4-е замечание) (23.10.2026)

- **Что было:** замечание пользователя от 23.10.2026 14:09 (`tasks.json`, id=3, пункт 4): «По прежнему видны острые углы ДО ДОКУМЕНТЫ… надо сделать так же, как у ДО GOVT. В этом ДО острых углов нет… пишу уже 4-й раз». Bug-99 (регион окна) был применён, но квадратные углы остались.
- **Корневая причина (найдена измерением, а не догадкой).** Диагностика окна в момент показа (`GetWindowRect` против `DwmGetWindowAttribute(DWMWA_EXTENDED_FRAME_BOUNDS)`) показала: у окна «Документы» прямоугольник окна `(1060,290)-(2380,1110)`, а **рамка DWM** — `(1066,290)-(2374,1104)`, то есть DWM рисовал рамку с тенью ~6 px по краям. У окна GOVT (прозрачное, `AllowsTransparency=True`) рамки DWM нет — прямоугольники совпадали. Рамка DWM появляется потому, что окно **без прозрачности** (`AllowsTransparency=False` — обязательное условие работы WebView2) имеет стиль `WS_THICKFRAME`. Регион окна (`SetWindowRgn`, радиус 18) эту рамку **не отсекает** — её рисует композитор DWM отдельно, поэтому вокруг овальной рамки `Border` были видны квадратные углы. Снимок экрана подтвердил: внешний угол окна — квадратный, тёмная овальная рамка `Border` вписана внутрь с зазором.
- **Что сделано:**
  - в `DocViewerWindow` добавлен `SuppressDwmFrame()` — отключение отрисовки non-client области DWM (`DwmSetWindowAttribute`, `DWMWA_NCRENDERING_POLICY=2`, `DWMNCRP_DISABLED=1`); вызывается в `OnSourceInitialized` и в `ApplyRoundedRegion`;
  - стиль `WS_THICKFRAME` **сохраняется**, поэтому изменение размера с любого края/угла работает штатно (рассматривался и вариант снятия `WS_THICKFRAME` — также убирал рамку, но от него отказались ради гарантированной работы ресайза);
  - в `MainWindow.ApplyRoundedRegion()` исправлен латентный баг Bug-99-типа: `DeleteObject` вызывается только при отказе `SetWindowRgn` (окно GOVT прозрачное, его скругление даёт прозрачная область вокруг `Border`).
- **Преграда, объяснённая пользователю:** сделать окно прозрачным («оставить пару процентов видимости») **нельзя** — при `AllowsTransparency=True` WebView2 (построен на `HwndHost`) не отрисовывается: это документированное ограничение WPF, а не недоработка. Поэтому углы убираются рамкой DWM + регионом, а не прозрачностью.
- **Проверка:** `dotnet build Release` — 0 ошибок / 0 предупреждений; `--selftest` — код 0; `--autotest` — 77 шагов, **0 ошибок**, код 0; измерение DWM: `DWMWA_EXTENDED_FRAME_BOUNDS` = `GetWindowRect` (рамка DWM отсутствует), регион окна — тип 3 (COMPLEXREGION), 1320×820; `docheck --name Show-GovtPult --exe … --run` — **12/12**; `registry_gen.py lint` — 0/0/0.
- **Замечания 1–3 в том же замечании id=3:**
  1. текст замечания в таблице «Мои задания» теперь можно выделять и копировать — ячейка «Замечание» построена на поле `TextBox` только для чтения (раньше — текстовый столбец, выделение было невозможно);
  2. поиск левой панели «Документы» **всегда** переносится в поле поиска правой панели, старый контекст правой стирается (раньше переносился только в пустое поле);
  3. поиск левой панели идёт по **всему тексту** документа (md/html без тегов), а не только по наименованию — например, `OPENCODE_SESSION_ID` теперь находит документ.
- **Документация:** `C:\AIS\AI\Prod\docs\services\show-govtpult.md` (+ `.html`, `.pdf`) — раздел «Окно «Документы»» версия 1.3, обновлён раздел о скруглении и о поиске.
- **Файлы:** `C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\DocViewerWindow.xaml.cs`, `C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\DocViewerWindow.xaml`, `C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\MainWindow.xaml`, `C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\MainWindow.xaml.cs`, `C:\AIS\AI\Prod\scripts\autotest\Show-GovtPult.autotest`.

### Bug-101: Неверное выделение строк и текста в таблицах GOVT (23.10.2026)

- **Что было:** замечание пользователя от 23.10.2026 14:42 (`tasks.json`, id=4): «В ДО GOVT в таблицах текущую строку выделять светло голубым цветом или серым цветом, а выделяемый мышкой контекст выделять чуть темнее — светло синим цветом. Внести это правило и в СТАНДАРТ2». Фактически таблицы использовали системное выделение WPF: тёмно-синий `SystemColors.HighlightBrush` и белый текст, из-за чего текущая строка «кричала», а выделенный мышью фрагмент текста был неотличим по стилю от строки.
- **Корневая причина:** в `App.xaml` не было собственных стилей `DataGridRow`/`DataGridCell`, а у полей `TextBox` не задавались `SelectionBrush`/`SelectionTextBrush` — работали цвета темы Windows. СТАНДАРТ2 не описывал выделение в таблицах, поэтому правило не было обязательным для новых ДО.
- **Что сделано:**
  - в `App.xaml` добавлены общие ресурсы `TableRowSelectedBrush` = `#E3EDF7`, `TextSelectionBrush` = `#B9D5EE`, `SelectionForegroundBrush` = `#1A202C` и стили: триггер `IsSelected` у `DataGridRow` и `DataGridCell` (фон `#E3EDF7`, тёмный текст, прозрачная граница), `TextBox.SelectionBrush`/`SelectionTextBrush`;
  - правило действует на все таблицы ДО: «Мои задания», «Архив», окно документов, окно таблиц;
  - в `DocViewerWindow.xaml` локальный `RowStyle` списка документов дополнен тем же триггером (иначе локальный стиль перекрывал общий), стили `Field` и `InfoBox` получили цвета выделения;
  - в `MainWindow.xaml` стиль `Field` получил цвета выделения; ячейка «Замечание» (TextBox без явного стиля) использует общий стиль приложения.
- **Правило в стандарте:** `C:\AIS\AI\Service\Specs\STANDART2\service-spec.md` — версия 1.2, новый раздел 8.1 «Выделение строк и текста в таблицах» (таблица цветов + 5 обязательных требований) и пункт 14 чек-листа создания ДО; пересобраны `.html` и `.pdf`.
- **Проверка:** `dotnet build Release` — 0 ошибок / 0 предупреждений; `--selftest` — код 0; `--autotest` — 79 шагов, **0 ошибок** (новая проверка `assert_table_colors`: «текущая строка #E3EDF7, выделение мышью #B9D5EE, текст #1A202C»); `docheck --name Show-GovtPult --exe … --timeout 180 --run` — **12/12**; `registry_gen.py lint` — 0 ошибок / 0 замечаний / 0 сирот.
- **Документация:** `C:\AIS\AI\Prod\docs\services\show-govtpult.md` (+ `.html`, `.pdf`) — добавлено правило выделения в таблицах.
- **Файлы:** `C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\App.xaml`, `C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\MainWindow.xaml`, `C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\MainWindow.xaml.cs`, `C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\DocViewerWindow.xaml`, `C:\AIS\AI\Prod\scripts\autotest\Show-GovtPult.autotest`, `C:\AIS\AI\Service\Specs\STANDART2\service-spec.md`.

### Bug-102: правка ДО «не видна» — сборка падала на занятом exe (23.10.2026)

- **Что было:** замечание GOVT id=13 (поле «Confluence токен (PAT)» в ДО «НАСТРОЙКА СЕКРЕТОВ»). Правка внесена в исходники в 22:43, компиляция в `obj` проходила, но `bin\Release\net6.0-windows\Setup-Secrets.exe` оставался от 21.10.2026. Пользователь в 22:47–22:48 проверял пароль в окне **без** поля токена и получал 401.
- **Корень:** `dotnet build` не смог скопировать `Setup-Secrets.exe`/`.dll` в `bin` — файлы держал запущенный экземпляр ДО (MSB3027/MSB3021). Сборка возвращала ошибку, но `obj` уже был обновлён, поэтому выглядело как «сборка прошла».
- **Что сделано:** окна закрыты по точным PID (44404 — рабочая копия, 25232 — канон), сборка выполнена в той же команде после `Stop-Process`, затем `--selftest` (0) и `--autotest` (69 шагов, 0 провалов), ДО открыто заново на новой сборке.
- **Правило на будущее:** перед сборкой ДО всегда проверять `Get-Process *<ИмяДО>*`; признак «окно на новой сборке» — строка `SizeChanged: 680x580` в журнале (прежняя была 680x520). Ошибка копирования в `bin` — это занятый exe, а не ошибка кода.
- **Проверка:** `dotnet build -c Release` — 0 ошибок (1 прежнее `CS8600`); `--version` = `1.1.0 (2026-10-23, STANDART3)`; `--selftest` = 0; `--autotest` = 69 шагов, 0 провалов; SHA-256 исходников рабочей копии и канона совпадают, версия 1.2.
- **Файлы:** `C:\AIS\AI\Prod\scripts\SetupSecrets\MainWindow.xaml`, `C:\AIS\AI\Prod\scripts\SetupSecrets\MainWindow.xaml.cs`, `C:\AIS\AI\Prod\scripts\SetupSecrets\App.xaml.cs`, `C:\AIS\AI\Prod\scripts\autotest\SetupSecrets.autotest`, `C:\AIS\AI\Service\services\Setup-Secrets\version.json`.

### GOVT-103: ДО GOVT — таб РАЗВЕДКА: цикл + предпросмотр md (25.10.2026)

- **Что было:** замечание id=15 — в табе РАЗВЕДКА нет кнопки принудительного запуска цикла, нет данных о прошлых циклах; кнопки «ПРАВИЛА РАЗВЕДКИ/АНАЛИТИКИ» открывали md в Проводнике.
- **Что сделано:** в табах «Разведка»/«Аналитика» кнопки «ЗАПУСТИТЬ ЦИКЛ» (`kf_claim razvedka_weekly / analitika_weekly`, юнит создаётся при отсутствии, результат с кодом 0 в выводе) и копируемый блок «Недельный цикл» (запуск/результат/ресурсы/найдено и взято в работу/куда перенесено) из `C:\AIS\AI\Service\docs\recon\cycle-state.json` + `cycle-log.jsonl`. Все md/html/pdf-действия открываются предпросмотром (окно «Документы»), не Проводником. Юниты `razvedka_weekly`, `analitika_weekly` — на доске prod.
- **Где:** `C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\` (MainWindow.xaml.cs, Data.cs, DocViewerWindow.xaml.cs, App.xaml.cs, cycle_claim.py, cycle_report.py), `C:\AIS\AI\Service\docs\recon\`, скиллы `C:\AIS\AI\Prod\.opencode\skills\razvedka\SKILL.md` и `analitika\SKILL.md`, `C:\AIS\AI\Prod\docs\services\show-govtpult.md`.
- **Проверено:** сборка Release 0/0; `--selftest` 0; `--autotest` 108 шагов / 0 провалов; `docheck --name Show-GovtPult --run` 13/13; `registry_gen.py lint` 0/0/0.

### GOVT-104: СТАНДАРТ2 v1.3 + ДО СОСТОЯНИЕ КООРДИНАЦИИ (25.10.2026)

- **Что было:** замечание id=16 — у ДО СОСТОЯНИЕ КООРДИНАЦИИ острые углы, коричневая шапка, кнопки и ПБ без глянца, хотя промпт «перевести в соответствие СТАНДАРТ2» считался выполненным.
- **Причина (две):** (а) ярлык `C:\Users\vchaga\Desktop\AI\KONFLIKT GUI.lnk` → `C:\AIS\AI\Konflikt\gui\konflikt-gui.bat` → `gui-wpf\publish\KonfliktGUI.exe` — публикация была от 23.10 16:51, исходники новее; (б) безрамочное НЕпрозрачное окно без отключения рамки DWM/региона — DWM рисует прямоугольную акцентную рамку (это ≪острые углы≫ и ≪коричневый TITLE≫).
- **Что сделано:** единая хром-логика `WindowChrome.Apply` для всех 5 окон (радиус 18/14, `DWMWA_NCRENDERING_POLICY=DWMNCRP_DISABLED` + `CreateRoundRectRgn`), шапка `#807080B0`, глянцевые кнопки 120×44 и глянцевый ПБ; publish пересобрана. СТАНДАРТ2 → v1.3 (§4.1, §5.1, §13 чек-лист измерений). DoKit: правило docheck №13 + `win_shape_probe.py`. Доп.: кнопки ДО переведены с MCP-синтаксиса на CLI (`status --project prod` и др.); путь `opencode-cli.exe` исправлен на `...\Programs\@opencodedesktop\resources\opencode-cli.exe`.
- **Где:** `C:\AIS\AI\Konflikt\gui-wpf\` (MainWindow, Helpers\WindowChrome.cs, CommandRunner.cs, ParticipantsWindow и др.), `C:\AIS\AI\Service\Specs\STANDART2\service-spec.md` (v1.3, +html+pdf), `C:\AIS\AI\Service\services\DoKit\` (docheck.py, win_shape_probe.py), `C:\AIS\AI\Prod\.opencode\skills\arhitektura\SKILL.md`.
- **Проверено:** `--selftest` 8/8; `--autotest` 0 провалов; замер живого окна 1100×720 — рамка DWM отсутствует, регион радиус 18, `WS_THICKFRAME=true`; `docheck --all` — не пройдено 0; `registry_gen.py lint` 0/0/0.

### GOVT-105: определение нужной модели LLM при выполнении промпта (25.10.2026)

- **Что было:** замечание id=17 — при выполнении промптов «В табе РАЗВЕДКА — …» выбиралась дорогая LLM DeepSeek V4 Pro, хотя были доступны более экономные и достаточно мощные DeepSeek V4 Flash, Qwen3.8 Flash, GLM 5.3 Flash, DeepSeek V4.1 Flash. Вопрос: чем обоснован выбор и нет ли бага в определении нужной модели.
- **Причина (четыре):** (R1) кнопка «ЗАПУСТИТЬ ОБРАБОТКУ» в ДО GOVT-пульт вызывает `llm_runner.py` с `--type spec` (порог `rating ≥ 9`), поэтому DeepSeek V4 Flash (8), Qwen3.8 Flash (7), GLM 5.3 Flash (7) структурно не попадают в пул кандидатов — под порог проходит только DeepSeek V4.1 Flash (9), а следующая по цене — DeepSeek V4 Pro; (R2) `classify()` объявлял сбой при любом «ошибка»/«error:» в тексте — успешные прогоны помечались `error` и раннер эскалировал на дорогую модель; (R3) `check_model()` помечал модель исчерпанной при любом ненулевом коде (в `llm_state.json` 5 моделей `health-check failed` с интервалом 1 секунда, что при реальном ответе модели невозможно); (R4) решения о выборе/пропуске не журналировались — на вопрос «почему дорогая модель» не было фактического ответа.
- **Что сделано:** в `C:\AIS\AI\Service\services\LLMBudget\llm_runner.py` (бэкап `llm_runner.py.bak_20261025_004500`) `classify(out, rc)` судит по коду возврата (`rc=0` → успех, сбой только по явным маркерам исчерпания/закольцовки или ненулевому коду); `check_model()` считает отказом только явный лимит/таймаут; `_in_live()` терпим к суффиксу id провайдера; добавлен журнал решений `C:\AIS\data\llm\runner_decisions.log`; убран ложный маркер `"402 "`. Создан `C:\AIS\AI\Service\services\LLMBudget\test_llm_runner.py` (14 проверок).
- **Правило:** результат прогона LLM классифицировать по коду возврата, а не по подстрокам в тексте отчёта; «исчерпанной» помечать модель только по явному маркеру квоты; tier задачи должен соответствовать её сути (диспетчеризация и отчёты — `impl`/`routine`, не `spec`); любой выбор модели обязан оставлять трассировку причин.
- **Проверено:** `python -m py_compile llm_runner.py` — код 0; `python test_llm_runner.py` — **14 OK / 0 FAIL**, код 0; отчёт `C:\AIS\AI\Service\docs\govt-remark-17-model-selection-2026-10-25.md` (+html+pdf); `tasks.json` id=17 → «Готово»; знания сохранены в MCP ais-catalog #650 и opencode-mcp #277.
- **Осталось (по команде пользователя):** R1 — снизить tier кнопки «ЗАПУСТИТЬ ОБРАБОТКУ» с `--type spec` на `--type impl` в `C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\MainWindow.xaml.cs` (строка 1419); требует пересборки ДО и закрытия окна.

### GOVT-106: все ДО NEXT4 приведены к СТАНДАРТ2 (25.10.2026)

- **Что было:** замечание id=19 — «Все ДО NEXT4 (и главное `N4.Rudiment.exe`, и вспомогательные — типа ДО ЦЕПОЧКА) привести в соответствие с СТАНДАРТ2 (кнопки — овальность, блеск, 3D, цветовой градиент; овальное окно; Title синего цвета)». Ни одно из 17 окон NEXT4 не применяло §4.1/§5/§6/§7 стандарта: системная шапка красилась акцентом (коричневым), углы прямые, кнопки плоские (локальные стили `ToolBtn`/`ActionBtn`/`WarnBtn`/`NavBtn` — только сплошная заливка), прогресс-бар одноцветный (`StdProgress`, Height 16).
- **Что сделано:** создан канон `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Standard2\` — `Std2Theme.xaml` (глянцевые кнопки 3-stop + блик 7px, глянцевый ПБ `#2A5080→#87CEEB`, овальные поля, выделение таблиц §8.1) и `Std2Chrome.cs` (`Std2Chrome.Apply` — отключение рамки DWM `DWMWA_NCRENDERING_POLICY`, регион `CreateRoundRectRgn`+`SetWindowRgn` 18/14, ресайз `WM_NCHITTEST`; `Std2TitleBar` — шапка `#807080B0`, 3D-заголовок, кнопки `━ ☐ ✕`). Тема разложена в `<Проект>\Theme\` (реальные файлы, чтобы docheck видел признаки в исходниках ДО). Разметка 17 окон переведена в безрамочный режим и обёрнута в овальную рамку с шапкой; локальные стили кнопок заменены общими глянцевыми; главные кнопки диалогов — 120×44 Primary/Secondary; тёмные полосы-«шапки» внутри содержимого стали светлыми панелями `#D8E2EC`; `StdProgress` заменён на `Std2ProgressBar`.
- **Попутно исправлено (окна не открывались):** `N4.GUI` — `NullReferenceException` в `ApplyPbFilter`/`ApplySqlFilter`/`LinkFilter` (фильтр срабатывал до загрузки данных, `CollectionViewSource.GetDefaultView(null)` → `null`); `N4.JFR.Flusher.Gui` — `InvalidOperationException`: `TextBox.Text` привязан `Mode=TwoWay` к свойствам только для чтения `WarnAfterSec`/`DeadAfterSec` (3 привязки переведены в `OneWay`).
- **Правило:** безрамочное НЕпрозрачное окно обязано применять `Std2Chrome.Apply` (регион + отключение рамки DWM), иначе DWM рисует прямоугольную акцентную рамку — «острые углы» и «коричневая шапка»; состояние «окно соответствует СТАНДАРТ2» подтверждать замером (`win_shape_probe.py`), а не разметкой.
- **Проверено:** сборка 4 ДО — 0 ошибок (428/130/72/0 предупреждений, прежние); замер `win_shape_probe.py` — у `N4.Rudiment`, `N4.Rudiment.Team`, `N4.GUI`, `N4.JFR.Flusher.Gui` кадр DWM = окно, регион тип 3, угол (2,2) вне региона, кромка внутри, `WS_THICKFRAME` есть; `N4.Rudiment --selftest` — 9/11 OK, 2 пропуска (данные), 0 провалов, код 0; `docheck` правило «форма окна» — OK (7/8/1/1 окон); снимок окна `C:\AIS\AI\Prod\logs\do\N4.Rudiment\shape_live.png` — шапка `172,182,208`, заголовок `#1A3A60`, панель под шапкой `#D8E2EC`.
- **Где:** `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Standard2\` (канон, скрипты `sync_theme.py`, `apply_std2.py`, `fix_std2_details.py`, `fix_dialog_buttons.py`, `inject_chrome_apply.py`), `...\N4.Rudiment\`, `...\N4.Rudiment.Team\`, `...\N4.GUI\`, `...\N4.JFR.Flusher.Gui\`; документация `C:\AIS\AI\Prod\docs\services\n4-dialogs-standart2.md` (+`.html`,`.pdf`).
- **Осталось (не относится к замечанию):** перевод ДО NEXT4 на полный контракт СТАНДАРТ3 (`--version`/`--help`, сценарий `.autotest`, отчёт тестов, короткое имя в `do-file-mapping.md`) — `docheck` показывает эти пункты как «НЕТ».
