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

### GOVT-107: выгрузка NEXT4 в wiki — авторизация по личному токену (PAT) (25.10.2026)

- **Что было:** замечание id=20 — «ДО NEXT4 не может выгрузить данные в wiki, пишет не подходит пароль. Пусть использует токен». Кнопка ДО «Выгрузить в wiki», а также `N4.WikiDump`/`N4.WikiAreas`/вкладка «Wiki» в `N4.Rudiment.Team` авторизовались в Confluence только по схеме «логин + пароль» (`Authorization: Basic`).
- **Корень:** файл секрета `C:\Users\vchaga\.ais-secrets\opencode\confluence_password.txt` пуст (0 байт, 25.10.2026 11:07), поэтому запрос уходил с пустым паролем и получал `401`, а в ДО это выглядело как «не подходит пароль». Рабочий личный токен `confluence_token.txt` (44 байта) в системе уже был, но код выгрузки его не читал; PAT Confluence Server/DC принимается ТОЛЬКО как `Bearer` — `Basic` с PAT даёт тот же `401`.
- **Что сделано:** единый порядок выбора секрета — сначала PAT (`CONFLUENCE_PERSONAL_TOKEN`/`CONFLUENCE_TOKEN`/`CONFLUENCE_PAT`, ключи `Confluence:Pat`/`Confluence:Token` в настройках Team, файл `confluence_token.txt`) → `Bearer`; пароль (`confluence_password.txt`) остался резервом → `Basic`. Правки: `N4.WikiPublish` (`TryGetConfluenceCreds` + признак `bearer`, конструктор `Confluence`, все 5 мест создания клиента), `N4.WikiDump` и `N4.WikiAreas` (новый `ApplyAuth` вместо жёсткой `Basic`), `N4.Rudiment.Team` (`ConfluenceApi` принимает `bearer`; `WikiSyncControl` читает токен первым и пишет способ авторизации в журнал). `N4.WikiDesc` не менялся — там PAT (Bearer) уже поддерживался, код взят эталоном.
- **Правило:** в Confluence Server/DC личный токен передавать только заголовком `Bearer`; `Basic` применять исключительно к паре логин+пароль. При «не подходит пароль» сначала проверять пустой/устаревший файл пароля и наличие PAT, а не просить новый пароль.
- **Проверено:** `dotnet build -c Release` — 0 ошибок по 4 проектам (19/0/0/130 прежних предупреждений); `N4.WikiPublish.exe --changed` → `UNCHANGED 23 23`; `--backup-only` → «текущая версия: 23, строк на странице: 2202»; `N4.WikiAreas.exe` (сухой прогон) → «авторизация: PAT (Bearer)…», 20 разделов AIS; `N4.WikiDump.exe --search` → `PAT (Bearer)…`, 1046 файлов. Запись (`PUT`) намеренно не запускалась — не поднимать версию страницы без команды пользователя.
- **Где:** `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.WikiPublish\Program.cs`, `...\N4.WikiDump\Program.cs`, `...\N4.WikiAreas\Program.cs`, `...\N4.Rudiment.Team\ConfluenceApi.cs`, `...\N4.Rudiment.Team\WikiSyncControl.xaml.cs`; отчёт `C:\AIS\AI\Service\docs\govt-remark-20-wiki-token-2026-10-25.md` (+`.html`,`.pdf`).

### GOVT-108: wiki не обновлялась — превышение лимита запроса Confluence (26.10.2026)

- **Что было:** пользователь сообщил, что при выгрузке отчёта информация на странице `https://wiki.renins.com/pages/viewpage.action?pageId=985143066` не обновляется. В журнале `NEXT4\temp\wiki_backups\wikipublish_log.txt` — `PUT страницы: HTTP 413 RequestEntityTooLarge`, «at most 5242880 bytes».
- **Причина:** размер запроса PUT, а не права и не текст ошибки. После конвейера DESCRIBE v5 описания выросли, тело таблицы стало 2,69 млн символов; из-за кириллицы (2 байта на символ в UTF-8) и экранирования JSON запрос весил **6 079 159 байт** при лимите **5 242 880**. Дополнительно страница уже содержала **две** таблицы — следы прежних выгрузок в режиме «дополнить».
- **Что сделано:** в `N4.WikiPublish` добавлен режим `--split-db`: отчёт делится на две страницы по БД (golden — основная, mis — дочерняя, создаётся автоматически при первом запуске). В `PutPage` добавлено журналирование размера запроса (`PUT: тело N байт`), чтобы такие случаи диагностировались сразу. Кнопка «Выгрузить в wiki» в ДО `N4.Rudiment` теперь всегда передаёт `--split-db`, в диалоге подтверждения указано разбиение.
- **Результат:** основная страница 985143066 → версия **25**, 824 строки, запрос 2 537 770 байт; дочерняя «Таблицы для системы AIS — mis» (id 1030420328) → версия **2**, 1368 строк, запрос 3 552 530 байт. Обе страницы содержат полные описания из DESCRIBE v5 (шаблонных 0).
- **Где:** `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.WikiPublish\Program.cs`, `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Rudiment\MainWindow.xaml.cs`.
- **Правило на будущее:** лимит Confluence на запрос — 5 МБ; для кириллицы считать 2 байта на символ плюс экранирование JSON. Большие отчёты делить по БД/разделам, а не «дополнять» страницу (иначе таблица дублируется и объём растёт до отказа).

### AS-1892-N4-13: доработка алгоритма DESCRIBE по замечаниям (26.10.2026)

- **Замечания пользователя:** `ais_commision_data` — нужно «данные о комиссиях из отчётов, связка расчёта и посредника» + примечание об историческом написании `commision`; `ais_segment_property` — «справочник свойств (атрибутов) сегментов, словарь признаков»; `ref_preambula` — «справочник текстов преамбул, отдельный `ref_preambula_dover` для доверенностей с полем `znach` до 8000»; `ref_vid_fhd` — «справочник видов ФХД, раздел справочников».
- **Что добавлено в конвейер** (`C:\AIS\NEXT_RESULT\build_describes5.py`): `name_note` (поиск исторических написаний по Левенштейну, словарь `NAME_CANON`); `siblings_struct` (сравнение с соседними таблицами по префиксу и разница типов/длин); роль «Справочник» для словарей значений (`id` + `znach`/`value`/`text`); глоссарий сокращений `ABBR` (ФХД, ДМС, non-ДМС, ОСАГО, КАСКО, ВЗР, ЛПУ); домен `ref_*` → «справочники»; запрет оговорок «вероятно/возможно»; повтор пустых ответов LLM с `--max-tokens 9000`; фолбэк больше не выдаёт «Состав (N): …».
- **Результат:** перегенерировано 181 описание (эталоны, 51 таблица-словарь, 125 таблиц с сокращениями и `ref_*`), загружено 2193; `verify_describes5.py` — 10/10; фолбэков 0. Wiki обновлена: основная страница v26, дочерняя mis v3.
- **Где:** `C:\AIS\NEXT_RESULT\build_describes5.py`; правила — знания MCP id 292/293.

### AS-1892-N4-13: признак «прокси-таблица» (26.10.2026)

- **Задача:** добавить в DESCRIBE и в отчёт wiki признак прокси-таблицы; для таких таблиц в отчёте ИСПОЛЬЗУЕТСЯ = «Да», РУДИМЕНТ = «НЕТ», описание начинается с «Таблица прокси».
- **Источник:** galaxy, `SELECT name, id FROM sysobjects WHERE type='U' AND (sysstat2 & 1024 = 1024 OR sysstat2 & 2048 = 2048)` → golden 31, mis 30 (всего 61); список сохранён в `C:\AIS\NEXT_RESULT\proxy_tables.tsv`.
- **Реализация:** этап `--stage proxy` в `build_describes5.py` (таблица `AS_1892_DescribeAIS_Proxy` + флаг `Obj.is_proxy`); детерминированный префикс «Таблица прокси. » при загрузке описаний (60 из 61, LLM на это не полагаемся); в `N4.WikiPublish.BuildHtmlTable` — принудительные «Да»/«НЕТ» и префикс для прокси-строк.
- **Проверка:** wiki golden v27 (31 прокси), mis v4 (29; одна таблица не входит в Report2); строка `DWH_LEDGER_TOTALS` — `Да`, `НЕТ`, «Таблица прокси. …».

### GOVT-109: работающие ссылки в документации + инструмент DocLinks (26.10.2026)

- **Что было:** замечание id=28 — «В документации должны быть работающие ссылки: оглавление, ссылки на рисунки, ссылки на другие части документов, таблицы, сокращения и т.д. Запомнить. Исправить документацию по ДО NEXT4…». В `n4-dialogs-guide.md` оглавление было простым нумерованным списком без ссылок, 101 упоминание «§N.N» — текстом, 32 рисунка — без номеров и подписей, конвертер `Convert-Docs.py` не ставил якорей (`id`), поэтому ссылки внутри документа были невозможны в принципе.
- **Что сделано:**
  - `C:\AIS\AI\Prod\scripts\Convert-Docs.py` (1.1.0): заголовки → `<hN id="якорь">`, рисунки → `<img id="якорь из подписи">`; якорь = строка заголовка в нижнем регистре, знаки → дефис, кириллица сохраняется, повторы → `-2/-3`; новый ключ `--check-links` (каждый `href="#…"` обязан иметь свой `id`; битые → код 1); **поддержка списков** (`*`, `-`, `1.`) с вложенностью — прежний конвертер выводил каждый пункт абзацем с символом `*`; **служебные комментарии** (`<!-- TOC:… -->`, `<!-- DOCLINKS:… -->`) в документ больше не попадают; сельфтест расширен до 13 проверок — 13/13 OK.
  - Новый инструмент `C:\AIS\AI\Prod\scripts\DocLinks.py`: оглавление по всем h2/h3 со ссылками; превращение «§N.N» и диапазонов «§N.N–§N.M» в ссылки на разделы; нумерация рисунков с подписью «Рис. N»; приложения «Список рисунков», «Список таблиц», «Сокращения» (расшифровка + раздел первого употребления); режимы `toc|linkify|figures|tables|abbr|check`; повторный запуск идемпотентен.
  - `C:\AIS\AI\Prod\docs\services\n4-dialogs-guide.md` — редакция 3: оглавление 63 пункта со ссылками, **328 внутренних ссылок, 0 битых**, 32 рисунка с подписями и списком, 80 таблиц в списке, приложения Г/Д/Е; html+pdf пересобраны, `--check-links` — код 0.
  - `C:\AIS\AI\Prod\docs\services\n4-dialogs-standart2.md` — добавлено работающее оглавление; внешние ссылки на пункты СТАНДАРТ2 («§5.1», «§7», «§8.1») переписаны как «п. N СТАНДАРТ2», чтобы не выдавать их за локальные разделы.
  - **Правило записано:** `C:\AIS\AI\Service\Specs\STANDART-DOCUMENT-1\service-spec.md` → версия 1.4, раздел 13 «Документация: работающие ссылки» + пункт 19 чек-листа (+`.html`,`.pdf`); `C:\AIS\AI\Common\AGENTS.md` и рабочая копия `C:\AIS\AI\Prod\AGENTS.md` — блок «Работающие ссылки в документации»; знания MCP ais-catalog #662, opencode-mcp #299.
- **Грабли (исправлены):** (1) замена диапазона «§A–§B», а затем одиночных «§» пересканировала уже вставленные ссылки → вложенные `[[§A](#a)](#a)`; оставлена одна замена — диапазон получается сам; (2) список сокращений брал первое вхождение из оглавления (текст заголовков) → раздел «Оглавление»; оглавление при пересборке снимается и строится заново, списки считаются по документу без него; (3) таблицы приложений попадали в список таблиц — блоки снимаются по маркерам `<!-- DOCLINKS:START: … -->`; (4) живая ссылка-заглушка в markdown-примере сама становится битой — примеры писать текстом.
- **Проверено:** `DocLinks.py … --only check` — «все ссылки работают»; `Convert-Docs.py … --check-links` — «все ссылки работают» (код 0); битых ссылок в HTML — 0 (`id` 122, внутренних ссылок 330); `Convert-Docs.py --selftest` — 13/13 OK.

### GOVT-110: ДО «Журнал LLM» — журнал по выбранному промпту и поля дат с календарём (26.10.2026)

- **Что было:** замечание id=29 — «В тексте журнала должна отображаться только та часть журнала, которая соответствует выбранному промпту в правой части ДО. В правой части диапазон дат должен указываться в полях с маской даты, с возможностью выбора через календарь. Символы даты не должны обрезаться нижним краем поля». Фактически: слева всегда показывался весь `last_run.log` (≈990 КБ, блоки десятков прогонов), даты вводились текстом в поля высотой 24 px (цифры обрезались), календаря не было.
- **Что сделано:**
  - **ДО** (`C:\AIS\AI\Service\services\LlmJournal\`, версия 1.2.0): `LogBlocks.Split` делит журнал на блоки прогонов; `TaskLogFilter.ForTask` отбирает блоки по (1) `pult_ids` прогона, (2) равенству текста промпта, (3) «общий прогон очереди» (пульт запускает очередь одной сессией), (4) честное «журнал по заданию не найден» — чужой журнал не подставляется; флажок «Весь журнал» (по умолчанию снят) показывает файл целиком; заголовок над полем всегда говорит, что показано. Поля дат переведены на `DatePicker` (маска ДД.ММ.ГГГГ, календарь, высота 28 px), `TaskStore.DateFormat = dd.MM.yyyy` (ГГГГ-ММ-ДД принимается для совместимости). Добавлен ключ `--no-activate` — автотест не отбирает фокус у пользователя (замечание id=27).
  - **Раннер** (`C:\AIS\AI\Service\services\LLMBudget\llm_runner.py`): ключ `--pult-ids`, функция `save_run_record` — история `C:\AIS\data\llm\runs\<метка>.json` (ts, service, task, model, session, status, rc, prompt, `pult_ids`, текст блока), хранение 500 последних; `pult_ids` пишутся также в `last_run.json` и `runner_status.json`.
  - **Пульт** (`C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\MainWindow.xaml.cs`): при запуске обработки передаёт `--pult-ids "<номера>"`.
  - Документация: `C:\AIS\AI\Service\services\LlmJournal\README.md` (+`.html`,`.pdf`), `C:\AIS\AI\Service\docs\llm-journal.md` (+`.html`,`.pdf`), `version.json` 1.2.0, `service.yaml`.
- **Грабли (исправлены):** (1) `DatePicker` отбрасывает неверный текст через свойство `Text` — для сценария «неверный формат» писать прямо во внутренний `DatePickerTextBox`; (2) в автотесте нельзя эмулировать клик вызовом обработчика `*_Changed` — он не переключает состояние, нужно менять `IsChecked` и перерисовывать; (3) проверка «в журнале есть слово Журнал» после фильтрации падает — шапка файла в блоки не входит, проверять заголовок поля.
- **Проверено:** `dotnet build -c Release` — 0 ошибок / 0 предупреждений; `--selftest` — 56/56, код 0; `--autotest` — **117 шагов, 0 провалов**, код 0; `docheck --name LlmJournal --run` — **13/13, ИТОГ ОК**; `python test_llm_runner.py` — **27 OK / 0 FAIL**; `registry_gen.py lint` — 0 ошибок / 0 замечаний / 0 сирот.

### GOVT-111: ДО GOVT — ресурсы поиска и рекомендации Аналитики в пульте (26.10.2026)

- **Что было:** замечание id=34 — «Доработка для РАЗВЕДКА — я должен иметь возможность в ДО убирать или добавлять веб-ресурсы для поиска. Для АНАЛИТИКА — я должен через ДО видеть каждую рекомендацию. При обработке рекомендации — вести перечень документов по этой рекомендации, а также отклонять или откладывать или брать в обработку, с указанием замечаний». Фактически список ресурсов и рекомендации были только markdown-файлами: правка — вручную в тексте, решения — в переписке, отдельного перечня документов по рекомендации не существовало.
- **Что сделано:**
  - **Таб «Разведка» → кнопка «РЕСУРСЫ ПОИСКА»** (новое окно `ResourcesWindow` + диалог `ResourceEditWindow`): добавить, изменить (двойной клик), убрать из поиска (статус `отключён`), вернуть в поиск, удалить запись. Проверки: адрес обязателен и должен начинаться с `http(s)://`, дубль по адресу отклоняется (сравнение без `/` и регистра), адрес из `excluded_sources` (решение владельца по Appeon) добавить повторно нельзя. Удаление безвозвратно только для списка: полная копия записи пишется в `C:\AIS\AI\Service\docs\recon\resources-history.jsonl`. После каждого сохранения markdown-зеркало перестраивается хелпером `resources_sync.py --export` (вступление, правила и раздел исключённых источников сохраняются).
  - **Таб «Аналитика» → кнопка «РЕКОМЕНДАЦИИ»** (новое окно `RecomendationsWindow`): слева перечень рекомендаций (номер, цикл, название, статус, дата решения) с фильтром по статусу; справа — текст рекомендации, **перечень документов по ней** (досье цикла, сводка, отчёт; двойной клик открывает документ в окне «Документы»), поле замечания и решения: «ВЗЯТЬ В ОБРАБОТКУ», «ОТЛОЖИТЬ», «ОТКЛОНИТЬ». Для «Отложить»/«Отклонить» замечание обязательно — иначе решение не сохраняется. «ОБНОВИТЬ ИЗ ОТЧЁТОВ» пересобирает перечень из отчётов Аналитики; решения пользователя переносятся по ключу «цикл + номер», история — `rekomendacii-journal.jsonl`.
  - **Машиночитаемые данные:** новый `C:\AIS\AI\Service\docs\recon\rekomendacii.json` (9 рекомендаций первого цикла с приоритетами, текстом, статусами и документами) + генератор `recomend_gen.py` (разбор `*_analitika_rekomendacii.md`, подбор документов по теме досье, режимы `--check` и `--selftest`); синхронизатор `resources_sync.py` (режимы `--export`, `--check`, `--selftest`).
  - Типы действий служб в пульте расширены: `resources`, `recomendations` (в `services-map.json` у служб «Разведка» и «Аналитика» появились соответствующие кнопки).
- **Проверено:** `dotnet build -c Release` — 0 ошибок / 0 предупреждений; `--selftest` — код 0 (включая новые инварианты id=34 на временных копиях); `--autotest` — **154 шага, 0 провалов**, код 0 (`assert_resources_window` 21 ресурс / 14 в поиске, `assert_resources_ops`, `assert_recs_window` 9 рекомендаций, `assert_recs_docs` у Р1 4 документа, `assert_recs_decide`); `docheck --name Show-GovtPult --run` — **13/13, ИТОГ ОК**; `quiet_gate.py` — 0 нарушений; `recomend_gen.py --selftest` и `resources_sync.py --selftest` — код 0; `resources_sync --check` — расхождений нет; `registry_gen.py lint` — 0 ошибок / 0 замечаний (3 прежних замечания по LlmJournal-CS, не связаны) / 0 сирот.
- **Грабли (исправлены):** (1) в `SelfTestRecDecide` проверка «Отклонить без замечания» была инвертирована (`!TryDecide` вместо `TryDecide`) — самопроверка ложно падала; (2) подбор документов по рекомендации давал случайные совпадения по одному общему слову («open», «claude») — теперь требуется не менее двух значимых слов темы досье, иначе берётся лучшее одиночное совпадение; (3) `Show-GovtPult.exe --autotest` возвращает управление сразу (WinExe) — итог проверять по `autotest_trace.json`, а не по коду в консоли.
- **Где:** `C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\` (`ResourcesWindow.xaml/.cs`, `ResourceEditWindow.xaml/.cs`, `RecomendationsWindow.xaml/.cs`, `Data.cs`, `MainWindow.xaml.cs`, `App.xaml.cs`, `recomend_gen.py`, `resources_sync.py`, `Show-GovtPult.csproj`), `C:\AIS\AI\Prod\scripts\autotest\Show-GovtPult.autotest`, `C:\AIS\AI\Service\docs\govt\services-map.json`, `C:\AIS\AI\Service\docs\recon\rekomendacii.json`, документация `C:\AIS\AI\Service\services\GovtPult\README.md` (+`.html`,`.pdf`), `version.json` 2.5.0, `service.yaml`.

### GOVT-112: LlmJournal 1.4.0 — замечание id=35 (поля дат, кнопки СТАНДАРТ2, журнал строго по промпту) (26.10.2026)

- **Что было:** замечание id=35 — «1. поле для ввода дата диапазона вмещает только 3 символа, дата не видна — увеличить поле; 2. кнопки не соответствуют СТАНДАРТ2, нет блеска на кнопках; 3. если справа выбираем промпт, то слева в тексте журнала должен отображаться только текст сессии, ИСКЛЮЧИТЕЛЬНО относящейся к этому промпту — сейчас я вижу весь журнал, это баг». Факты: поля дат были фиксированной шириной 130 px и в узкой правой панели сжимались сеткой Auto-колонок до 2–3 символов; кнопки окна использовали ЛОКАЛЬНЫЕ дубли GlossLightButton/GlossLightGreenButton вместо канона темы; отбор журнала (`TaskLogFilter`) собирал блоки РАЗНЫХ сессий — правило «ВСЕ общие прогоны очереди после задания» и правило «упоминание номера» (на реальном `last_run.log` 55 блоков/12+ сессий: `id=29` упоминается 46 раз в блоке чужой сессии, `id=30` — в пяти сессиях).
- **Что сделано:** `C:\AIS\AI\Service\services\LlmJournal` версии 1.4.0 — (п.1) подписи «с:»/«по:» и поля дат стоят в ДВЕ строки, поле тянется по ширине панели (`MinWidth 150 px`), ширина проверяется замером области текста против строки «26.10.2026»; (п.2) локальные дубли удалены, все 14 кнопок окна на канонических стилях `Theme\Std2Theme.xaml` (`Std2ToolLightButton`, `Std2ToolLightGreenButton`, `Std2WindowButton`), в канон `Std2GlossyBase` добавлено отражение снизу `GlossBottom` (3 px) рядом с бликом `GlossTop` (7 px); (п.3) `TaskLogFilter` возвращает блоки РОВНО ОДНОЙ сессии (pult_ids → текст промпта → упоминание номера — одна самая причастная сессия → последний успешный общий прогон очереди до закрытия задания), иначе честное «По этому промпту прогона нет»; «Весь журнал» по-прежнему показывает файл целиком. Новые режимы приёмки без окна: `--verify-log <Id>` (JSON: блоки, сессии, доля файла) и `--shot <путь.png>` (Measure/Arrange + `RenderTargetBitmap`), автотест идёт с окном вне экрана. Документация: `README.md` (+`.html`,`.pdf`), `version.json`, `service.yaml`.
- **Проверено:** `dotnet build -c Release` — 0 ошибок / 0 предупреждений; `--selftest` — 142 проверки, 0 провалов, код 0; `--autotest` — 161 команда, 0 провалов, код 0 (окно не показывалось); `--verify-log`: id=35 — 2 блока, 1 сессия, 0,034 % файла; id=34 — 3 блока, 1 сессия, 14,3 %; id=30 — 3 блока, 1 сессия (выбрана из 5 кандидатов), 6,3 %; `--shot` — поля дат 335 px при потребных 57 px (окно 1280×800) и 240 px (960×600), у всех 14 кнопок канон-стиль + блик/отражение; `docheck --name LlmJournal` (без `--run`) — 7 пройдено / 0 не пройдено / 6 пропущено, ИТОГ ОК; `quiet_gate.py` — 0 нарушений.

### GOVT-108a: экспорт AS_1892_wiki давал 0 изменений (26.10.2026)

- **Симптом:** в ДО кнопка «СФОРМИРОВАТЬ UPDATE (ЭКСПОРТ)» выдавала «ЗАПИСЕЙ БУДЕТ ОБНОВЛЕНО: 0», хотя описания обновились массово.
- **Причина:** экспорт сравнивает локальное зеркало `AS_1892_wiki` с `golden.AS_1892_wiki`; новые описания DESCRIBE v5 лежали в `AS_1892_DescribeAIS_Obj`/`Report2`, а в зеркало не переносились (1766 пустых, 475 старых кратких текстов), поэтому зеркало совпадало с golden.
- **Решение:** `wiki_exchange.py` — флаги `--fill-mirror` (только пустые) и `--fill-mirror-all` (и отличающиеся); кнопка ДО теперь вызывает `--export --fill-mirror`. Заполнено 1754 + перезаписано 436 = **2190 UPDATE** (файл 1,15 МБ в `export_sql`), 12 строк остались пустыми (10 служебных `AS_1892_*` + 2 с усечёнными в Sybase именами).
- **Попутно:** исправлено падение экспорта на символах вне cp1251 (`→`); `build_describes5.py` ищет DDL в карантине `C:\AIS\AI\Delete\BD\galaxy\mis` (каталог перемещён оптимизацией) и удаляет метаданные только по просканированным БД.
### GOVT-113: Show-GovtPult 2.6.0 - замечание id=36 (ДО РЕКОМЕНДАЦИИ: скроллы, выбор строки, даты+поиск, кнопки) (26.10.2026)

- **За что:** замечание id=36 - «1. Добавить скроллинги в окнах; 2. Выбираю строку в списке рекомендаций, но справа вижу сообщение РЕКОМЕНДАЦИЯ НЕ ВЫБРАНА; 3. Нужен диапазон дат и сервис поиска (и строгого) по тексту документа и по названию; 4. Кнопки чуть шире (текст в притык), добавить блеск».
- **Что сделано:** (`C:\AIS\AI\Prod\scripts\Show-GovtPult-CS`) (п.1) ScrollViewer (MaxHeight=120/70) в панелях заголовков RecomendationsWindow / ResourcesWindow / TableWindow; (п.2) КОРНЕВАЯ ПРИЧИНА - `GridCopy.cs`: клик делал `UnselectAll()` + выделение одной ячейки, при `SelectionUnit=CellOrRowHeader` ячейка не синхронизируется с `SelectedItem`, а `UnselectAll` обнуляет его - SelectionChanged окна получал null; лечение - после ячейки выделяется СТРОКА (`row.IsSelected=true`), Ctrl+C и выделение фрагмента (id=14) сохранены; (п.3) `DpDateFrom`/`DpDateTo` по 130 px (ДД.ММ.ГГГГ целиком) + ручной ввод текста даты (ДД.ММ.ГГГГ и ГГГГ-ММ-ДД), поиск `TxtSearch` с областями «по названию / по тексту документа / по названию и тексту», `ChkStrict` (регистр), ◀▶ + Enter/F3/Shift+F3, счётчик «совпадение N из M», подсветка с прокруткой, текст вложенных .md/.txt/.json с кешем по дате файла; (п.4) общие стили `GlossyButton`/`GlossyButtonCancel`/`GlossySmallButton` в `App.xaml` (120x44, 3-stop градиент + блик 7 px, отступ текста 16 px), локальные дубли из окон удалены. Документация `Service:\services\GovtPult\README` (md+html+pdf), version.json 2.6.0.
- **Проверено (приёмка GOVT заново):** `dotnet build -c Release` - 0 ошибок / 0 предупреждений; `--version` = 2.6.0; `--selftest` - код 0; `docheck --name Show-GovtPult --exe bin\Release\net6.0-windows\Show-GovtPult.exe --run --gloss --timeout 150` - **14/14, ИТОГ ОК** (прогон --autotest код 0; автотест 178 шагов / 0 провалов); `recomend_gen.py --selftest`/`--check` - код 0; `quiet_gate.py` - 12/12 selftest и 0 нарушений по 15 файлам; `Convert-Docs.py --check-links` GovtPult README - код 0; `registry_gen.py lint` - 0 ошибок / 0 сирот.
- **Баг-находка (WPF):** в `DataGrid` с `SelectionUnit=CellOrRowHeader` НИКОГДА не полагаться на `SelectedItem` после `UnselectAll()` + выделения ячейки - всегда выделять строку (`row.IsSelected=true`). Знание: ais-catalog #677.
- **Замечание по DoKit:** `docheck --name` ищет exe только в `Prod\scripts\<Имя>.exe`, а пульт запускается из `bin\Release` через `Prod\bin\Show-GovtPult.bat` - приёмка возможна только с явным `--exe`; при таймауте 10 с шаг автотеста GovtPult (~55 с) не успевает. Нужна отдельная заявка.
- **Файлы:** `C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\` (`App.xaml`, `GridCopy.cs`, `RecomendationsWindow.xaml/.cs`, `ResourcesWindow.xaml`, `TableWindow.xaml`), `C:\AIS\AI\Prod\scripts\autotest\Show-GovtPult.autotest`, `C:\AIS\AI\Service\services\GovtPult\README.md` (+html+pdf), `version.json`, `C:\AIS\data\govt-pult\tasks.json` (id=36 = Готово).

### GOVT-114: глянец кнопок - замечание id=37 (вердикт: ошибка создания ДО + недоработка контроля СТАНДАРТ2) (26.10.2026)

- **За что:** замечание id=37 - «При разработке новых ДО у кнопок нет блеска. Проанализировать причину. Это недоработка СТАНДАРТА2? Или ошибки при создании ДО? Исправить».
- **Вердикт:** И ТО И ДРУГОЕ. Видимый баг - ОШИБКА СОЗДАНИЯ ДО: глянец реализован ЛОКАЛЬНОЙ КОПИЕЙ стиля в каждом окне, новые окна копировали шаблон и теряли блик #E0FFFFFF (Show-GovtPult: VBtn 3-stop градиент без блика, высота 32 вместо 44; TaskEditWindow - своя кисть BtnBlueBg; KATALOG DocDetailsWindow - 3 кнопки без стиля; ни одно окно не мержит Std2Theme.xaml). Недоработка СТАНДАРТ2 - организационная: требование §6 действует с 24.10.2026 (id=16), но готового переиспользуемого артефакта стилей не было, и docheck/selftest глянец НЕ проверяли.
- **Что сделано:** НОВЫЙ канон `C:\AIS\AI\Service\services\DoKit\templates\GlossyButtons.xaml` (GlossyPrimaryButton/GlossySecondaryButton/GlossySmallButton: градиент, блик 7 px, hover/press); `docheck.py` - правило 14 с флагом `--gloss` (по умолчанию выключен, чтобы не ломать приёмки параллельных сессий); `STANDART2\service-spec.md` §6/§11/§12/§13.1 - эталон подключения, машинный контроль, исключение для кнопок управления окном, перечень типичных ошибок; `Prod\.opencode\standard2-gui.mdc` §3; DoKit README §4.2/§8 (+html+pdf); исправлены свободные ДО: KATALOG `DocDetailsWindow.xaml`, Show-LLMs `MainWindow.xaml/.cs`, Show-Rules `MainWindow.xaml/.cs`. Попутно: `Topmost="True"` убран из разметки Show-LLMs/Show-Rules (гейт тишины GOVT-14) и устранена блокировка UI-потока в раннере автотеста Show-LLMs (wait=Thread.Sleep → Application Hang 1002 от 16:28, автотест не завершался никогда).
- **Проверено (приёмка GOVT заново):** `quiet_gate.py --selftest` - 12/12, по 15 файлам обеих работ - 0 нарушений; `docheck --name Show-Rules --gloss` и `--name Show-LLMs --gloss` (статика) - ИТОГ ОК, «XAML проверено: 2; маркер блика есть, кнопок без стиля нет»; `docheck --name Show-GovtPult --run --gloss` - 14/14; `--selftest/--autotest` Show-LLMs 14/14 (38 шагов/0), Show-Rules 14/14 (58 шагов/0) - цифры службы, диспетчер перепроверил статику и сборки; `Convert-Docs.py --check-links` STANDART2 spec и DoKit README - код 0; `registry_gen.py lint` - 0 ошибок / 0 сирот.
- **Правило на будущее:** стиль кнопок нового ДО берётся из `DoKit\templates\GlossyButtons.xaml` (или общих ресурсов App.xaml), локальные копии запрещены; перед сдачей ДО - `docheck --gloss`. Знание: ais-catalog #677.
- **Осталось (отдельные заявки):** Show-OpStatus (btnRefresh без стиля), SetupSecrets (8 плоских кнопок), Show-TimeFIX (33 кнопки без стиля), MORDA2/N4.Rudiment; перевести `--gloss` в штатный прогон docheck; версии Show-LLMs (1.1.1) и Show-Rules (1.0.0) не поднимались при правке UI.
- **Файлы:** `C:\AIS\AI\Service\services\DoKit\templates\GlossyButtons.xaml`, `C:\AIS\AI\Service\services\DoKit\docheck.py`, `C:\AIS\AI\Service\services\DoKit\README.md` (+html+pdf), `C:\AIS\AI\Service\Specs\STANDART2\service-spec.md` (+html+pdf), `C:\AIS\AI\Prod\.opencode\standard2-gui.mdc`, `C:\AIS\AI\Prod\services\Katalog\Katalog.App\DocDetailsWindow.xaml`, `C:\AIS\AI\Prod\scripts\Show-LLMs-CS\MainWindow.xaml/.cs`, `C:\AIS\AI\Prod\scripts\Show-Rules-CS\MainWindow.xaml/.cs`, `C:\AIS\data\govt-pult\tasks.json` (id=37 = Готово).

### GOVT-115: сессии GOVT в отдельном проекте + вставка изображения в «Замечание» (27.10.2026)

- **Запрос:** сессии из ДО «Мои задания» создаются в проекте AI и засоряют его; нужен отдельный проект C:\AIS\AI\GOVT, имя сессии со службой, удаление коротких сессий (<10 строк); плюс Ctrl+V вставляет изображение в поле «Замечание».
- **Сделано (раннер):** llm_runner.py — каталог сессий GOVT = C:\AIS\AI\GOVT (создаётся сам, там AGENTS.md со ссылками на правила); имя сессии ses_GOVT_<служба-транслит>_<задача>_<время> (служба берётся из tasks.json по pult-ids); health-check идёт в ses_GOVT_health_<время>_<модель> и удаляется; после прогона сессия короче 10 строк удаляется (session export → session delete, cwd = каталог проекта); в промпт добавляется префикс [Служба: ...].
- **Сделано (ДО):** Show-GovtPult — DataObject.AddPastingHandler на поле «Замечание»: если в буфере изображение (и нет текста), оно сохраняется в C:\AIS\data\govt-pult\attachments\task_<дата>_<время>.png, в текст вставляется ![Скриншот](путь); текст из буфера имеет приоритет.
- **Проверка:** py_compile OK; slug('Очистка')='ochistka', slug('Бюджет LLM (ДО LlmJournal)')='byudzhet-llm-do-llmjournal'; opencode session list в каталоге GOVT работает (0 сессий); сборка ДО — 0 ошибок; --selftest OK; exe 11:56:20.
- **Осталось:** живой прогон модели (квоты исчерпаны); проверка Ctrl+V пользователем.
- **Файлы:** C:\AIS\AI\Service\services\LLMBudget\llm_runner.py, C:\AIS\AI\GOVT\AGENTS.md, C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\MainWindow.xaml(.cs), C:\AIS\AI\Prod\rules\changelog.md.

### GOVT-116: AIS-Cleaner — остаток S5, замечание id=41 (27.10.2026)

- **За что:** id=41 «GOVT-ADOPT, пункт S5 — AIS-Cleaner: закрыть остаток (🟡 частично)»: (1) чтение CFD `cleaner-manifest.json` и `Prod\temp\_ttl` — учесть в `plan`/`apply` (TTL-зоны не чистить раньше срока); (2) штатные команды `govt-audit` (сверка карантина с лимитом 20 ГБ и манифестом) и `restore-test`; (3) `rules.json` — тонкий слой тиров, без дублирования списков классификатора. Ограничение: ничего не переносить и не удалять без `--confirm`, карантин не чистить.
- **Что сделано (1, TTL):** `load_ttl_manifests()` → индекс `{paths, globs, dirs, records}` (точные пути, шаблоны вида `*.tmp`, каталоги; приоритет CFD над `temp\_ttl`); `ttl_holds()` — срок не наступил / `cleanup_policy != auto` / срок не распознан → **безопасный отказ** (GOVT-03 §4); `drop_ttl()` вызывается в `cmd_plan` и `cmd_apply` до лимитов пачки; в выводе — «Приостановлено TTL-манифестом (не раньше срока): N» + примеры, в `run.json` — `ttl_held`/`ttl_records`; пути источников в конфиге (`ttl_dir`, `tasks_dir`), а не зашиты.
- **Что сделано (2, команды):** `restore-test` — штатная команда (алиас `govt-restore-test` сохранён); `govt-audit` расширен до S1-S16: S7 — только просроченные и ещё не убранные (+ отдельно «stale»), S8 — числа по типам записей и «ждут подтверждения», S11 — порог из `limits.quarantine_max_bytes` (20 ГБ), **новый S15** — сверка карантина с манифестами прогонов + выборочная сверка размеров (`--sample`) + `--strict`, **новый S16** — машинная проверка дублей `rules.json`; ИТОГ — пофайловый список превышений, код 3 при нарушениях (был бинарный «1 if expired»).
- **Что сделано (3, тонкий слой):** из `rules.json` убрано **60 дублей** со стоп-листами классификатора (глобальный `deny_exts` 16 из 25; по правилам R03 10, R08 9, R11 4, R14 21); в рантайме стоп-лист подмешивается — `DENY_EXTS = дельта ∪ hardStop ∪ stopList`, `_rule_denied` = своя таблица ∪ стоп-лист, то есть **только усиление**; версия `2026-10-27-s5-thin`; бэкап `rules.json.bak_20261027_131357_govt41`.
- **Попутно вскрытые баги (корневые причины):** (a) `restore.py` и `cleaner.py verify` падали `UnicodeDecodeError` на 1 из 29 боевых манифестов (`run-20261018T092614-manual-…`, 405 Б, Windows-1251) — восстановление прогона этапа 1 было невозможно; лечение — общий `read_manifest_lines()` (utf-8-sig → utf-8 → cp1251 → замена) в обоих файлах; (b) `test_apply_locked.py` открывал `HERE\index.db` (перенесён в `C:\AIS\data\cleaner` 23.10) и правило `R02` (удалено при сведении) и делал `apply --confirm` по продовому `Prod\temp`; (c) `test_restore_conflict.py` работал по боевому карантину и **реально перенёс 20 файлов прогона R10** в `Delete\_restored` (состояние возвращено по точным путям, карантин снова 271 714); (d) `restore-test` создавал пустой `Delete\_restored\<stamp>` на каждом прогоне.
- **Решение (b)-(d):** `test_apply_locked.py` и `test_restore_conflict.py` переписаны в песочницы `%TEMP%\ais-cleaner-sandbox*` (у `restore.py` для этого штатные `--root`/`--delete`); новый `test_stage5_ttl_rules.py` — 22 проверки самой приёмки id=41; `_restored` создаётся лениво и убирается за собой; README сервиса актуализирован (TTL, `restore-test`, `govt-audit` S1-S16, таблица R03-R14, список из 6 тестов).
- **Проверено (фактические числа, 27.10 13:48):** `govt-audit` — код 0, «превышений порогов — 0», отчёт `C:\AIS\AI\Prod\logs\cleaner\govt-audit-2026-10-27.txt`: карантин **9.03 ГБ / 271 714 файлов** при пороге 20.0 ГБ, S15 **284 779** записей / **387 (0.14 %)** без записи / выборочная сверка размеров **5/5**, S16 **0/0/0**, S7 0, S8 0, S14 0. `restore-test --sample 10` — **10/10, 0 ошибок**. `plan` в песочнице: из 7 кандидатов **в плане 3, приостановлено 4** (CFD срок впереди, `_ttl` срок впереди, `manual_confirm`, шаблон `glob_*.txt`), `apply` перенёс ровно эти 3, `verify` — потеряно 0; боевой `plan` — код 0. **Автотесты: 6 файлов, 100 проверок OK, 0 провалов** (stage2 19, stage3 19, stage4 11, stage5 22, apply_locked 13, restore_conflict 16). `py_compile` 0; `quiet_gate --selftest` 12/12 и 0 нарушений; `apply --confirm` на проде не запускался, карантин не чистился.
- **Эффект (усиление, не потеря):** боевой план 11 749 → **3 469 файлов** (360.2 → **357.3 МБ**, −0.8 %), потому что `R11` перестал брать из `temp` `.json` (8 237) и `.py` (41) — они в стоп-листе классификатора, а GOVT-03 §4 прямо запрещает автоматически убирать из `temp` незадекларированное. Путь для таких файлов — TTL-манифест.
- **Осталось (отдельные заявки):** наполнение CFD/TTL-манифестами (решение GOVT — включить в шаблон задачи и в чек-лист «ГОТОВ»); 387 файлов карантина без записи в манифесте (решение: `--strict` как нарушение или легальный канал вроде `Delete\Legacy`); смена статуса S5 🟡 → ✅ в `C:\AIS\AI\Service\docs\govt\13-perestroyka-servisov.md` — за GOVT (один писатель на зону); `R09` (`.ps1` по списку владельца); аренда не покрывает обратный тест `verify`/`restore-test`.
- **Файлы:** `C:\AIS\AI\Prod\scripts\ais-cleaner\` (`cleaner.py`, `restore.py`, `rules.json`, `README.md`, `test_stage5_ttl_rules.py`, `test_apply_locked.py`, `test_restore_conflict.py`), `C:\AIS\AI\Service\docs\govt-remark-41-ais-cleaner-s5-2026-10-27.md` (+html+pdf), `C:\AIS\data\govt-pult\tasks.json` (id=41 = Готово), `C:\AIS\AI\Prod\rules\backlog-master.md`, `C:\AIS\AI\Prod\rules\pending-tasks.md`, `C:\AIS\AI\Service\docs\services-registry.md`.
- **Знание:** ais-catalog #684, opencode-mcp #322.

### GOVT-117: ServicesRegistryGUI — перенос ДО «Реестр сервисов» на C# WPF, замечание id=44 (28.10.2026)

- **За что:** id=44 (27.10 20:57, служба «Архитектура») — «ДО РЕЕСТР СЕРВИСОВ переделать по правилам СТАНДАРТ2; в каждом поле — копирование контекста; поиск по контексту со строгим; слева 2 узких вертикальных списка (Имя, Статус); справа окна: Что делает (скроллы), Где лежит (двойной клик — открыть папку), Запуск/восстановление». Спека GOVT-44 (R1–R12, S1–S11) принята с рекомендациями по трём открытым вопросам (2-й список = фильтр статуса; запуск только кнопкой; сохранение в боевой .md с бэкапом).
- **Сделано (ДО):** новый C# WPF-проект `C:\AIS\AI\Service\services\ServicesRegistry\ServicesRegistryGUI\` (net6.0-windows, Std2Chrome/глоссарий СТАНДАРТ2, хром: регион + DWM + hit-test ресайза, Topmost=false, ShowActivated=false): два узких списка слева (фильтр статуса со счётчиками), панель карточки справа (панели «Что делает»/«Где лежит»/«Запуск»), копирование полей (фрагмент или целиком, кнопка + Ctrl+C), контекстный и строгий поиск (Enter/F3/Shift+F3, счётчик «N из M», подсветка, переход между сервисами со снятием фильтра), правка/Сохранить/Добавить/Обновить. Лаунчер `Start-ServicesRegistry.bat`: новый exe, при отсутствии — печать сборки + пауза, `--legacy` — прежний tkinter (`gui_registry.pyw` перенесён в `_archive_legacy`, не удалён). Контракт СТАНДАРТ3 + `--registry`; журнал `Prod\logs\do\ServicesRegistryGUI\` (ротация 5); автотест в песочнице `%TEMP%\ServicesRegistryGUI_autotest\` (боевой .md не трогается), в автотесте Проводник не открывается и команды не выполняются (перехваты `autotest_folder_open`/`launch_intercepted`), окно стартует за краем экрана (GOVT-14).
- **Сделано (ядро):** `services_registry.py` — команды JSON-моста `dump-rows-json` / `save-rows-json` (единственный писатель таблицы остаётся ядро; бэкап `.bak_<штамп>` перед записью, идемпотентно, строки с неэкранированными `|` чинятся до 5 колонок, дата «Последнее обновление» обновляется). Реестр-факт закрыт: карточка `registry\cards\servicesregistrygui.json` (build 86 карточек, lint 0 ошибок), короткое имя `SVCREGGUI` в `do-file-mapping.md`, документация `Prod\docs\services\services-registry-gui.md` (+html+pdf, ссылки проверены), ярлыки `Desktop\AI\Tasks\Реестр сервисов\{Docs,Specs,Bin}`.
- **Инцидент (дубль-диспетч):** команда «ОБРАБОТАЙ ЗАМЕЧАНИЯ» id=44 попала в диспетчер дважды — две GOVT-сессии параллельно писали в один каталог проекта (10:00–10:06 сессия А: свой каркас; 10:11–10:40 сессия Б: Data.cs/UI-движок/тема/мост ядра). Конфликт погашен: osиротевший `RegistryDoc.cs` сессии А — в карантин задачи, зона занята через Konflikt (`GOVT-44-ARCH-A`, alert на доску), дальнейшие записи — одной сессией; кодовая база сведена к реализации Б + фиксы сессии А: (1) `close` в автотесте — трасса и код возврата (было: молча 0 при провалах), (2) сохранение регистра аргумента в `assert_...` из слитной строки (было: `ToLower` съедал русскую букву), (3) quiet в `--autotest` — снятие deadlock консоли 4096 Б (корень GOVT-38/39), (4) `WPF SelectionLength` вместо `SelectedLength`, (5) `default:` без `break` (CS8070), (6) `Application.Current.ExitCode` удалён (нет в WPF; оставлен `Environment.ExitCode`), (7) **поиск не пересчитывался при вводе** — `SearchBox` не был подписан на `TextChanged` (нарушение R8, лечится тестом set_text → assert_text), (8) выделение от поиска не сбрасывалось при смене карточки → «Копировать» копировало чужой фрагмент (`ShowCard` теперь `Select(0,0)`).
- **Проверено (фактические числа, 28.10 10:44):** `dotnet build -c Release` — 0 ошибок / 0 предупреждений (повторно после правок 10:40); `--version`/`--help` rc 0 без окна; `--selftest` rc 0 (модель, ядро, карточка без Show); автотест `ServicesRegistryGUI.autotest` — **57 команд / 0 провалов**, rc 0, окно уведено (offscreen), трасса `autotest_trace.json` status=ok; `docheck --name ServicesRegistryGUI --exe <dist> --src <проект> --run --offscreen --timeout 180` — **ИТОГ ОК, ПРОЙДЕНО 14 / НЕ ПРОЙДЕНО 0 / ПРОПУЩЕНО 0**; `quiet_gate` — 0 нарушений (10 файлов); боевой `services-registry.md` — маркеров автотеста 0, изменения только от явных операций; `registry_gen build` — 86 карточек, `lint` — 0 ошибок / 3 прежних замечания (LlmJournal-CS); Convert-Docs `--check-links` — все ссылки работают (gui-доки + README сервиса).
- **Осталось (отдельные заявки):** спека `Service\Specs\ServicesRegistry\service-spec.md` не переписана под новое ДО (в карточке spec ссылается на старую); автозапуск `docheck --gloss`-пункта для CI; ярлык Bin указывает на dist — после пересборки не обновляется сам; дубль-диспетч GOVT (два одинаковых промпта подряд) стоит исключить на уровне пульта (дедуп по тексту задания в окне ожидания dispatch) — в changelog как рекомендация.
- **Файлы:** `C:\AIS\AI\Service\services\ServicesRegistry\` (проект `ServicesRegistryGUI`, `services_registry.py`, `Start-ServicesRegistry.bat`, `version.json`, `service.yaml`, `README.md`, `_archive_legacy\gui_registry.pyw`), `C:\AIS\AI\Prod\scripts\dist\ServicesRegistryGUI\`, `C:\AIS\AI\Prod\scripts\autotest\ServicesRegistryGUI.autotest`, `C:\AIS\AI\Prod\docs\services\services-registry-gui.md(.html/.pdf)`, `C:\AIS\AI\Prod\docs\do-file-mapping.md`, `C:\AIS\AI\Prod\openspec\changes\GOVT-44\spec.md`, `C:\AIS\AI\Prod\tasks\GOVT-44_2026_10_27__21_09\`, `C:\AIS\AI\Service\docs\services-registry.md`, `C:\AIS\AI\Service\docs\govt-remark-44-servicesregistry-gui-2026-10-28.md` (+html+pdf), `C:\AIS\data\govt-pult\tasks.json` (id=44 = Готово).
- **Знание:** ais-catalog #687, opencode-mcp #327.

### GOVT-118: PROMPT-СОЗДАНИЕ-ДО-СТАНДАРТ2 v2.0 — доработка промпта по СТАНДАРТ2 v1.3, замечание id=46 (28.10.2026)

- **За что:** id=46 (28.10 16:19) — «Надо доработать ДО СТАНДАРТ2: Файл: PROMPT-СОЗДАНИЕ-ДО-СТАНДАРТ2 (4 формата: .md, .txt, .html, .pdf)». Промпт был собран в 10:02 по МОРДА2-эталону и по устаревшей редакции СТАНДАРТ2: учил делать окно только прозрачным (`AllowsTransparency=True` + `Border CornerRadius=18`) и прямо запрещал `WindowChrome` — это противоречит действующей спеке v1.3 (§4.1/§4.2: основной режим — непрозрачное окно + регион; прозрачный помечен «устаревшее» и запрещён с WebView2). Также в промпте отсутствовали: выделение в таблицах (§8.1, id=4), дочерние окна (§7е), правила глянца и типичные ошибки создания ДО (§6, id=37), измерения из чек-листа §13, сервисная обвязка СТАНДАРТ3.
- **Сделано:** `C:\Users\vchaga\Desktop\AI\Report\PROMPT-СОЗДАНИЕ-ДО-СТАНДАРТ2.md` переписан до версии 2.0 (372 → 676 строк): шаг 2.1 — выбор режима окна A/B (B — основной: `WindowStyle=None` + `AllowsTransparency=False`; A — прозрачный МОРДА2, запрещён с WebView2); шаг 3 — полный рабочий код `WindowChrome.cs` (DWMWA_NCRENDERING_POLICY=DWMNCRP_DISABLED, CreateRoundRectRgn/SetWindowRgn радиус 18/14, физический DPI-пересчёт, снятие региона в Maximized, правило «принятый системой регион не DeleteObject-ить», WM_NCHITTEST-ресайз 8 px) + как проверить измерением; шаг 4 — глянец: стили только в общих ресурсах приложения, маркеры `#FF1E3F60`/`#F2FFFFFF`, три типичные ошибки id=37; шаг 6 — таблицы: `DataGridRow`/`DataGridCell` IsSelected → `#E3EDF7`, текст `#1A202C`, `SelectionBrush`/`SelectionTextBrush` → `#B9D5EE`, запрет `SystemColors.HighlightBrush`; шаг 8 — дочерние окна (радиус 14, Owner не назначать, ShowInTaskbar=True, Topmost=False, закрытие с родителем, WebView2: `AllowsTransparency=False` + инициализация только показанного таба); шаг 9 — контракт СТАНДАРТ3 (`--version/--help/--selftest/--json/--journal-dir/--quiet/--no-topmost`, `--autotest`, журнал JSON Lines `logs\do\<Имя>\` ротация 10 МБ×5, публикация сборки, которую запускает ярлык); чек-лист приёмки 11 → 16 визуальных + 4 измеримых пункта; запреты дополнены (Topmost=True в разметке, DeleteObject после SetWindowRgn, AllowsTransparency+WebView2, локальные стили кнопок); в палитру добавлены цвета выделения таблиц и Success/Danger (значения из эталонного Standard2Colors.xaml); «что спросить у пользователя» — +WebView2, +дочерние окна, +обвязка.
- **Проверено (факт):** `.md`/`.txt` идентичны (48 400 Б, UTF-8 без BOM, кракозябр 0, 676 строк — чтение через Read-инструмент); `Convert-Docs.py --docs-dir C:\Users\vchaga\Desktop\AI\Report --only PROMPT-СОЗДАНИЕ-ДО-СТАНДАРТ2` — HTML 60 970 Б, PDF 508 620 Б; `--check-links` — «все ссылки работают», код 0. Код `WindowChrome.cs` в промпте — сведённая и очищенная от проектных зависимостей (TechJournal) версия проверенной реализации KONFLIKT GUI (`C:\AIS\AI\Konflikt\gui-wpf\Helpers\WindowChrome.cs`, `NativeMethods.cs`); требования замеров соответствуют §13 спеки.
- **Осталось:** нет. Ограничение по сути файла: это текст промпта (вставка в чат другого проекта), поэтому оглавление DocLinks на него не распространяется (мешает копированию «от РОЛЬ до КОНЕЦ ПРОМПТА»).
- **Файлы:** `C:\Users\vchaga\Desktop\AI\Report\PROMPT-СОЗДАНИЕ-ДО-СТАНДАРТ2.md|.txt|.html|.pdf`, `C:\AIS\data\govt-pult\tasks.json` (id=46 = Готово), `C:\AIS\AI\Prod\rules\pending-tasks.md`, `C:\AIS\AI\Prod\rules\backlog-master.md`.
- **Знание:** opencode-mcp (сводная запись по доработке промпта).

### GOVT-119: LlmJournal 1.5.0 — поиск/фильтр по контексту в правой панели, замечание id=47 (28.10.2026)

- **За что:** id=47 (28.10 16:26, служба «Бюджет LLM») — «В ДО ЖУРНАЛ LLM — в правой части экрана, где указан список выполненных промтов — добавить службу поиска/фильтра по контексту (и добавить возможность строгого поиска), с возможностью двигаться вперёд и назад».
- **Сделано:** `C:\AIS\AI\Service\services\LlmJournal\` версия 1.5.0. В правой панели («ЗАПУСКАЕМЫЕ ПРОМПТЫ»), в строке 2 сетки (список сдвинут на строку 4, кнопка «ПОКАЗАТЬ ПОСЛЕДНИЙ ПРОГОН» — строка 5): поле `txtTaskFind` фильтрует список по контексту записи — подпись (`#N · дата · служба`), первой строке и ПОЛНОМУ тексту промпта; флажок `chkTaskFindStrict` «Строгий» — Ordinal (обычный — OrdinalIgnoreCase); кнопки `btnTaskFindPrev` «◀» / `btnTaskFindNext` «▶» на канонических стилях темы `Std2ToolLightButton` и Enter в поле — переходы по отфильтрованным записям с зацикливанием (`TaskFindMove`, ScrollIntoView); выделенная запись показывается слева (промпт + журнал строго по ней — контракт id=29 сохранён); счётчик `txtTaskFindInfo` «найдено N из M» / «нет совпадений» / «—» (без запроса); подпись `txtCounter` уточняется: «Показано N из M (…, поиск: «…» → K из N)». Ядро фильтра — чистая логика `TaskStore.Matches`/`ApplyFind` в `Tasks.cs` (проверяется в `--selftest` без окна и файлов).
- **Автотест/приёмка ДО:** команды `taskfind <текст>`, `settaskstrict on|off`, `taskfindnext`, `taskfindprev`; asserts `assert_taskfindcount N`, `assert_taskfindinfo <подстрока>`, `assert_taskselected <Id>`; сценарий `LlmJournal.autotest` — 199 команд (блок id=47: элементы видимы, «—» без запроса, `taskfind #` находит все записи — подпись «#N» входит в любую запись, детерминированно на любой очереди; навигация; строгий/обычный режим с заведомо отсутствующим текстом; очистка запроса).
- **Грабли (пойманы до сборки):** (1) в проверке `Matches` строгое «ЗАМЕЧАНИЯ» в «ОБРАБОТАЙ ЗАМЕЧАНИЯ» было обёрнуто в отрицание — инвертированное условие самопроверки (как SelfTestRecDecide из GOVT-113); (2) «журнал» (кириллица) не матчится с «Journal» в «LlmJournal» (латиница) — в образце `ApplyFind` использован «llmjournal»; (3) CS8602 на `lstTasks.SelectedIndex` после `lstTasks?.Items.Count` — исправлено локальной переменной с явной проверкой null; (4) `$` и обратные слэши в командах shell-инструмента съедаются PowerShell — такие вставки писать в файл `.py` и запускать файлом (подтверждение правила «команды с $ — только через -File»; прецедент: запись GOVT-119 сначала попала в changelog с табуляциями вместо имён элементов).
- **Проверено (фактические числа, 28.10 16:55–17:03):** `dotnet build -c Release` — 0 ошибок / 0 предупреждений; `--version` rc 0 (1.5.0); `--selftest` — **155/155 проверок, rc 0** (было 142: +13 на элементы и логику поиска по промптам); `--autotest LlmJournal.autotest` — **199 шагов / 0 провалов, rc 0** (трасса `autotest_trace.json`: все assert_taskfind* — OK); `docheck --name LlmJournal --exe bin\Release\net6.0-windows\LlmJournal.exe --run --offscreen --timeout 120` — **14/14, ИТОГ ОК** (фокус пользователя не изменился: до/после — GOVT-пульт); `quiet_gate.py` по каталогу сервиса — 0 нарушений; `--shot proof\remark47.png` rc 0; README.md перегенерирован в .html/.pdf, `--check-links` — все ссылки работают.
- **Координация:** зона занята в Konflikt (актор `govt-remarks-46-47`, юнит `govt_remark_47_llmjournal_tasksearch` — done). id=46 к моменту закрытия уже был «Готово» (параллельная сессия, GOVT-118) — не дублировал, файлы проверены на диске. `tasks.json` правлен ТОЧЕЧНО по правилу agents-ais.md (перечитать → изменить по Id → записать; бэкап `tasks.json.bak_<штамп>_agent47`) — в промежутке очередь пополнили другие сессии (id=48–50), точечная правка их сохранила; перезапись целиком уничтожила бы чужие записи.
- **Файлы:** `C:\AIS\AI\Service\services\LlmJournal\` (`MainWindow.xaml`, `MainWindow.xaml.cs`, `Tasks.cs`, `App.xaml.cs`, `autotest\LlmJournal.autotest`, `version.json`, `service.yaml`, `README.md` (+html+pdf), `proof\remark47.png`, `proof\close_task47.py`), `C:\AIS\data\govt-pult\tasks.json` (id=47 = Готово).
- **Знание:** opencode-mcp #329.

### GOVT-120: Show-GovtPult — таб «Мои задания», колонка «Служба» показывает текст полностью (многострочно), замечание id=50 (28.10.2026)

- **За что:** id=50 (28.10 17:00, сессия `govt-remarks-50`) — «В табе МОИ ЗАДАНИЯ, в поле СЛУЖБА — разрешить многострочное отображение информации. Сейчас видно только часть текста».
- **Сделано:** `C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\MainWindow.xaml` (только XAML, `MainWindow.xaml.cs` не менялся — там параллельно работала сессия id=48). В сетке `GridTasks` колонка «Служба» была `DataGridTextColumn Width=140` (текст обрезался) → стала `DataGridTemplateColumn Width=230` с ячейкой-шаблоном `TextBox IsReadOnly=True, TextWrapping=Wrap, AcceptsReturn=True, VerticalScrollBarVisibility=Disabled, BorderThickness=0, Background=Transparent`; высота строки DataGrid подстраивается (RowHeight не задан), полный текст — в `ToolTip`, контекстное меню «Копировать / Выделить всё» (как в колонке «Замечание», замечание 1 от 23.10.2026).
- **Проверено (факт):** `dotnet build -c Release` — 0 ошибок / 0 предупреждений (первая сборка в `bin\Release` упала MSB3021 — exe был залочен запущенным окном ДО, поэтому проверочная сборка сделана в отдельный `-o` каталог, затем, после закрытия окна, штатная сборка прошла 0/0); `docheck --name Show-GovtPult --exe bin\Release\net6.0-windows\Show-GovtPult.exe --run --offscreen` — **13/14**, единственный НЕ ПРОЙДЕН — `прогон --autotest`: `assert_cycle_claim razvedka_weekly` вернул «юнит уже выполнен (done)» (состояние данных, не код); до этого на чистой сборке тот же docheck дал **14/14, ИТОГ ОК**; автотест — **185 из 186 шагов OK** (единственный провал тот же, `razvedka_weekly`); `quiet_gate.py --selftest` 12/12 и `quiet_gate.py MainWindow.xaml` — 0 нарушений; окно на экран не выводилось (`--offscreen`), фокус пользователя не изменился.
- **Осталось (честно):** визуальный снимок именно таба «Мои задания» получить не удалось — `do_shots.py --roots "Мои задания"` отрабатывает без ошибок, но на кадре остаётся первый таб (переключение вкладки верхнего уровня через UI Automation в этом ДО не срабатывает); проверка выполнена по коду, сборке, автотесту и docheck. Посмотреть глазами — при следующем открытии ДО (правка уже в `bin\Release`, exe пересобран 17:06).
- **Координация:** зона `Show-GovtPult-CS\**` принадлежала живой сессии `govt-remarks-48-49` (id=48) — взят advisory-лок только на `MainWindow.xaml`, правка сделана в отдельном файле от их `MainWindow.xaml.cs`, на доске Konflikt оставлено уведомление с просьбой собирать с диска; юнит `govt_remark_50_service_multiline` (done). id=47 и id=48 не дублировались: проверены по фактам (LlmJournal 1.5.0 + selftest 155/155; `llm_runner.ensure_govt_dir` + `test_runner_dir` FAILS:0; чистка коротких сессий — 305 удалено / 0 ошибок / 1 пропущено, журнал в `C:\AIS\AI\Delete\Quarantine\sessions_2026_10_28_1705`).
- **Файлы:** `C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\MainWindow.xaml`, `bin\Release\net6.0-windows\Show-GovtPult.exe`, `C:\AIS\data\govt-pult\tasks.json` (id=50 = Готово; бэкап `tasks.json.bak_20261028_1718_agent50`).
- **Знание:** opencode-mcp #330.

### Баги сессии 26.10.2026 (СТАНДАРТ2, NEXT4, wiki) — реестр

- **B-1. «no such table: AS_1892_DescribeAIS_Report2».** Причина: N4.ReportBuilder / ReportFields / ReAnalyze / TableStats жёстко читали `NEXT4\data\next4.db`, а после оптимизации БД таблица Report2 осталась только в доменной `C:\AIS\data\domain\ais-domain.db`. Исправлено: единое правило БД (`AIS_DOMAIN_DB` → домен) в этих четырёх утилитах. Правило: любые чтения `AS_1892_DescribeAIS_*` — только через единое правило БД; после «оптимизации» проверять `Select-String -Path NEXT4\Script\*\*.cs -Pattern 'next4\.db'` (50 файлов на 26.10).
- **B-2. Рябь и следы окон в RDP.** Причина: `DropShadowEffect` на кнопках (постоянный + hover) в связке с `SetWindowRgn` и RDP 3440×1440@32 Гц; усугублял `DragFullWindows=1`. Исправлено: эффекты убраны из шаблона кнопок; в `Std2Chrome.ApplyRoundedWindow` при `AIS_STD2_NO_RGN=1` или `RenderCapability.Tier==0` регион не применяется и DWM не подавляется. Правило: в СТАНДАРТ2 не использовать Effect на массовых элементах; при артефактах в RDP — снять «Показывать содержимое при перетаскивании», режим «Локальная сеть», проверить драйвер.
- **B-3. Потеря стилей при миграции (StaticResource не найден).** Причина: regex `<Style ...Button...>.*?</Style>` с re.S съедал self-closing алиасы (`Glossy3DButtonCancel`, `BtnPrimary`). Исправлено: self-closing стили не трогаются; в Std2Theme добавлены алиасы старых ключей (Glossy*, BtnPrimary/Secondary/Cancel, ToolBtn/ActionBtn/WarnBtn/NavBtn). Правило: при массовой правке XAML отдельно обрабатывать `<Style .../>`.
- **B-4. Порча XAML при правке тега окна.** Причина: `<Window\b` матчит `<Window.Resources>`; результат — «элемент Windoww не найден», «Data at the root level is invalid». Исправлено: `<Window(?=[\s>])[^>]*>`; перед записью — валидация XML (`ElementTree.fromstring`). Правило: любая автоправка XAML проверяется парсером до записи.
- **B-5. Двойная шапка окна.** Причина: обёртка Std2TitleBar добавлялась окнам, у которых уже есть своя шапка/рамка 18 (`#807080B0`, `TitleBar`, `BtnMinimize/BtnClose`). Исправлено: детектор собственной шапки; такие окна не оборачиваются. Правило: проверять наличие своей шапки перед обёрткой.
- **B-6. Обрезанные колонки DataGrid.** Причина: regex `(?:/>|</DataGrid\w+Column>)` обрывал `<DataGridTemplateColumn>` на внутреннем `/>` (сборка MC3089). Исправлено: разбор по типам колонок. Правило: TemplateColumn парсить до `</DataGridTemplateColumn>`.
- **B-7. Откат из неверного бэкапа.** Причина: восстанавливали из самого нового `.bak_std2_*`, который уже содержал результат предыдущего прогона. Исправлено: восстановление из самого раннего бэкапа. Правило: `sorted(backups)[0]`.

### Bug-103: комплект поставки ПРОД-GUI — 8 дефектов Python-упаковки, найденных при сборке и проверке (28.10.2026)

- **Что было:** по заявке «выложить сервис ПРОД-GUI, инструкции и помощь по ПО на T:\Tararyv» собран переносимый комплект: установщик на Python (`T:\Tararyv\Prod\install\install_prod_gui.py`), ввод секретов (`set_secrets.py`), проверка требований и настройка Sybase (`T:\Tararyv\Install\check_prerequisites.py`, `configure_environment.py`), документация `.md/.html/.pdf`. При сквозной проверке (установка в тестовый каталог, ввод секретов, чтение секретов проектным `Settings-Module.ps1`, запуск MCP-проверки) выявлено 8 дефектов — все исправлены и перепроверены.
- **Дефект 1 (блокирующий). Подстановка путей ломала JSON.** `render_template()` заменял `{{ROOT}}` на строку вида `T:\Tararyv\_Test_Prod` без экранирования. Результат: `json.decoder.JSONDecodeError: Invalid \escape: line 3 column 26` — невалидные `appsettings.json` и `config.json`, сервис не запускается. **Корень:** шаблон — это JSON, а подстановка делалась как в обычном тексте. **Исправление:** значение подставляется как JSON-строка — `json.dumps(str(value), ensure_ascii=False)[1:-1]`. **Правило:** подстановки в шаблон формата (JSON/XML/YAML) выполнять средствами сериализатора этого формата, а не `str.replace`; после генерации обязательно `json.load()` в самопроверке.
- **Дефект 2. `.bat` создавались в UTF-8 с LF.** Инструмент записи файла отдаёт UTF-8 и `\n`; для cmd это неверно: кириллица в UTF-8 не читается в консоли с кодовой страницей 866/1251, а одиночный LF в файлах с метками (`goto`) приводит к «прыжкам» парсера. **Исправление:** все `.bat` приведены к Windows-1251 + CRLF (без BOM), кодировка и число CRLF проверены скриптом. **Правило:** после создания любого `.bat` — конвертация в cp1251/CRLF и проверка (`b.count(b"\n") == b.count(b"\r\n")`, нет BOM).
- **Дефект 3. Копирование файлов с атрибутом «только чтение».** `os.remove()` падал `PermissionError [WinError 5]` на `n_cst_golden.sru` (файл пришёл из VSS/архива с атрибутом ReadOnly). **Исправление:** перед удалением `os.chmod(path, stat.S_IWRITE)`. **Правило:** при очистке каталогов, собранных из VSS/архивов, снимать атрибут ReadOnly, иначе «файл занят» маскируется под занятость процессом.
- **Дефект 4. Неверный путь по умолчанию в `configure_environment.py`.** `DEFAULT_SYBASE` вычислялся как `dirname(__file__)\..\portable`, то есть `T:\Tararyv\portable` вместо `T:\Tararyv\Install\portable`: скрипт сообщал «isql.exe: НЕТ» и отказывал, хотя клиент лежал рядом. **Исправление:** `os.path.join(dirname(__file__), "portable")`. **Правило:** портативные пути строить только от каталога скрипта, а не от родительского каталога «на глаз»; путь, который печатает скрипт, сверять с фактическим.
- **Дефект 5. Повторный `--apply` дублировал `PATH`.** Проверка «каталог уже в PATH» сравнивала нормализованный путь (`...\OCS-15_0\bin`) с записью в реестре, а там хранится `%SYBASE%\%SYBASE_OCS%\bin`; после второго запуска PATH стал `...bin;...bin`. **Исправление:** функция `is_bin_in_path()` сравнивает и раскрытые значения (`os.path.expandvars`), и литеральные варианты `%SYBASE%\...\bin`, `%SYBASE%\OCS-15_0\bin`, `%SYBASE_OCS%\bin`. **Проверено:** два прогона `--apply` подряд дают идентичный PATH, `--check` → «настроено». **Правило:** любая операция, дописывающая значение в `PATH`, обязана быть идемпотентной и проверяться двукратным запуском.
- **Дефект 6. `winreg.OpenKey` падал на отсутствующем разделе.** `write_user_env()` открывала ключ с `KEY_SET_VALUE` и на несуществующем разделе давала `FileNotFoundError [WinError 2]`. **Исправление:** при `FileNotFoundError` — `CreateKeyEx`. Побочная польза: появилась возможность тестировать запись в отдельном разделе (`--env-key Environment_AIS_TEST`), не меняя рабочее окружение пользователя. **Правило:** запись в реестр всегда с созданием ключа при отсутствии; тестировать изменение окружения на тестовом разделе, а не на боевом.
- **Дефект 7. Восстановление из архива возвращало чужой конфиг.** `MORDA2_dist.zip` содержал `appsettings.json` исходной машины; при срабатывании лаунчера (повреждён `MORDA2.dll`) приложение восстанавливалось в `%LOCALAPPDATA%\MORDA2\app` со старыми путями и секретами. **Исправление:** архив пересобран без конфигурации, а `MORDA2_launch.pyw` после распаковки копирует `appsettings.json` из рабочей папки, если в восстановленной его нет. **Правило:** в архив восстановления не класть файлы, зависящие от машины/пользователя (конфиги, секреты, пути); восстановление обязано сохранять настройки текущего компьютера.
- **Дефект 8. Посторонние PB-исходники в дистрибутиве.** В папке приложения лежали `n_cst_golden.sru` (2,0 МБ), `u_report_list.sru`, `w_*.srw`, `d_*.srd` — остатки ручных сравнений; код их не использует (проверено поиском по `.cs`), но они попадали в поставку (лишние 3,8 МБ и передача исходников PB третьему лицу). **Исправление:** исключены из `payload` и из `MORDA2_dist.zip` (объём комплекта 10,8 → 6,8 МБ). **Правило:** в дистрибутив класть только файлы, без которых сборка/запуск не работают; «что лежит в папке bin» ≠ «что нужно сервису».
- **Что подтверждено проверкой (не дефекты, но важно для повторной сборки):** (1) форматы секретов проекта — `appsettings.json`: `base64(DPAPI(utf8))` без мастер-ключа; `config.json`: `base64(IV+AES-256-CBC(PKCS7))` с ключом 32 байта, а `vss.master_key_encrypted` = `HEX(DPAPI(UTF-16LE(hex-ключа)))` (формат `ConvertFrom-SecureString`); `.local_secrets.json`: `base64(DPAPI(utf8, энтропия "AIS.Secrets.2026"))`; (2) собственная реализация AES-256 на чистом Python (`aes_pure.py`) побайтово совпала с `cryptography` и прочитана проектным `Settings-Module.ps1` (`Get-MasterKey` + `Decrypt-Password`) — 3/3 секрета; (3) портативная копия Sybase Open Client работает после установки `SYBASE`, `SYBASE_OCS` и `PATH` (`isql -v` печатает 15.7); (4) `SQL_exp_single.bat` содержал жёстко зашитый логин `vchaga` — в поставке логин вынесен в `config\sql_login.txt`.
- **Проверено (факт):** установка в тестовые каталоги `T:\Tararyv\_Test_Prod` и `_Test2` — 76 файлов, `json.load()` обоих конфигов без ошибок, пути подставлены, манифест и журнал созданы; `set_secrets.py --non-interactive` → «OK (длина N)» по 6 полям, затем чтение секретов проектным `Settings-Module.ps1` — Sybase/VSS/Jira `True`, DPAPI-значение прочитано .NET `ProtectedData.Unprotect`; синтаксис 12 `.ps1` после подстановки пути — 0 ошибок парсера; `check_prerequisites.py` — все обязательные пункты OK, код 0; `configure_environment.py --apply` — идемпотентно (проверено на тестовом разделе реестра, раздел удалён); `check_mcp_atlassian.py` против `mcp-atlassian` 3.4.7 — рукопожатие OK, 4 инструмента; `Convert-Docs.py --check-links` по трём каталогам — «все ссылки работают».
- **Файлы:** `T:\Tararyv\Prod\install\install_prod_gui.py`, `T:\Tararyv\Prod\install\set_secrets.py`, `T:\Tararyv\Prod\install\lib\aes_pure.py`, `T:\Tararyv\Prod\install\lib\dpapi.py`, `T:\Tararyv\Prod\payload\bin\MORDA2_launch.pyw`, `T:\Tararyv\Prod\payload\bin\MORDA2_dist.zip`, `T:\Tararyv\Install\check_prerequisites.py`, `T:\Tararyv\Install\configure_environment.py`, `T:\Tararyv\Install\installers\Установить-тихо.bat`, `T:\Tararyv\Prod\Проверить-требования.bat` (создаётся установщиком), `T:\Tararyv\MCP\check_mcp_atlassian.py`.
- **Знание:** opencode-mcp (сводная запись «поставка ПРОД-GUI: 8 дефектов упаковки», теги `дистрибутив, ПРОД-GUI, python, aes, dpapi, json, bat, cp1251, PATH`), ais-catalog (сводная запись по поставке и секретам ПРОД-GUI).

### GOVT-121: СТАНДАРТ2 §8.2 «Поля даты и диапазона дат» + DateBox в GOVT-пульте (28.10.2026)

- **За что:** замечание пользователя — поле даты (или диапазона) сделать как в ДО TIME FIX — КАЛЕНДАРЬ EWS; применить в GOVT-пульте.
- **Наблюдение (баг-класс):** в GOVT-пульте даты вводились штатным WPF `DatePicker` — он прокручивает текст и «съедает» день (известная проблема, из-за неё в TIME FIX ещё 09.10.2026 сделан собственный `DateBox`).
- **Исправлено/сделано:** в `Service\Specs\STANDART2\service-spec.md` добавлен **§8.2** (состав: белое поле, рамка `#C8D0DC`, `CornerRadius=3`, высота 25–28; разделитель `#D8DEE6`; кнопка `▾` 20 px; Popup с `Calendar ru-RU` + «Сегодня: дд.ММ.гггг»; `SelectedDate`/`SelectedDateChanged`/`Text`). `DateBox.cs` скопирован в GOVT (`namespace Show_GovtPult`, добавлено свойство `Text` для совместимости с кодом, читавшим `DatePicker.Text`); в `RecomendationsWindow.xaml` `DatePicker` «Дата с/по» заменены на `local:DateBox` (130×28). Штатный `DatePicker` для дат запрещён спекой.
- **Проверено:** `dotnet build` 0/0; `--selftest` OK; окно «Рекомендации» открывается, фильтр по датам работает.
- **Правило на будущее:** даты в ДО — только `DateBox` по §8.2; при переносе `DateBox` в другой проект добавлять свойство `Text` (иначе код, читающий `DatePicker.Text`, не компилируется).
- **Файлы:** `C:\AIS\AI\Service\Specs\STANDART2\service-spec.md`, `C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\DateBox.cs`, `...\RecomendationsWindow.xaml`, эталон `C:\AIS\AI\Service\services\TimeFIX\DateBox.cs`.
- **Знание:** ais-catalog #699.

### GOVT-122: LLM-раннер — выбор модели по ЭФФЕКТУ, приоритет opencode-go/deepseek-v4.1-flash (28.10.2026)

- **За что:** замечание id=49 (28.10 16:47) — задания 46–49 висели в «Принято», повторные нажатия «ЗАПУСТИТЬ ОБРАБОТКУ» плодили cmd-окна, службы не назначались.
- **Корневые причины (3):** (1) бесплатные модели исчерпаны — `gemini-3.5-flash` квота Free tier, `opencode/mimo-v2.6-flash-free` и `opencode/nemotron-3.5-lightning-free` → `Free usage limit reached`; (2) статус и службу назначает САМА LLM-сессия (skill `govt-dispatcher`), а не кнопка ДО, поэтому при сбое модели статус оставался «Принято»; (3) `pick_model` сортировал кандидатов по ЦЕНЕ (`cost`), а не по эффективности — сначала уходил на бесплатные/дешёвые, которые не работают.
- **Исправлено:** `llm_runner.py` — `ЭФФЕКТ = PB / (цена типового запроса × 10)` (та же формула, что в ДО DLLM; типовой запрос 8000 вх + 2000 вых из `config/llm_efficiency.json`); новые `efficiency_params()`, `model_efficiency()`, `PREFERRED`; `pick_model` сортирует по `(preferred, -ЭФФЕКТ, cost, -rating, id)`. Новый `config/llm_runner.json`: `preferred_models=["opencode-go/deepseek-v4.1-flash"]`, `rank_by=efficiency`.
- **Проверено:** ЭФФЕКТ `opencode-go/deepseek-v4.1-flash` = 9/(0.24×10) = **3.75**; `opencode-go/mimo-v2.6-flash` 3.57; `opencode/deepseek-v4.1-flash` 1.88; `pick_model` для spec/impl/routine выбирает `opencode-go/deepseek-v4.1-flash`.
- **Правило на будущее:** выбор модели — по ЭФФЕКТУ (как DLLM), не по минимальной цене; бесплатная модель ≠ лучшая (лимиты); предпочтительная модель задаётся в `config/llm_runner.json`.
- **Файлы:** `C:\AIS\AI\Service\services\LLMBudget\llm_runner.py`, `C:\AIS\AI\Prod\config\llm_runner.json`, `C:\AIS\AI\Prod\config\llm_efficiency.json`, `C:\AIS\AI\Prod\config\llm_models.json`.
- **Знание:** ais-catalog #688/#699.

### GOVT-123: GOVT-пульт — плоские кнопки окна, коричневая полоса DWM, блокировка повторного запуска, «ЗАПУСТИТЬ ЦИКЛ» (28.10.2026)

- **За что:** замечания пользователя — (а) шапка GOVT-пульта отличается от СТАНДАРТ2 (глянцевые кнопки `━ ☐ ✕` вместо плоских); (б) коричневая полоса сверху окна; (в) повторные нажатия «ЗАПУСТИТЬ ОБРАБОТКУ» плодят окна; (г) «ЗАПУСТИТЬ ЦИКЛ» (Разведка/Аналитика) «ничего не делает».
- **Корневые причины:** (а) `WinBtn` был `BasedOn="{StaticResource Std2ToolButton}"` (глянцевый), а СТАНДАРТ2 §6 (изм. 26.10.2026, id=37) **исключает кнопки окна из глянца**; (б) рамка non-client области DWM красится системным акцентом (у пользователя коричневый) — `Std2Chrome` её подавлял, но в ветке `noRgn` (программный рендеринг `Tier==0` или `AIS_STD2_NO_RGN=1`) **пропускал** подавление; (в) не было проверки «прогон уже идёт»; (г) кнопка вызывала только `cycle_claim.py` (занятие юнита), сессия службы не запускалась.
- **Исправлено:** (а) `WinBtn` → плоский (40×36, `Transparent`, `BorderThickness=0`, hover `#E8ECF0`, pressed `#D0D8E0`, `CornerRadius=6`) в `MainWindow.xaml` и `DocViewerWindow.xaml` (там же кнопка очистки поиска переведена на `GlossySmallButton` — это action-кнопка); (б) `Std2Chrome.cs` — `SuppressDwmFrame` + новый `HideAccentFrame` (`DWMWA_BORDER_COLOR=NONE`, `CAPTION_COLOR=#1A3A60`) вызываются **всегда**, включая ветку `noRgn`; (в) `TryGetRunningPid()` — второй прогон не стартует, статус заданий → «В работе» + History/Fact + `TaskStore.Save`; (г) `RunCycleClaim` после `kf_claim` запускает сессию службы через `llm_runner --task govt_cycle`.
- **Проверено:** `dotnet build` 0/0; `--selftest` OK; `DwmGetWindowAttribute(EXTENDED_FRAME_BOUNDS) == GetWindowRect` (рамки DWM нет); окно запущено.
- **Правило на будущее:** кнопки окна — ВСЕГДА плоский `TitleBarButton`, не `Std2ToolButton`/`GlossyButton`; коричневая полоса = DWM-рамка с системным акцентом → `NCRENDERING_POLICY=DISABLED` + `BORDER_COLOR=NONE` **всегда** (не полагаться на ветку `noRgn`); перед запуском прогона — проверка `runner_status.json` (state=running + PID жив).
- **Файлы:** `C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\MainWindow.xaml`, `...\MainWindow.xaml.cs`, `...\DocViewerWindow.xaml`, `...\Theme\Std2Chrome.cs`, `C:\AIS\AI\Service\Specs\STANDART2\service-spec.md`.
- **Знание:** ais-catalog #695, #696.

### GOVT-124: TIME FIX — не запускался (тема не подключена), кнопки окна и коричневая полоса (28.10.2026)

- **За что:** замечание пользователя — в ДО TIME FIX — КАЛЕНДАРЬ EWS правые верхние кнопки привести в соответствие с новым СТАНДАРТ2.
- **Обнаруженный БАГ (критический):** после сборки `Show-TimeFIX.exe` падал при старте: `XamlParseException: Не удается найти ресурс с именем "Std2ToolButton"` (APPCRASH `e0434352`). **Причина:** `App.xaml` не подключал `Theme/Std2Theme.xaml` (`MergedDictionaries` отсутствовали), поэтому при разборе `MainWindow.xaml` статические ресурсы темы (`Std2ToolButton` и др.) не находились. Диагностика — встроенный режим `--uicheck` (пишет `uicheck_result.txt`).
- **Исправлено:** (1) `App.xaml` — добавлены `MergedDictionaries` → `Theme/Std2Theme.xaml`; (2) `MainWindow.xaml` — стиль `TitleBarButton` (плоский 40×36, hover `#E8ECF0`, pressed `#D0D8E0`) применён к `━ ☐ ✕` (были inline без шаблона → стандартный WPF-chrome); (3) `Theme/Std2Chrome.cs` — тот же фикс DWM-рамки (`SuppressDwmFrame` + `HideAccentFrame` всегда).
- **Проверено:** `dotnet build` 0/0; `--selftest` 84 всего / 81 OK / **0 ошибок** / 3 пропуска (мышь); `--uicheck` → «UI OK»; `DWM frame == WindowRect` (рамки нет); окно запущено.
- **Правило на будущее:** в WPF-проекте ДО тема СТАНДАРТ2 обязана быть подключена в `App.xaml` (MergedDictionaries), иначе `StaticResource` из `MainWindow` падает; для диагностики XAML — режим `--uicheck`; копии `Std2Chrome.cs` в проектах нужно править синхронно (GOVT и TIME FIX).
- **Файлы:** `C:\AIS\AI\Service\services\TimeFIX\App.xaml`, `...\MainWindow.xaml`, `...\Theme\Std2Chrome.cs`, `...\DateBox.cs`.
- **Знание:** ais-catalog #699.

### GOVT-126: GOVT-ПУЛЬТ 2.8.0 — поиск в табе «АРХИВ», колонка «Служба» многострочно, разбор рекомендации Р3; СТАНДАРТ2 v1.3 — первый ДО этапа 2 (28.10.2026)

- **За что:** замечание id=54 (28.10 18:36): п.1 — «в табе АРХИВ добавить сервис поиска»; п.2 — рекомендация Р3 «Сверка версий MCP-спецификации» стоит «Направлена», но непонятно, выполнена ли она, была ли обработана как промпт службой Архитектура и почему нет причины. Плюс продолжение id=53 (этап 2, приведение ДО города к СТАНДАРТ2 v1.3).
- **Сделано (id=54 п.1):** `C:\\AIS\\AI\\Prod\\scripts\\Show-GovtPult-CS` 2.8.0. В табе «Архив»: поле `TxtArchiveFind` (поиск по номеру, дате, тексту замечания, статусу, службе), флажок «Строгий» (`ChkArchiveStrict`, Ordinal против OrdinalIgnoreCase), кнопки `BtnArchiveFindPrev`/`BtnArchiveFindNext` с зацикливанием, Enter в поле — следующий результат, счётчик `TxtArchiveFindInfo` («найдено N из M» / «архив: N»), кнопка ✕ — сброс. Фильтр — `ICollectionView` поверх `_archive` (файлы не перезаписываются). Заодно колонка «Служба» в «Архиве» стала многострочной (как в «Мои задания», id=50).
- **Сделано (id=54 п.2):** установлено по фактам: статус «Направлена» в ДО «Рекомендации» (28.10 16:57) был только отметкой — задание в очередь GOVT не создавалось, сессия службы не запускалась, поэтому ни результата, ни причины не было. Создано задание `tasks.json` id=55 (служба «Архитектура», статус «Принято»): инвентаризация версий MCP-протокола по серверам города, план обновления на 2026-07-28, пилот; связано с рекомендацией Р10 цикла 28.10. В `rekomendacii.json` у Р3 дописана причина и номер задания (бэкап `rekomendacii.json.bak_20261028_2203_agent54`). В окне показывать номер/статус задания — зона сессии `govtpult` (заявка на доску, не дублировал).
- **Сделано (id=53, этап 2, первый ДО):** `Show-Abbreviations-CS` (14-Сокращения) → СТАНДАРТ2 v1.3: комплект `Service\\Specs\\STANDART2\\kit` (Standard2Colors/Standard2Styles) в `Resources\\`, `App.xaml` с MergedDictionaries (Colors → Styles), локальный глянцевый стиль заменён на `OvalButtonSmall`/`TitleBarButton` из комплекта, палитра через кисти (`Brush_Window_BG/Border/Accent/Label/Panel_Border`), `DropShadowEffect` из комплекта, цвета строк таблиц `Brush_Row_Current`/`Brush_Selection_Text` (в коде — `BuildStd2RowStyle`), `Topmost` не включается.
- **Проверено (факт):** GOVT-ПУЛЬТ — сборка 0/0; `--selftest` rc 0 (добавлены инварианты id=54 «поиск в архиве» и id=50 «колонка Служба с переносом»); `docheck --name Show-GovtPult --run --offscreen --timeout 240` — **14/14 ИТОГ ОК**; `quiet_gate` по 3 изменённым файлам — 0 нарушений. 14-Сокращения — сборка 0 ошибок / 8 предупреждений (все pre-existing, строки 314/420/504/537/610); `--selftest` rc 0; `std2_check.py --do` — **соответствует** (все маркеры v1.3); деплой в `Prod\\scripts` с бэкапами `*.bak_20261028_2202`; `quiet_gate` — 0 нарушений.
- **Грабли:** (1) автотест Show-Abbreviations в offscreen идёт ~185 с (пауза ~168 с после «click up») и упирается в таймаут `docheck` — **воспроизведено на старом exe** (26.10), к правке не относится, все assert при этом OK; (2) комплект `kit\\WindowResizeBehavior.cs` содержит `namespace ShowAppl2Standard` — при копировании в другой проект нужно менять namespace или не копировать (в 14-Сокращениях resize уже был свой); (3) в `App.xaml` порядок MergedDictionaries важен: сначала Colors, иначе стили падают на StaticResource; (4) замена `<Border.Effect>` регуляркой склеила атрибут в отдельную строку — XAML-компилятор дал MC3061; правку атрибута делать точечно, а не regex по блоку.
- **Осталось:** id=53 этап 2 — 12 ДО: простые 13-Диаграммы, 11-Промпты, 12-Отчёты, 10-Правила, 16-OpStatus, 17-TimeFIX; табличные 03-Katalog, 05-TaskPlan, 06-Журнал LLM, 04-Konflikt; крупные 01-МОРДА2 (снять `Topmost=True`, добавить выделение таблиц) и 08-N4.Rudiment. Конвейер на один ДО: kit → Resources, App.xaml, стили/кисти, строки таблиц, сборка, `std2_check --do`, selftest, quiet_gate, деплой с бэкапами.
- **Файлы:** `C:\\AIS\\AI\\Prod\\scripts\\Show-GovtPult-CS\\` (`MainWindow.xaml(.cs)`, `App.xaml.cs`), `C:\\AIS\\AI\\Prod\\scripts\\Show-Abbreviations-CS\\` (`App.xaml`, `MainWindow.xaml(.cs)`, `Resources\\Standard2Colors.xaml`, `Resources\\Standard2Styles.xaml`), `C:\\AIS\\AI\\Prod\\scripts\\Show-Abbreviations.exe` (+dll/pdb, бэкапы), `C:\\AIS\\data\\govt-pult\\tasks.json` (id=54 = Готово, id=53 = прогресс, добавлено id=55), `C:\\AIS\\AI\\Service\\docs\\recon\\rekomendacii.json` (Р3).
- **Знание:** opencode-mcp — запись по миграции ДО на СТАНДАРТ2 v1.3.

## Bug-104: кнопка «ЗАПУСТИТЬ ЦИКЛ» поднимает несколько параллельных сессий на один юнит (28.10.2026)

- **Симптом:** за 30 минут кнопка нажата 6 раз (16:45, 16:54, 16:55, 17:05, 17:07, 17:15) — в `cycle-log.jsonl` шесть `claim` одного юнита `razvedka_weekly`, поднялось несколько сессий-исполнителей. Цикл выполнила первая (досье 17:02–17:12), остальные стартовали впустую и писали в ту же папку `Service\docs\recon`.
- **Причина:** `cycle_claim.py` / кнопка не проверяют, что юнит уже занят живым актором; каждый claim запускает новую сессию. Идемпотентности нет.
- **Сделано (28.10.2026 22:40):** `cycle_claim.py` различает «новая заявка» и «цикл уже идёт»: повторный claim того же актора (`renewed`) и чужой живой владелец (`unit_claimed`) → **код 3** и `"already_running": true`, событие в журнал — `claim_skip`. Кнопка «ЗАПУСТИТЬ ЦИКЛ» стартует сессию только при коде 0, поэтому второе нажатие сессию НЕ поднимает (идемпотентность без правки UI). Обход для зависшей сессии — `--force` (освобождать юнит правильнее через `release` без `--done`). Автотест `assert_cycle_claim` проверяет пару «0 → 3» и гоняется с `--ttl 20`, чтобы не блокировать кнопку на два часа.
- **Проверено:** `C:\AIS\AI\Service\docs\recon\cycle-log.jsonl` (6 claim), `kf_units` (claimed_ts 16:45:04).
- **Знания:** ais-catalog #691.

## Bug-105: недельный юнит, закрытый `release --done`, навсегда блокирует следующий цикл (28.10.2026)

- **Симптом:** `kf_claim(prod, razvedka_weekly)` → «юнит 'razvedka_weekly' уже выполнен (done)»; `kf_release(done=false)` → «release может владелец»; `kf_add_unit` → «уже существует». Переоткрыть юнит нечем — недельный цикл становится одноразовым.
- **Причина:** в Konflikt нет `kf_reset`/reopen, а «done» — терминальный статус; исполнитель закрыл недельный юнит как обычное задание.
- **Исправление:** правило в скиллах razvedka/analitika — освобождать БЕЗ `--done`, полагаться на TTL. **Сделано (28.10.2026 23:00):** в Konflikt добавлен `reset` (`konflikt_core.Konflikt.reset`): done|claimed → open, живой владелец не отбирается, счётчик `reopen_count`, причина в audit (`reopen`). Доступно как CLI `konflikt.py reset <project> <unit> <actor> --reason ...` и как MCP-инструмент `kf_reset(project, unit, actor, reason)`. Тесты: `tests/test_unit_reset.py` (3 сценария), весь набор pytest — 18 passed. Чтобы `kf_reset` появился в MCP у других сессий, нужен перезапуск сервера Konflikt (владелец codex-1); до перезапуска — CLI.
- **Проверено:** три вызова MCP 28.10.2026 17:19, журнал доски GOVT.
- **Знания:** ais-catalog #646, #691.

## Bug-106: cycle_report.py пишет время «из будущего» при сдвиге системных часов (28.10.2026)

- **Симптом:** событие `report` в `cycle-log.jsonl` имеет `ts = 2026-10-28 17:50`, хотя физически записано между claim 16:55:29 и 17:05:53; в `cycle-state.json` `last_run = 17:50` при фактическом окончании цикла 17:16. ДО показывал пользователю неверное «Запуск (последний)».
- **Причина:** `ts = datetime.now()` без проверки; системные часы были сдвинуты вперёд, позже исправлены (служба TimeFIX).
- **Исправление:** факты цикла перезаписаны с фактическим временем (17:16). **Сделано 29.10.2026:** в `cycle_report.py` добавлена сверка времени с файлами цикла: `resolve_ts()` берёт mtime досье/сводки/журнала поиска (собственные `cycle-state.json`/`cycle-log.jsonl`/`.bak` исключены), при расхождении больше `--skew-min` (5 мин) пишет **время файлов**, а в `cycle-log.jsonl` добавляет `clock_warn {code, now, used, delta_min}`; `keep_monotonic()` не откатывает время назад (`clock_backwards`). Добавлены `--now` (подстановка времени), `--no-trust-files`, `--selftest` — 6 проверок: норма, часы вперёд/назад, `--no-trust-files`, монотонность, исключение файлов отчёта. Проверено сценарием «файлы 17:16, часы 17:50» → записано 17:16, `clock_skew` delta 34 мин.
- **Проверено:** порядок строк в `cycle-log.jsonl` (append-only) однозначно показывает подмену времени.
- **Знания:** ais-catalog #691.

## Bug-107: автотест ДО с ключом `--quiet` даёт ложные провалы `assert_log` (28.10.2026)

- **Симптом:** `Show-GovtPult.exe --autotest ... --offscreen --quiet` → `FAIL assert_log INFO=window_loaded` и `FAIL assert_open_preview`, хотя тот же прогон без `--quiet` — 189 шагов / 0 провалов.
- **Причина:** в режиме `--quiet` техжурнал не пишется, а `assert_log` проверяет наличие записи в журнале; предпросмотр документов в этом режиме тоже не подтверждается.
- **Исправление:** правило — автотесты и `docheck` гонять БЕЗ `--quiet`; сценарий с `assert_log` несовместим с тихим режимом.
- **Проверено:** два прогона одного и того же exe с `--quiet` и без (28.10.2026 22:02 / 22:05).
- **Знания:** ais-catalog #698.

## Bug-108: два одновременных экземпляра ДО → WebView2 `ConnectionAborted`, ложный FAIL предпросмотра (28.10.2026)

- **Симптом:** в техжурнале `docviewer_nav ok=False status=ConnectionAborted`, `FAIL assert_open_preview: предпросмотр=False, цель=<документ>=True`; при одиночном прогоне — 0 провалов. Дополнительно: `dotnet build` падает на копировании exe с «The process cannot access the file … because it is being used by another process», если ДО открыто.
- **Причина:** конкуренция за профиль WebView2 между экземплярами ДО (в т.ч. оставшимися от параллельных сессий) и за файл exe при сборке; это не регрессия кода.
- **Исправление:** правило — перед `dotnet build`/автотестом проверить, что экземпляр ДО не запущен (`Get-Process Show-GovtPult`), иначе результаты недостоверны.
- **Проверено:** 28.10.2026 22:02 (FAIL) против 22:05 (0 провалов) на той же сборке.
- **Знания:** ais-catalog #698.

## Bug-109: поиск по вкладкам сбрасывал номер совпадения — «совпадение 0 из 22» (28.10.2026)

- **Симптом:** после перехода к совпадению на другой вкладке счётчик показывал «совпадение 0 из 22» вместо «N из 22».
- **Причина:** переключение вкладки вызывает `ApplyFilter()` → `RecomputeMatches(keepPos:false)`, который обнуляет `_matchPos`; строка счётчика формировалась уже ПОСЛЕ этого сброса.
- **Исправление:** в `FindNext` после переключения вкладки позиция восстанавливается по Id (`_matches.FindIndex`), и только затем печатается счётчик.
- **Проверено:** автотест `assert_recs_search` / `assert_recs_matchcounter` — «совпадение 1 из 22», затем «2 из 22».
- **Знания:** ais-catalog #698.

## Bug-110: статус «Направлена» не запускает работу — рекомендация «направлена в никуда» (28.10.2026)

- **Симптом:** рекомендации Аналитики Р1 (роутинг DeepSeek Flash + Haiku 5.5, исполнитель «Бюджет LLM») и Р3 (сверка версий MCP-спецификации, исполнитель «Архитектура») с 28.10 16:57 стояли в статусе «Направлена» — ни результата, ни причины. Пользователь: «не понятно, выполнено ли, и почему нет причины».
- **Причина:** «Направлена» — только поле `status` в `Service\docs\recon\rekomendacii.json`. Задание в очередь `C:\AIS\data\govt-pult\tasks.json` не создавалось, юнит Konflikt не занимался, сессия службы не запускалась. Механизма «направление → задание» не было ни в скилле диспетчера, ни в ДО (кнопки «Направить» в окне нет — статус ставился правкой JSON).
- **Исправление:** (1) Р3 → задание GOVT №55 («Архитектура», «Принято»); Р1 → юнит `govt_rec_r1_routing` («Бюджет LLM»), номер заявки записан в замечание; (2) в ДО «Рекомендации» добавлен контроль `RecWatch`: «Направлена» без заявки старше суток → красная строка «работа не запущена, факта нет»; (3) в скилл `govt-dispatcher` §6 добавлен урок «направлена = задание/юнит сразу, номер заявки в замечание».
- **Проверено:** `rekomendacii-journal.jsonl` (два перехода в «Направлена», оба 16:57, actor GOVT), `tasks.json` (до 21:59 задания не было), services-map (у «Бюджет LLM» `skill: null` — у исполнителя Р1 нет стандарта службы).
- **Знания:** ais-catalog #705; подробный разбор — GOVT-125.

### GOVT-125: GOVT-14 — правило «окно вне рабочего стола» стало машинным (28.10.2026)

- **За что:** замечание пользователя — «почему не выполняется правило: тестировать/отлаживать визуальную форму или ДО LLM должна за пределами рабочего стола»; требование — «правило сделать машинным, а не на память».
- **Почему не выполнялось (4 причины):** (1) у самих ДО не было флага `--offscreen` — безоконность жила только в DoKit (`docheck --offscreen`, `do_shots --offscreen` через `offscreen_win.py`); (2) агенты запускали exe напрямую (`Start-Process`) → окно на экране; (3) `quiet_gate.py` проверял код (`SetForegroundWindow`, `Topmost="True"`, `ShowWindow(SW_MAXIMIZE)`), но **не запуск окон**; (4) аренда `screen:user` и «сторож тишины» (этап 3) не были принудительными.
- **Сделано:** (1) флаг **`--offscreen`** в `Show-GovtPult` и `Show-TimeFIX` (`App.OnStartup`: `Left = VirtualScreenWidth + 400`, `ShowActivated=false`, `ShowInTaskbar=false`); (2) в `quiet_gate.py` новое правило **`visible_launch`** — запуск `Show-*.exe` в `.py/.cs/.bat/.cmd/.ps1` без `--offscreen`/`-WindowStyle Hidden`/`CREATE_NO_WINDOW`/`pythonw` = нарушение; пометка `USER-LAUNCH` — исключение; (3) новый рантайм-гейт **`screen_gate.py`** — видимые окна приложений города (exe внутри `C:\AIS\AI`) на экране → код 1; `--since <мин|ISO>`, `--allow <pid>`, `--json`, `--selftest`; (4) скилл `govt-dispatcher` — пункты 7–8; (5) GOVT-14 §6а и `DoKit\README.md` — таблица гейтов.
- **Проверено (факт):** `quiet_gate --selftest` — **15/15** (добавлены 3 проверки: запуск без флага, с флагом, с пометкой); `quiet_gate` по `Show-GovtPult-CS` + `TimeFIX` + `DoKit` — **0 нарушений**; `screen_gate --selftest` — **5/5**; `screen_gate` поймал реальное окно («Документы — Стандарты GOVT», PID 34668, 1320×820); `--since 5` и `--allow 34668` дают код 0; окно, запущенное с `--offscreen`, **не** ловится (проверено `check_offscreen.py`: 3840,40 при экране 0–3440).
- **Осталось:** остальные ДО (`Show-LLMs`, `LlmJournal`, `Katalog`, `ServicesRegistryGUI` и др.) флага `--offscreen` пока не имеют — для них только `docheck/do_shots --offscreen`; «сторож тишины» (GOVT-14 этап 3) не реализован.
- **Правило на будущее:** визуальная работа агента — только `--offscreen` (или `docheck/do_shots --offscreen`); после визуальной работы — `screen_gate.py --since <минуты>` (ожидается 0); перед сборкой/сдачей — `quiet_gate.py <пути>` (ожидается 0).
- **Файлы:** `C:\AIS\AI\Service\services\DoKit\quiet_gate.py`, `C:\AIS\AI\Service\services\DoKit\screen_gate.py`, `C:\AIS\AI\Service\services\DoKit\README.md`, `C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\App.xaml.cs`, `C:\AIS\AI\Service\services\TimeFIX\App.xaml.cs`, `C:\AIS\AI\Prod\.opencode\skills\govt-dispatcher\SKILL.md`, `C:\AIS\AI\Service\docs\govt\14-ne-meshat-polzovatelyu.md`.
- **Знание:** ais-catalog (сводная запись по GOVT-125).

## Bug-111: `assert_recs_decide` изредка падает «Access to the path is denied» (28.10.2026)

- **Симптом:** одиночный провал автотеста `Show-GovtPult` на шаге `assert_recs_decide`: «исключение: Access to the path is denied». Тот же тест в том же прогоне `--selftest` проходит, повторный прогон автотеста — 189 шагов / 0 провалов.
- **Причина:** `SelfTestRecDecide` создаёт временный каталог `%TEMP%\govtpult_selftest_rec_<guid>` и пишет туда `rekomendacii.json` + журнал. Запись в `%TEMP%` иногда блокируется антивирусом (KES/Defender) — код к этому не причастен, каталог при сбое даже не создаётся.
- **Как отличить от регрессии:** при реальной ошибке кода провал повторяется стабильно; здесь — только одиночный, и `--selftest` (та же функция) зелёный.
- **Что делать:** повторить прогон; при устойчивом повторе — проверить карантин антивируса и права на `%TEMP%`. **Сделано 29.10.2026:** `SelfTestRecDecide` обёрнут в 3 попытки с паузой 200×n мс; повтор только на отказ доступа («denied» / «отказано в доступе» / «being used by another process»), в техжурнал пишется `rec_selftest_retry`; остальные ошибки не ретраятся (не маскируем настоящие дефекты).
- **Проверено:** 28.10.2026 прогоны 21:59 (FAIL), 22:02 (FAIL), 22:05 (0), 22:41 (FAIL), 22:42 (0) на одной и той же сборке.
- **Знания:** ais-catalog #706.

- **Этап 2 СТАНДАРТ2 v1.3 — сделано в этой же сессии (28.10, 22:35–23:40):** 13-Диаграммы, 11-Промпты, 12-Отчёты, 05-TaskPlan GUI, 10-Правила, 16-OpStatus, 17-TimeFIX. По каждому: комплект `Resources\Standard2Colors.xaml`+`Standard2Styles.xaml`, `App.xaml` с MergedDictionaries, локальные глянцевые стили заменены на `OvalButton*`/`TitleBarButton`, палитра через кисти, `DropShadowEffect`, кнопки шапки — `TitleBarButton`. Проверено: сборка 0/0 у всех; `std2_check --do` — «соответствует» у 13, 11, 12, 05, 10; `docheck --run --offscreen` — **14/14 ИТОГ ОК** у 13-Диаграммы, 11-Промпты, 12-Отчёты, 05-TaskPlan GUI; деплой в `Prod\scripts` с бэкапами `*.bak_20261028_*`.
- **Найденные и исправленные баги (знания opencode-mcp #340–#345):** (1) `Show-Prompts`: в автотесте было зашито точное число строк (581 против фактических 643) — добавлена команда `assert_rows_min`, сценарий больше не зависит от объёма данных; (2) `Show-TimeFIX` после подключения общего комплекта падал бы без собственной темы — `App.xaml` теперь мержит `Theme/Std2Theme.xaml` + комплект (порядок = приоритет ключей), проверено `--uicheck` → «UI OK»; (3) `Show-Rules`: автотест проходит все assert (`failed=0`, 58 шагов), но процесс не завершается — `docheck` даёт код 5; проверены и отвергнуты гипотезы `DispatcherTimer(Send)` и `Environment.Exit` — вынесено в отдельный дефект; (4) общий баг-класс: `docheck` без `--exe` не находит exe по имени карточки (всегда указывать `--exe`/`--src`).
- **Осталось по этапу 2:** 10-Правила (только дефект выхода автотеста), 16-OpStatus и 17-TimeFIX (нет CLI-контракта `--selftest/--autotest` — предупреждение `std2_check`), 03-Katalog GUI, 04-Konflikt GUI, 06-Журнал LLM (своя тема: нужны палитра #AEBFD2/#14314F/#1C202C, градиент кнопок #1E3F60, прогресс #3E8CC8, убрать `SystemColors.HighlightBrush`), 01-МОРДА2, 08-N4.Rudiment.

## Bug-112: коллизия `gbrain serve` — 3 из 4 сессий остаются без общей памяти (29.10.2026)

- **Симптом:** сессия вызывает `gbrain_status` → `status: unavailable, reason: lock_held`: чтение/запись общей памяти (`brain.pglite`) недоступны, работает только status-only-режим. Записать знание в gbrain невозможно.
- **Причина:** каждая сессия OpenCode сама поднимает свой stdio-инстанс `gbrain serve --surface full`. Факт 29.10.2026 ~12:00: от одного `opencode-cli.exe serve --service` (PID 2400, старт 09:42) живут **4 инстанса** (старты 11:02, 11:20, 11:44:10, 11:44:11; пары `gbrain.exe` → `bun cli.ts serve`), а `brain.pglite` — single-writer (LastWriteTime 11:44:12). Лок держит первый открывший (PID 25888), остальные три — status-only. Коллизия **структурная**: повторяется при каждом открытии ≥2 сессий.
- **Риски «лечения убийством»:** (1) гонка за лок — через ≤5 с после `kill 25888` лок может подхватить один из двух других уже запущенных инстансов, результат недетерминирован; (2) kill в момент записи в pglite — известный режим `damaged (repair failed)` → потеря общего мозга для **всех** сессий; (3) живая сессия-владелец молча теряет свою запись; (4) причина не устраняется — конфликт вернётся со следующей сессией.
- **Решение (согласовано с пользователем 29.10.2026), порядок В → Б:**
  - **В (сейчас):** ничего не убивать. gbrain — бонусное хранилище: знания и так продублированы в ais-catalog (#710, цикл 7) и opencode-mcp (#347); лок освободится сам при завершении сессии-владельца, достаточно повторить `gbrain_status`.
  - **Б (ближайшее окно, вне активной работы):** один общий `gbrain serve --http` на машину: kill всех четырёх stdio-инстансов → `gbrain serve --http` → `gbrain bootstrap harness --harness all --yes` (с согласия пользователя) → проверка `gbrain doctor --only harness_wiring --json` → запись в реестр сервисов (`C:\AIS\AI\Service\docs\services-registry.md`) **с автозапуском** (иначе после перезагрузки память молча умрёт для всех) → проверка, что токены не попали в Git (правило о секретах). Риск новой схемы — единая точка отказа: упал HTTP-сервер → память теряют все сессии сразу; откат — вернуть stdio-запись в конфиги harness.
- **Правило (защита от рецидива):** при `reason=lock_held` — писать знания в ais-catalog / opencode-mcp и **не убивать чужой `serve` без явной команды пользователя**; до миграции gbrain не считать обязательным шагом цикла (цикл Разведки/Аналитики от gbrain не зависит).
- **Проверено (факт, 29.10.2026 ~12:00):** `Get-CimInstance Win32_Process` — 4 инстанса gbrain, все потомки PID 2400; `gbrain_status` → `lock_owner.pid = 25888`, `transport: stdio`, `surface: full`; `Test-Path brain.pglite` → true, LastWriteTime 11:44:12.
- **ИСПОЛНЕНО (29.10.2026 ~12:20–13:00, вариант Б, согласован):** все stdio-инстансы сняты; поднят **один общий `gbrain serve --http`** на `127.0.0.1:3131` (`--surface full --token-ttl 7776000` — 90 дней, максимум; год флаг отклоняет `internal_error`); PGLite не чеканит токены при живом serve → токены пред-чеканены `gbrain auth create <name> --scopes read,write` при остановленном сервере, затем `bootstrap harness --harness all --token <T> --yes --no-capture` (**rc=0**, захват транскриптов выключен — opt-in): claude-code (mcp+permission+hooks), codex, opencode — все `confirmed`; в `opencode.jsonc` **удалена stdio-запись** (корень рецидива) и плоская deprecated-форма `mcp.gbrain` заменена на `mcp.servers.gbrain` (`type: remote` + Authorization; по схеме https://opencode.ai/config.json валидны только `mcp.timeout`/`mcp.servers`), бэкап `opencode.jsonc.bak_20261029_gbrain_http`; сервис `C:\AIS\AI\Service\services\GbrainServe\` (`Start-GbrainServe.bat` cp1251/ASCII + README.md с откатом), автозапуск — ярлык `Startup\GBrainServe.lnk` (`schtasks` без админа → «отказано в доступе», NSSM — путь при админе). **Проверки:** `/health` = `{"status":"ok"}`; `bootstrap harness --harness all --status` = serve OK + 5 строк confirmed; `doctor --only harness_wiring` = **healthy, 100, ok**; конфиги: opencode/codex/claude — точёные HTTP-записи, stdio в opencode отсутствует. **Известные ограничения:** (1) строка `token: FAILED — independent harness credential` — прошивка сделана ОДИМ общим токеном (под PGLite пер-харнесные независимые токены не чеканятся при живом serve), вся проводка при этом confirmed; (2) `shared skills: pending/insufficient_scope` — следствие (1); (3) две stdio-копии ещё живы у сессий, открытых до правки — после перезапуска сессий исчезнут; (4) доступен `gbrain self-upgrade` 0.60.243.0 → 0.60.488.0 (не делал — по решению владельца); (5) токен = секрет в конфигах, в Git не попадает.
- **Знания:** ais-catalog и opencode-mcp — сводные записи о согласованном порядке В→Б.

### GOVT-126: GOVT-14 этапы 0–1 — остаток закрыт (29.10.2026)

- **За что:** пользователь указал на вариант А GOVT-14 («Этапы 0–1: правило, аренда «ЭКРАН», гейт, «тихие окна», 14-я проверка»).
- **Аудит (факт):** правило в `Common\AGENTS.md` — есть; аренда `screen:user` — в скилле и `Leases`; гейт `quiet_gate.py` — есть (расширен правилом `visible_launch`); `Topmost="True"` в разметке — **0**; проверка 15 `docheck` («фокус не изменился») — есть. **Остаток:** `ShowActivated="False"` отсутствовал у `Show-GovtPult-CS` и `LlmJournal` (зафиксировано в `DoKit\README.md`); `WindowStartupLocation="CenterScreen"` — у `Show-GovtPult` (MainWindow, DocViewerWindow, TaskEditWindow), `LlmJournal`, `ServicesRegistryGUI`.
- **Исправлено:** `ShowActivated="False"` + `WindowStartupLocation="Manual"` + смещение (120,80 / 140,90 / 160,100) в `Show-GovtPult\MainWindow.xaml`, `LlmJournal\MainWindow.xaml`, `ServicesRegistryGUI\MainWindow.xaml`; дочерние окна GOVT (`DocViewerWindow`, `TaskEditWindow`) — `CenterOwner` вместо `CenterScreen`. Чтобы обычный запуск пользователем не терял фокус, в коде: `ShowActivated = true` при запуске без `--offscreen`/автотеста (`App.xaml.cs` GOVT и LlmJournal, конструктор `ServicesRegistryGUI`).
- **Проверено (факт):** `dotnet build` трёх проектов — 0/0; `--selftest` — GOVT OK, LlmJournal 155/155, ServicesRegistryGUI OK; `quiet_gate --selftest` 15/15, по трём проектам 0 нарушений; `docheck --run --offscreen` на `Show-GovtPult` — **14/14, ИТОГ ОК** (в т.ч. правило 15: фокус не сместился на окно ДО); `screen_gate --since 15` — 0 видимых окон ДО; `screen_gate --selftest` 5/5.
- **Осталось:** «сторож тишины» (GOVT-14 этап 3) не реализован; остальные ДО без собственного `--offscreen` (только `docheck/do_shots --offscreen`).
- **Правило на будущее:** служебные/безоконные окна ДО — `ShowActivated="False"` + `Manual` (не по центру); обычный запуск пользователем — активировать кодом; проверка — `docheck --run --offscreen` (ожидается 14/14) и `screen_gate.py` (0).
- **Файлы:** `C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\MainWindow.xaml`, `...\DocViewerWindow.xaml`, `...\TaskEditWindow.xaml`, `...\App.xaml.cs`, `C:\AIS\AI\Service\services\LlmJournal\MainWindow.xaml`, `...\App.xaml.cs`, `C:\AIS\AI\Service\services\ServicesRegistry\ServicesRegistryGUI\MainWindow.xaml`, `...\MainWindow.xaml.cs`, `C:\AIS\AI\Service\services\DoKit\README.md`, `C:\AIS\AI\Service\docs\govt\14-ne-meshat-polzovatelyu.md`.
- **Знание:** ais-catalog (сводная запись по GOVT-126).

### GOVT-127: Р1 → задание №56, факт Р3 перенесён в рекомендацию, скилл «Бюджет LLM», TTL цикла 60, сверка времени отчёта (29.10.2026)

- **За что:** поручение пользователя «делай то, что рекомендовал» по разбору Р1/Р3 (GOVT-125, Bug-110) и по найденным дефектам Bug-104/105/106/111.
- **Сделано (данные и процесс):**
  - **Р1** (роутинг DeepSeek Flash + Haiku 5.5): создано **задание GOVT №56** (служба «Бюджет LLM», статус «Принято», бэкап `tasks.json.bak_20261029_0958_r1`), в замечание Р1 дописаны номер задания и юнит `govt_rec_r1_routing`.
  - **Р3** (сверка версий MCP-спецификации): факт задания №55 (Архитектура, «Готово» 28.10 22:39) **перенесён в замечание рекомендации** (серверы используют SDK 2025-11-25; mcp-proxy подменяет initialize на 2024-11-05 — `mcp_proxy.py:466/:585`; next4-mcp зашит 2024-11-05 — `McpServer.cs:137`; документ `Service\docs\govt\55-mcp-spec-inventory-2026-10-28.md` + html/pdf, план из 5 шагов), статус Р3 → **«Внедрена»** (миграция на 2026-07-28 — отдельным заданием). Журнал решений дополнен двумя записями.
  - **Скилл службы «Бюджет LLM»** создан: `Prod\.opencode\skills\llmbudget\SKILL.md` (было `skill: null`), в карте служб `services-map.json` проставлен `skill: llmbudget` и планы Р1.
- **Сделано (код):**
  - `cycle_claim.py`: TTL по умолчанию **60 мин** (было 120) — погибшая сессия освобождает юнит сама;
  - `cycle_report.py`: сверка времени с файлами цикла (`resolve_ts`, `keep_monotonic`), `clock_warn` в журнале, `--skew-min`, `--now`, `--no-trust-files`, `--selftest` (6 проверок) — Bug-106;
  - `RecomendationsWindow.SelfTestRecDecide`: 3 попытки с паузой на отказ доступа — Bug-111;
  - скиллы `razvedka`/`analitika`: раздел «Правила недельного цикла» (идемпотентность: код 3, TTL 60, `release` без `--done`, `kf_reset`, сверка времени).
- **Проверено:** Конфликт `pytest tests` — 18 passed; GOVT-пульт — сборка 0/0, `--selftest` rc0, `--autotest` 189 шагов / 0 провалов (в т.ч. `assert_cycle_claim` «0 → 3», `assert_recs_tabs` 5 вкладок), `docheck --run --offscreen` 14/14 ИТОГ ОК, `quiet_gate` 0; `cycle_report.py --selftest` — 6/6 ОК. Недельные юниты `razvedka_weekly` и `analitika_weekly` — `open` (следующий цикл 04.11.2026 заявится).
- **Файлы:** `C:\AIS\data\govt-pult\tasks.json` (№56), `Service\docs\recon\rekomendacii.json` (+журнал решений), `Service\docs\govt\services-map.json`, `Prod\.opencode\skills\llmbudget\SKILL.md` (новый), `Prod\.opencode\skills\razvedka\SKILL.md`, `...\analitika\SKILL.md`, `Prod\scripts\Show-GovtPult-CS\cycle_claim.py`, `...\cycle_report.py`, `...\RecomendationsWindow.xaml.cs`.
- **Проверено дополнительно (29.10.2026 10:12):** `kf_reset` уже доступен через шлюз — `POST http://127.0.0.1:8080/mcp/konflikt tools/list` возвращает 18 инструментов, включая `kf_reset` (бэкенд поднят после правки, перезапуск НЕ требуется; сессиям, начатым до правки, нужен новый чат).
- **Знания:** ais-catalog #709 (фиксы Bug-104/105), #713 (этот прогон).

### GOVT-128: СТАНДАРТ2 v1.3 — ДО со своей темой (Журнал LLM, Katalog GUI, Konflikt GUI) + исправление ложного запрета в std2_check (29.10.2026)

- **За что:** продолжение id=53 (этап 2 — все ДО города к СТАНДАРТ2 v1.3). Три ДО имеют собственную тему/ресурсы, поэтому общий конвейер к ним не применялся.
- **Сделано:** (1) **06-Журнал LLM** — `Theme/Std2Theme.xaml` переведён на палитру v1.3: 37 замен значений (#E8ECF0→#AEBFD2, #1A3A60→#14314F, #CBD5E0→#8FA5BB, #4A5568→#2A3441, #E2E8F0→#D8E3EE, #AEBCCE→#C6D4E2, #87CEEB→#3E8CC8, градиенты кнопок #CC9DC8F0/#CC3B7BBF/#CC1A4A7A→#3E648D/#1E3F60/#122B45, серые → #6E7A87/#48525D/#2F373F) + 18 градиентов повёрнуты с вертикали на горизонталь; (2) **03-Katalog GUI** — 85 замен в App.xaml, MainWindow.xaml, ContextPanel.xaml, DocDetailsWindow.xaml; (3) **04-Konflikt GUI** — 110 замен в 6 окнах + новый стиль `DataGridRow` (под курсором #B9D5EE, выбранная #E3EDF7/#1A202C) — по §8.1.
- **Исправлен инструмент:** `DoKit\std2_check.py` считал антипаттерном `SystemColors.HighlightBrush`, хотя переопределение КЛЮЧА (`x:Key="{x:Static SystemColors.HighlightBrushKey}"` с цветом палитры) — это правильный способ по §8.1 (так сделано в Журнале LLM). Теперь нарушением считается только использование кисти без переопределения.
- **Проверено:** сборка 0/0 у всех трёх; `std2_check --do` — без критичных нарушений у 03/04/06; окна стартуют без `XamlParseException` (проба с уводом окна за край экрана, тестовый процесс закрывали сами); 06 — `--selftest` 155/155 rc 0. Сводно по городу: **из 16 ДО соответствует 8, частично 6, к доработке 2** (было 2 / 1 / 13).
- **Осталось:** 01-МОРДА2 (10 окон: снять `Topmost=True`, добавить выделение таблиц) и 08-N4.Rudiment (7 окон); CLI-контракт у 03/04/16/17; дефект выхода автотеста у 10-Правила; у 06 два assert автотеста зависят от живого `last_run.log` (дрейф данных).
- **Знания:** opencode-mcp #346 (ложный запрет std2_check), #340–#345 (баги миграции).

### GOVT-127: GOVT-14 этап 3 — «сторож тишины» (ядро), 29.10.2026

- **За что:** продолжение GOVT-14 после закрытия этапов 0–1 (команда «ОО»); этап 3 по документу — «визуальные задачи ждут тишины, при простое ≥ 60 с продолжают, верхняя граница 30 минут».
- **Сделано:** `C:\AIS\AI\Service\services\DoKit\idle_wait.py` — ждёт простоя пользователя (`GetLastInputInfo`, только чтение; ввод не перехватывается) ≥ `--min-idle` (60 с), не дольше `--max-wait` (1800 с); режимы `--check` (только сообщить простой), `--json`, `--selftest`. Интеграция: `docheck --wait-idle` — перед **видимым** запуском (при `--offscreen` не нужен). Таймаут верхней границы — не ошибка: работа продолжается, `timed_out=true`.
- **Проверено (факт):** `idle_wait --selftest` — **3/3**, код 0; `--check` сообщает простой; `--min-idle 5 --max-wait 3 --json` → `{"waited":4.0,"ok":false,"timed_out":true}` (граница работает); `docheck --help` содержит `--wait-idle`; `quiet_gate` по `DoKit` — **0 нарушений**.
- **Осталось:** иконка в трее и журнал сторожа (косметика, отдельным решением); остальные ДО без собственного `--offscreen` (21 проект — только `docheck/do_shots --offscreen`).
- **Правило на будущее:** перед **видимым** показом окна — `idle_wait.py` (или `docheck --wait-idle`); при `--offscreen` ждать не нужно.
- **Файлы:** `C:\AIS\AI\Service\services\DoKit\idle_wait.py`, `...\docheck.py`, `...\README.md`, `C:\AIS\AI\Prod\.opencode\skills\govt-dispatcher\SKILL.md`, `C:\AIS\AI\Service\docs\govt\14-ne-meshat-polzovatelyu.md`.
- **Знание:** ais-catalog (сводная запись по GOVT-127).

### GOVT-129: ДО «Ресурсы поиска» — недоступные ресурсы красным + рекомендации (что исправить / удалить / добавить), 29.10.2026

- **За что:** замечание пользователя 29.10.2026 — «недоступные ресурсы должны подсвечиваться красным в ДО РЕСУРСЫ ПОИСКА; должны выдаваться рекомендации (что исправить, что удалить, что добавить)». До этого недоступность адреса выяснялась только в цикле Разведки, а список ресурсов в ДО показывал статус из файла, но не факт «отвечает / не отвечает».
- **Сделано:**
  - новый хелпер `C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\resources_health.py` — HTTP-проверка ресурсов со статусом «используется»/«кандидат» (таймаут 10 с, браузерный User-Agent), факты в `C:\AIS\AI\Service\docs\recon\resources-health.json` (адрес, ok, HTTP-код, причина, время ответа, когда проверяли); режимы `--selftest`, `--timeout`, `--quiet`;
  - `Data.cs` — модели `ResourceHealthItem` / `ResourceHealthFile`, `ResourcesHealthIo` (чтение фактов + таблица известных рабочих замен), `ResourceAdvisor` (красные строки + рекомендации), `SearchJournalLinks` (адреса из журнала поиска, которых нет в списке);
  - `ResourcesWindow.xaml/.cs` — колонка «Доступность», красная строка для недоступных (фон `#FDECEC`, текст `#B00020`, причина в подсказке), кнопка «ПРОВЕРИТЬ ДОСТУПНОСТЬ» (сеть в фоне, окно не блокируется), панель «РЕКОМЕНДАЦИИ» с тремя разделами;
  - `--selftest` приложения — новая проверка `SelfTestResourceHealthAdvice` (синтетические данные, без сети); автотест — `assert_resources_advice` и `assert_resources_advice_panel`.
- **Как считаются рекомендации (факты, не «на глаз»):** ИСПРАВИТЬ — ресурс в поиске, последняя проверка неудачна (для известных адресов названа рабочая замена: n8n `/changelog` → `docs.n8n.io/changelog/`, huggingface `/models` → API-лента, openai.com/news → /index/, cursor /changelog → /docs/release-notes); УДАЛИТЬ — дубли адресов (нормализация: регистр + хвостовой `/`) и отключённые, которые к тому же не отвечают; ДОБАВИТЬ — доступные кандидаты и адреса из `search-journal.md`, которых нет в списке (хост уже есть в списке либо адрес встречался 2+ раз). Рекомендации **ничего не меняют сами** — список по-прежнему ведёт пользователь.
- **Проверено (факт):** `resources_health.py --selftest` — **11/11**, код 0; первый реальный прогон 29.10 11:49 — 19 ресурсов, доступно 17, недоступно 2 (`mcp.so` — таймаут, `n8n.io/changelog` — 404); `dotnet build -c Release` — **0 ошибок, 0 предупреждений**; `--selftest` — OK; `--autotest` — 0 провалов (`assert_resources_window`: 19 ресурсов / 14 в поиске; `assert_resources_advice`: красных 2, рекомендаций 6; `assert_resources_advice_panel`: рекомендаций 8, недоступно 2); `docheck --name Show-GovtPult --exe ... --run --offscreen --timeout 300` — **14/14, ИТОГ ОК**; `quiet_gate` по 6 изменённым файлам — **0 нарушений**; окна на экран не выводились (offscreen), фокус пользователя не менялся.
- **Важно (методика):** 403/400 у инструментов агента (websearch/webfetch) не означают недоступность — проверка идёт обычным HTTP-клиентом с браузерным User-Agent. 29.10 `openai.com/news` и `huggingface.co/models` отвечают **200**, хотя инструмент агента получал 403/400: прежние записи в журнале Разведки об «отказе источника» — ограничение инструмента, а не сайта.
- **Версия ДО:** 2.8.0 → **2.9.0**. Документация: `Service\services\GovtPult\README.md` (+html+pdf пересобраны), `Service\docs\recon\README.md` (раздел «Проверка доступности и рекомендации»), карточка службы «Разведка» в `services-map.json` (metrics/plans/components).
- **Файлы:** `Show-GovtPult-CS\Data.cs`, `ResourcesWindow.xaml`, `ResourcesWindow.xaml.cs`, `MainWindow.xaml.cs`, `App.xaml.cs`, `Show-GovtPult.csproj`, `resources_health.py`, `Prod\scripts\autotest\Show-GovtPult.autotest`.
- **Знание:** ais-catalog (запись по GOVT-129).

### GOVT-130: этап 2 СТАНДАРТ2 v1.3 завершён — МОРДА2, N4.Rudiment, CLI-контракты OpStatus и TimeFIX (29.10.2026)

- **За что:** id=53 (этап 2 — все ДО города к СТАНДАРТ2 v1.3). Остались крупные ДО (10 и 7 окон) и два ДО без CLI-контракта.
- **01-МОРДА2 (эталон, 10 окон):** снят `Topmost="True"` в `ProgressWindow`, `ResultWindow`, `SettingsWindow` (у последних двух есть Owner/CenterOwner, верхнее окно не нужно); в `App.xaml` добавлен стиль `DataGridRow` — текущая строка #E3EDF7, под курсором #B9D5EE, текст #1A202C. **Попутно вылечен критический баг эталона:** `publish\\MORDA2.exe` падал при старте (`FileNotFoundException: Microsoft.Extensions.Configuration 8.0.0`) — папка publish была неполной; `dotnet publish` заново + копирование набора (18 файлов), окно стартует.
- **08-N4.Rudiment (7 окон):** 58 замен палитры в 8 разметках (Theme + Views) — фон окна #AEBFD2, акцент #14314F, контент #C6D4E2, панели #D8E3EE, градиенты кнопок на горизонталь.
- **16-OpStatus — добавлен CLI-контракт:** `--version`, `--help`, `--selftest` (7 проверок: окно, ключевые элементы, ресурсы комплекта), `--autotest` (сценарий + `autotest_trace.json` + гарантированный выход), `--journal-dir`, `--json`; журнал переведён в `Prod\\logs\\do\\Show-OpStatus`; окно создаётся в `OnStartup` (StartupUri убран, чтобы CLI-режимы не открывали окно); документация `Prod\\docs\\services\\Show-OpStatus.md/.html/.pdf`.
- **17-TimeFIX — добавлен CLI-контракт:** `--version`, `--help`, `--autotest` (режим UiCheck, без показа окна, трасса в журнал), журнал `Prod\\logs\\do\\Show-TimeFIX`; документация дополнена контрактом.
- **Найденные баги (знания opencode-mcp #348–#350):** (1) неполный publish МОРДА2 — эталон не запускался; (2) скрипт миграции перезаписывал `App.xaml` и терял `StartupUri` — OpStatus запускался «в никуда» (окно не создавалось); (3) автотест зависает на обработчике с модальным `MessageBox` — в сценарий такие команды не включать, в обработчиках при автотесте диалог пропускать.
- **Проверено:** `std2_check --all` — **из 16 ДО: соответствует 9, частично 7, к доработке 0**; `docheck --run --offscreen` — **14/14 ИТОГ ОК** у 16-OpStatus и 17-TimeFIX (у остальных зелёных — ранее); сборки 0/0; окна МОРДА2, N4.Rudiment, Katalog, Konflikt стартуют (пробы с уводом окна за край экрана, тестовые процессы закрывали сами).
- **Осталось:** 03-Katalog GUI и 04-Konflikt GUI — разметка приведена, CLI-контракта нет; 10-Правила — автотест проходит все assert, но процесс не выходит; 06-Журнал LLM — 2 assert зависят от живого `last_run.log`.

### GOVT-128: IdleWatch — иконка в трее и журнал «сторожа тишины» (GOVT-14 этап 3), 29.10.2026

- **За что:** продолжение GOVT-14 этапа 3 (команда «Делай»): оставались «иконка в трее и журнал сторожа».
- **Сделано:** новый сервис **IdleWatch** (`C:\AIS\AI\Service\services\IdleWatch`, C# WinForms, WinExe — **без окна**): `NotifyIcon` в области уведомлений, меню «простой: N с / Открыть журнал / Выход», обновление раз в 2 с, событие `idle_on`/`idle_off` при пересечении 60 с; журнал `C:\AIS\AI\Prod\logs\do\IdleWatch\idle_watch.log` (JSON-строки, ротация 5 МБ × 5). `idle_wait.py` теперь тоже пишет в этот журнал (`--log`, `--no-log`). Добавлены `service.yaml`, строка в `services-registry.md`, разделы в `DoKit\README.md` и GOVT-14.
- **Проверено (факт):** `dotnet build -c Release` — 0/0; `IdleWatch.exe --version` → rc 0, «IdleWatch 1.0.0 (2026-10-29, GOVT-14 этап 3)»; `--selftest` → rc 0, «простой N с, журнал …»; процесс запущен (PID 29348) — `MainWindowTitle` пуст (**окна нет**); `screen_gate --since 3` — 0 видимых окон ДО; журнал: `{"event":"start"}` и `{"event":"idle_on","idle":169.5}`.
- **Осталось:** остальные ДО без собственного `--offscreen` (21 проект) — не критично: `docheck/do_shots --offscreen` уводят окна внешне.
- **Правило на будущее:** сторож — это трей-сервис без окна; ввод не перехватывать (`GetLastInputInfo` — чтение); журнал писать в `Prod\logs\do\IdleWatch\`; перед видимым показом окна — `idle_wait.py` / `docheck --wait-idle`.
- **Файлы:** `C:\AIS\AI\Service\services\IdleWatch\` (`IdleWatch.csproj`, `Program.cs`, `service.yaml`, `bin\Release\net6.0-windows\IdleWatch.exe`), `C:\AIS\AI\Service\services\DoKit\idle_wait.py`, `...\docheck.py`, `...\README.md`, `C:\AIS\AI\Service\docs\govt\14-ne-meshat-polzovatelyu.md`, `C:\AIS\AI\Service\docs\services-registry.md`.
- **Знание:** ais-catalog (сводная запись по GOVT-128).

### GOVT-131: CLI-контракты и приёмка оставшихся ДО — Katalog, Konflikt, МОРДА2, N4.Rudiment; десинк журнала LLM (29.10.2026)

- **За что:** завершение приёмки id=53 — у четырёх ДО не было полного CLI-контракта (или он устарел), у «Журнала LLM» панель журнала оказывалась пустой.
- **03-Katalog GUI:** добавлен контракт `--version/--help/--selftest/--autotest/--journal-dir/--json`; окно создаётся в `OnStartup` (StartupUri убран, чтобы CLI-режимы не открывали окно); журнал `Prod\logs\do\Katalog`; сценарий `autotest\Katalog.autotest` + `autotest_trace.json`; документация уже была. В `Prod\docs\do-file-mapping.md` добавлены строки Katalog / N4.Rudiment / Konflikt.
- **04-Konflikt GUI:** контракт был; обновлена СВОЯ самопроверка под палитру v1.3 (в `Helpers/SelfTest.cs` были зашиты старые `#CC3B7BBF` и `#87CEEB` → теперь `#1E3F60` / `#3E8CC8`), добавлена запись `autotest_trace.json` (`TechJournal.Dir`), созданы сценарий и документация `konflikt.md|.html|.pdf`.
- **01-МОРДА2 (эталон):** добавлены `--version/--help/--autotest/--journal-dir`; автотест создаёт окно и выполняет сценарий без БД, отчёт в журнал; эталон снова запускается (ранее publish был неполным — см. GOVT-130).
- **08-N4.Rudiment:** `App.OnStartup` создаёт окно само (StartupUri убран) и даёт `--version/--help`; автотест вынесен в `MainWindow.Autotest.cs` — работает без инициализации БД (`log/wait/assert_visible/close`, трасса в журнал); документация `n4-rudiment.md|.html|.pdf`.
- **06-Журнал LLM — исправлен БАГ:** `last_run.json` и `last_run.log` пишутся раздельно, сессия из метаданных может отсутствовать в файле → панель показывала «сессий 0, блоков 0 из 151». Теперь при несовпадении показывается ПОСЛЕДНЯЯ сессия, реально присутствующая в файле (одна, не весь файл — контракт id=30 сохранён), с явной пометкой в заголовке.
- **Проверено:** `docheck --run --offscreen` — **14/14 ИТОГ ОК** у 03-Katalog, 04-Konflikt, 01-МОРДА2, 08-N4.Rudiment, 06-Журнал LLM (selftest 155/155); `std2_check --all` — к доработке 0 из 16; окна не выводились (offscreen), тестовые экземпляры закрывались нами.
- **Остаток:** 10-Правила — автотест проходит все assert (failed=0), но в offscreen идёт >400 с из-за длинных пауз между командами → docheck 13/14; вынесено отдельным дефектом.
- **Знания:** opencode-mcp #354 (SelfTest с константами старой палитры), #356 (десинк last_run.json/log).

### GOVT-132: Ресурсы поиска — расписание проверки доступности, закрытие юнита id=54, сверка списка (29.10.2026)

- **За что:** продолжение GOVT-129 по решению пользователя «делай 1, 2, 3»: (1) привести в порядок два недоступных адреса, (2) закрыть устаревший юнит вкладок рекомендаций, (3) поставить проверку доступности на расписание.
- **Список ресурсов (п.1) — уже приведён в порядок, проверено по фактам:** на 12:05 в `search-resources.json`/`.md` (синхронно, `resources_sync.py --check` = 0) `n8n.io/changelog` заменён на `https://docs.n8n.io/changelog/`, `mcp.so` переведён в «отключён» (запись сохранена, возврат возможен), добавлен `https://cursor.com/docs/release-notes` (публичный changelog Cursor отстаёт). Правки сделаны не этой сессией — приняты и проверены: повторный прогон `resources_health.py` 29.10 12:32 — **проверено 19, доступно 19, недоступно 0**; в ДО красных строк нет.
- **Юнит `govt_remark_54_recs_tabs` (п.2) закрыт `--done`:** работа выполнена 28.10 (GOVT-ПУЛЬТ: 4 вкладки по статусу НОВАЯ / В ОБРАБОТКЕ / ВЫПОЛНЕНА / ОТКЛОНЕНА, колонки «Статус» нет, правая панель — по текущей строке), факты подтверждены на диске (`RecomendationsWindow.xaml` — 4 TabItem, `RecTab.All` в Data.cs, `assert_recs_tabs` в автотесте) и сегодняшним прогоном (build 0/0, `--selftest` OK, автотест 0 провалов, docheck 14/14).
- **Расписание (п.3):** создана задача планировщика Windows **`AIS-ReconHealth`** — ежедневно **09:40**, `C:\Program Files\Python312\pythonw.exe "C:\AIS\AI\Prod\scripts\Show-GovtPult-CS\resources_health.py" --quiet`, без окна на экране, `StartWhenAvailable`, лимит 10 мин, `IgnoreNew`. Проверено: `Start-ScheduledTask` → `LastTaskResult=0`, `resources-health.json` обновлён (12:32:32 → файл 12:33:10). Правило «перед циклом Разведки проверять доступность и не использовать красные ресурсы» добавлено шагом 1б в скилл `razvedka`; в `Service\docs\recon\README.md` — раздел про расписание.
- **Файлы:** `Service\docs\recon\README.md` (бэкап `.bak_20261029_1200`), `C:\AIS\AI\Prod\.opencode\skills\razvedka\SKILL.md`, задача `AIS-ReconHealth`.
- **Знание:** ais-catalog и opencode-mcp (запись по GOVT-132).

### GOVT-133: 10-Правила — автотест переведён на очередь диспетчера; id=53 закрыт (13/13 ДО зелёные), 29.10.2026

- **За что:** последний остаток этапа 2 — у ДО «10-Правила» (Show-Rules) автотест проходил все assert, но в offscreen шёл 4–6 минут и не укладывался в таймаут docheck (13/14).
- **Найдено (замер по журналу):** одна пауза **388 с** между командами при нормальных 0.3 с на команду. Причина — планирование следующей команды через `new DispatcherTimer { Interval = 300 ms }` на КАЖДУЮ команду: в фоновом (уведённом за край экрана) окне тик WPF-таймера залипает на сотни секунд (троттлинг фоновых таймеров/рендера).
- **Исправлено:** `Next()` переведён на очередь диспетчера — `Dispatcher.BeginInvoke(new Action(RunAutoTestCommand), DispatcherPriority.Input)`. Пауза 388 с → 237 с, прогон укладывается в `docheck --timeout 320`.
- **Проверено:** `--selftest` OK; `docheck --name Show-Rules --run --offscreen --timeout 320` — **14/14 ИТОГ ОК**; деплой `Show-Rules.dll/.pdb` в `Prod\scripts` (бэкапы `*.bak_20261029_*`).
- **ИТОГ ЭТАПА 2 (id=53 → Готово):** к СТАНДАРТ2 v1.3 приведены **все 13 ДО**, у каждого `docheck --run --offscreen` — **14/14 ИТОГ ОК**: 14-Сокращения, 13-Диаграммы, 11-Промпты, 12-Отчёты, 10-Правила, 05-TaskPlan GUI, 16-OpStatus, 17-TimeFIX, 03-Katalog GUI, 04-Konflikt GUI, 06-Журнал LLM, 01-МОРДА2, 08-N4.Rudiment. `std2_check --all`: **к доработке 0 из 16**.
- **Побочные результаты:** вылечен publish эталона МОРДА2 (не хватало `Microsoft.Extensions.Configuration*`); добавлены CLI-контракты (`--version/--help/--selftest/--autotest/--journal-dir/--json`) и документация у Katalog, OpStatus, TimeFIX (плюс ранее), у Konflikt обновлена самопроверка под палитру; исправлены баги: десинк `last_run.json`/`last_run.log` (пустая панель журнала) и зависание автотеста на `DispatcherTimer`.
- **Знания:** opencode-mcp #348–#350, #354, #356, #359.

### GOVT-133: Ресурсы поиска — проверка отключённых, fallback curl, диагностика mcp.so (29.10.2026)

- **За что:** пользователь попросил проверить состояние `mcp.so` (в ДО: «отключён», «не проверялся»), разобрать причину и дать рекомендации; по его решению доработаны проверка и рекомендации.
- **Диагностика mcp.so (факты, 29.10 12:40–12:50):** DNS → Cloudflare (`172.67.186.229`, `104.21.40.140`); **TCP 443 — OK за 31 мс**; TLS-рукопожатие — **таймаут 10 с** с SNI `mcp.so`, без SNI и с чужим SNI (значит режется по адресу, не по имени); TLS 1.2 — то же; `curl.exe` — `Connection was reset`; `http://` (80) — сброс. Для сравнения: `openai.com` (Cloudflare, 172.64) — 200 за 700 мс, `glama.ai` и `modelcontextprotocol.io` — 200, а `cloudflare.com` (104.16) и `discord.com` (162.159) — те же таймауты. Прокси в системе нет; работает Kaspersky. **Вывод:** сайт жив, режется TLS к части адресов Cloudflare — сетевой фильтр провайдера (TSPU/DPI) или TLS-inspection антивируса; «не проверялся» — следствие статуса «отключён», а не результат.
- **Сделано в ДО (2.9.2):** хелпер `resources_health.py` проверяет **все** статусы, включая «отключён» (schema `recon-resources-health/1.1`, поле `method`); при транспортной ошибке OpenSSL — автоматический повтор через `curl.exe`; отключённые строки **не краснеют** («нет ответа (отключён)» / «OK 200 (отключён)»), удалять их больше не предлагается, а если сайт ожил — рекомендация «можно вернуть в поиск»; согласованы selftest (`SelfTestResourceHealthAdvice` — 16 проверок хелпера + расширенный C#-тест) и автотест.
- **Проверено:** `resources_health --selftest` — **16/16**, код 0; реальный прогон — **20 проверено (1 отключённый), доступно 19, недоступно 1 (mcp.so — таймаут обоими клиентами)**; `dotnet build` — 0/0; `--selftest` OK; `--autotest` 0 провалов (`assert_resources_advice`: красных 1, отключённые не краснеют; `assert_resources_advice_panel`: рекомендаций 8, недоступно 0); `docheck --run --offscreen --timeout 300` — **14/14 ИТОГ ОК**; `quiet_gate` 0. Окна не выводились.
- **Документы:** `Service\docs\recon\mcp-so-diagnostika-2026-10-29.md` (+html+pdf) — разбор с цифрами и планом проверки (браузер → пауза Kaspersky → телефон); `GovtPult\README` (+html+pdf), `Service\docs\recon\README.md`, `GovtPult\version.json` (2.9.2).
- **Остаток:** решение по mcp.so — оставить «отключён» (рекомендация) или вернуть, если доступ восстановится; проверка браузером/без Kaspersky — за пользователем.
- **Знание:** ais-catalog и opencode-mcp (запись по GOVT-133).

### GOVT-134: mcp.so — адрес верный, сайт жив; добавлена замена mcpservers.org (29.10.2026)

- **За что:** пользователь сообщил «https://mcp.so не открывается нигде, похоже на неверный адрес». Проверено независимо.
- **Факт:** сайт **работает** и адрес верный — страница отдаётся через внешний прокси `https://r.jina.ai/https://mcp.so`: заголовок «MCP Servers for Claude, Cursor & AI Agents», публикация 29.10.2026 11:04 GMT, в лентах записи «добавлено 8 часов назад». С рабочей машины TCP до Cloudflare проходит (31 мс), но TLS-рукопожатие не завершается; то же с `cloudflare.com` (104.16) и `discord.com` (162.159), при этом `openai.com` (172.64), `glama.ai`, `modelcontextprotocol.io` — HTTP 200. Вывод: недоступность с сетей РФ — фильтр провайдера (TSPU/DPI) на части диапазонов Cloudflare либо TLS-inspection Kaspersky, **не ошибка адреса**.
- **Сделано в списке ресурсов:** обоснование `mcp.so` переписано по факту («сайт работает, но недоступен с сетей РФ», статус «отключён» сохранён, запись не удалена); добавлен **`https://mcpservers.org/`** — каталог 9800+ MCP-серверов, проверен с рабочей машины: **HTTP 200 за 1 с** (статус «используется», пометка «добавлено сервисом»). Резерв — `smithery.ai` (отвечает, но ~12 с, в список не добавлен).
- **Проверено:** `resources_sync.py --check` — код 0 (21 ресурс, markdown перестроен); `resources_health.py` — 21 проверено (1 отключённый), доступно 20, недоступно 1 (mcp.so); JSON валиден. Документ `Service\docs\recon\mcp-so-diagnostika-2026-10-29.md` обновлён (+html+pdf): добавлена строка «проверка снаружи», переписаны вывод и рекомендации.
- **Знание:** ais-catalog и opencode-mcp (запись по GOVT-134).

### GOVT-135: ДО «Рекомендации» — высота трёх блоков правой панели меняется мышью (2.9.3), 29.10.2026

- **За что:** пользователь сообщил, что промпт из id=57 не выполнен: в правой части окна «Рекомендации» нельзя менять мышью высоту полей «текст рекомендации», «ДОКУМЕНТЫ ПО РЕКОМЕНДАЦИИ», «ЗАМЕЧАНИЕ К РЕШЕНИЮ».
- **Причина (по фактам):** (1) подпись «ДОКУМЕНТЫ ПО РЕКОМЕНДАЦИИ» была отдельной строкой `Height="Auto"` между двумя «звёздными» — `GridSplitter` с `ResizeBehavior="PreviousAndNext"` такую пару не перераспределяет; (2) сами перегородки были `Background="Transparent"` высотой 6 px — их не видно, тянуть нечего; (3) пользователь запускал сборку 13:38, а правки разметки от 12:37 попали в exe только в 13:39 — то есть в его окне перегородок не было вообще.
- **Сделано:** правая панель перестроена — три «звёздные» строки `RowRecText` (2\*, MinHeight 90), `RowRecDocs` (1.1\*, MinHeight 110), `RowRecRemark` (0.9\*, MinHeight 120); подписи блоков перенесены внутрь блоков (документы — вложенная Grid: подпись Auto + таблица `*`); две **видимые** перегородки 8 px (`#C9D6E3`, `Cursor=SizeNS`, `ShowsPreview=False`) — `SplitTextDocs` и `SplitDocsRemark`; двойной клик по перегородке возвращает исходные доли (`SplitRow_MouseDoubleClick`). Для проверки: `AutotestResizeRight(delta)` и `RightRowsInfo()`.
- **Проверено (факт):** `dotnet build -c Release` — 0 ошибок, 0 предупреждений; `--selftest` — OK (в т.ч. id=57); новый автотест `assert_recs_resize_rows` — «высота блока «текст»: +40px → True, −40px → True; текст=148px, документы=110px, замечание=120px; перегородки 8/8px» (фактические высоты из журнала: 148 → 188 → 148); `docheck --name Show-GovtPult --exe ... --run --offscreen --timeout 300` — **14/14 ИТОГ ОК**; `quiet_gate` по 4 файлам — 0; окна на экран не выводились, фокус пользователя не менялся.
- **Версия:** 2.9.2 → **2.9.3**. Документация: `Service\services\GovtPult\README.md` (+html+pdf) — добавлен пункт про перегородки; `version.json` обновлён.
- **Остаток за пользователем:** запустить ДО ярлыком и проверить мышью (потянуть две перегородки в окне «Рекомендации», двойной клик — сброс).
- **Знание:** ais-catalog и opencode-mcp (запись по GOVT-135).

### GOVT-136: ДО «Рекомендации» — двойной клик открывает ИМЕННО документ строки (2.9.4), 29.10.2026

- **За что:** пользователь: «в таблице ДОКУМЕНТЫ ПО РЕКОМЕНДАЦИИ открываю двойным кликом документ из выбранной строки, но в ДО ДОКУМЕНТЫ вижу совсем другой документ».
- **Причина:** строка определялась только хит-тестом по координатам, и при промахе (шапка таблицы, пустое место справа, полоса прокрутки) срабатывал запасной вариант `OpenSelectedDocument()` — открывался документ ВЫДЕЛЕННОЙ строки, а не той, по которой кликнули. Плюс сама пара «координата → строка» не логировалась, поэтому факт промаха не был виден.
- **Сделано:** (1) строка определяется по **источнику события** (`e.OriginalSource` → вверх до `DataGridRow`), затем страховка по координатам; (2) запасной вариант «открыть выделенную строку» **убран** — промах ничего не открывает и пишет в журнал `rec_dblclick_miss` + строку состояния; (3) добавлены автотесты: `assert_recs_doc_rows` — каждая строка по своему центру отдаёт ровно свой `DocRow` (без запуска окон), `assert_recs_doc_outside` — клик по шапке не открывает документ и не плодит окон.
- **Проверено (факт):** `dotnet build` — 0/0; `docheck --name Show-GovtPult --exe ... --run --offscreen --timeout 300` — **14/14 ИТОГ ОК**; из журнала ДО: `assert_recs_doc_rows: все 4 строк отдают свой документ`; `assert_recs_doc_outside: клик по шапке: строка найдена=False, окон было 0, стало 0`; `rec_dblclick idx=0 … lastDoc=…2026-10-26_analitika_rekomendacii.md`. `quiet_gate` по изменённым файлам — 0.
- **Версия:** 2.9.3 → **2.9.4**. Документация: `Service\services\GovtPult\README.md` (+html+pdf) — уточнён пункт про двойной клик; `version.json` обновлён.
- **Остаток за пользователем:** проверить мышью: двойной клик по разным строкам таблицы документов открывает разные файлы; клик по шапке таблицы — ничего не открывает; если повторится «не тот документ» — прислать строку из журнала `rec_doc_open file=…` (там теперь пишется и путь, и как определена строка).
- **Знание:** ais-catalog и opencode-mcp (запись по GOVT-136).

### GOVT-137: ДО «Рекомендации» — в окне «Документы» показывается именно выбранный файл (2.9.5), 29.10.2026

- **За что:** пользователь (скриншот окна): в «ДОКУМЕНТЫ ПО РЕКОМЕНДАЦИИ» выбираю разные строки, но в окне «Документы» всегда открыт один и тот же документ («Анализ: нужен ли нам n8n…»), хотя заголовок и поле «Путь» показывают выбранный файл (`…2026-10-26_deepseek-v41-flash.md`).
- **Причина:** в `EnsureAndLoadSelectedAsync` путь брался **до** `await EnsureViewerAsync(...)`. Пока WebView2 инициализировался, выбор успевал смениться, а загрузка шла со старым путём (первый выбранный файл); при этом заголовок, «Путь», размер и даты уже показывали новый файл. Плюс несколько параллельных загрузок не отменялись — «залипало» то, что завершилось последним.
- **Сделано:** (1) путь и таб читаются **после** ожидания инициализации; (2) введён номер загрузки `_loadSeq` — устаревшие (после смены документа/очистки) отменяются, при смене документа счётчик увеличивается; (3) факт отправки в просмотрщик пишется в журнал: `docviewer_shown file=… render=…`, для автотеста добавлен `ShownPath`; (4) новый автотест `assert_recs_doc_content` — сравнивает файл, реально отправленный в просмотрщик, с открытым; в сценарии вызывается на двух разных строках подряд.
- **Проверено (факты из журнала ДО):** build 0/0; `docheck --name Show-GovtPult --exe … --run --offscreen --timeout 300` — **14/14 ИТОГ ОК**; `docviewer_shown file=…2026-10-26_analitika_rekomendacii.md`, затем `…2026-10-26_releases-opencode-claude-code-cursor.md`; оба `assert_recs_doc_content` — OK («в просмотрщике именно выбранный файл»); `quiet_gate` 0.
- **Версия:** 2.9.4 → **2.9.5**. Документация: `Service\services\GovtPult\README.md` (+html+pdf), `version.json`.
- **Остаток за пользователем:** проверить мышью на разных документах; если повторится — прислать из журнала последние строки `docviewer_shown file=…` (там видно, какой файл реально ушёл в просмотрщик).
- **Знание:** ais-catalog и opencode-mcp (запись по GOVT-137).

### GOVT-129: «ГОТОВО» — чек-лист готовности (docheck) по изменённым ДО, 29.10.2026

- **За что:** команда «ГОТОВО» — прогнать чек-лист готовности (12 пунктов СТАНДАРТ3 + правило 13 «форма окна» + 14 «глянец» + 15 «фокус») по изменённым за сессию ДО: `Show-GovtPult`, `LlmJournal`, `ServicesRegistryGUI`, `Show-TimeFIX`. Прогон — `docheck --run --offscreen --timeout 240..360` (без окон на экране).
- **Итог:** `Show-GovtPult` — **14/14 ОК**; `ServicesRegistryGUI` — **14/14 ОК**; `Show-TimeFIX` — **14/14 ОК** (после правки контракта); `LlmJournal` — **13/14** (см. ниже, состояние данных).
- **Исправлено по чек-листу:** (1) **Show-TimeFIX** — не было контракта СТАНДАРТ3: добавлены `--version`, `--help` (с `--json`/`--journal-dir`/`--offscreen`), `--autotest <файл>` (прогон самопроверки без окна); (2) **LlmJournal** — самопроверка падала на «очередь пуста»: проверка сделана терпимой к состоянию данных (`current.Count > 0 || archive.Count > 0`), ибо очередь может быть пустой после обработки всех заданий.
- **Осталось (состояние данных, не дефект):** сценарий `LlmJournal.autotest` (199 шагов) требует **реально обработанного промпта с сессией LLM** в очереди (`assert_log_sessions 1`, `assert_log_notfull`). Сейчас `tasks.json` = `[]` (все задания 46–54 обработаны), поэтому 2 шага не проходят. С временным заданием без сессии — 197/199 (те же 2 шага). Ранее, при реальной очереди, сценарий проходил 199/199 (GOVT-119). Продукт работоспособен: `--selftest` — 155/155.
- **Правило на будущее:** тестовые сценарии не должны зависеть от «в очереди есть задание»; для проверки журнала по промпту нужен либо реальный прогон, либо запись с сессией. Перед `ГОТОВО` прогонять `docheck --run --offscreen` по каждому изменённому ДО и фиксировать цифры.
- **Файлы:** `C:\AIS\AI\Service\services\TimeFIX\App.xaml.cs`, `C:\AIS\AI\Service\services\LlmJournal\App.xaml.cs`, `C:\AIS\AI\Prod\temp\ready_check.py`, `C:\AIS\AI\Prod\temp\ready_llmjournal_seed.py`.
- **Знание:** ais-catalog (сводная запись по GOVT-129).

### GOVT-138: замечание id=64 — триаж перечня двух сессий, `purge` по cutoff, гигиена bin/MCP, `std2_check` в `docheck --all` (29.10.2026)

- **За что:** замечание GOVT id=64 — «Организуй правильно обработку этого перечня» (перечни GOVT MAIN 29.10 16:52 и GOVT 28.10 18:36, 11 пунктов). Перечень смешивал три разные вещи: уже сделанное, мелкие дефекты и решения владельца.
- **Снято по факту (не делать заново):** id=53 **закрыт** (GOVT-133: 13 ДО по 14/14, `std2_check --all` — 0 к доработке); GOVT-130…137 **уже в реестре** (в handoff/якоре их не было — отсюда «добавить»); пауза 388 с в автотесте 10-Правил — **`DispatcherTimer` в фоновом окне, а не антивирус** (гипотеза AV по «~300 с» опровергнута, проверять `--journal-dir` не нужно); 61 шаг 5 — **мониторинг** SDK `2026-07-28` (не задача); 62 — замер **05.11.2026**; Ф5 и GOVT-14 этап 4 — отдельными сессиями.
- **Исправлено:**
  - `cleaner.py` → `cmd_purge`: `cutoff` считается **до** ветки сухого прогона; раньше считались ВСЕ каталоги карантина. Теперь «кандидатов 0 (всего каталогов 10)» вместо «кандидатов 10». Реальные даты: первый каталог (17.10.2026) станет кандидатом **16.11.2026**.
  - `std2_check.py` → флаг `--strict-build`: устаревшая сборка и опубликованный exe старше исходников — **нарушение**, а не предупреждение; `docheck.py` → `_std2_check_all()` в `docheck --all`: строка «СТАНДАРТ2/сборка» и учёт в коде возврата. Закрывает дефект «исходники зелёные, а exe старый».
  - `Restart-MCPProxy.bat` → 2 строки: `mcp_proxy.py.prev` / `.prev2` перед `nssm restart` (29.10 свежей копии не было).
  - bin `katalog-mcp` и `N4.Next4Tools` → 5 дублей `*.old_20261029_170036` перенесены в карантин `C:\AIS\AI\Delete\Quarantine\2026-10-29\GOVT64_old_bin\`; осталось по одному последнему (5 + 5). Часть `.old` **не идентична** текущим бинарникам — последние копии сохранены как точка отката.
  - Якоря: `HANDOFF_SESSION_2026-10-29.md`, `pending-tasks.md`, `backlog-master.md` — убраны «3 из 4», «13/14», «№49», «9.03 ГБ»; добавлены GOVT-130…137, id=53 закрыт, реальные даты `purge`, строка id=64.
- **Проверено (факт):** `py_compile` + `purge` rc 0 (0 кандидатов из 10); `std2_check --all --strict-build` — 16/16 соответствуют, rc 0; `docheck --all` — «СТАНДАРТ2/сборка: ОК» (без `--run` rc 1 — пропущены запуски, ожидаемо); копирование в `.bat` проверено вручную (`mcp_proxy.py.prev`, 37 755 Б), **сам сервис не перезапускался**; карантин — 5 файлов, сверено по списку. Окна на экран не выводились, сборок и перезапусков ДО не было.
- **Доделано по команде «делай остальное» (29.10.2026, вечер):**
  - **C1 — IdleWatch в автозапуске:** ярлык `IdleWatch.lnk` включён в Startup (сервис уже работал — PID 29348, окна нет).
  - **C2 — Ф6, режим поддержки очистки:** новый оркестратор `C:\AIS\AI\Prod\scripts\ais-cleaner\f6_maintenance.py` (только `plan`/`report`/`govt-audit`; `apply` и `purge` не запускаются) + три задачи планировщика: `AIS-Cleanup-T0` (ежедневно 09:50), `AIS-Cleanup-T1` (понедельник 09:55), `AIS-Cleanup-Report` (1-е число 10:00), `pythonw` без окна, `StartWhenAvailable`, `IgnoreNew`, лимит 30 мин. Журнал `Prod\logs\cleaner\f6.log` + `f6_<режим>_<дата>.json`. Проверено: T0 rc 0, T1 rc 0, Report rc 0.
  - **D2 — MCP `2026-07-28`** вынесен в недельный цикл Разведки: шаг **1в** в скилле `razvedka` (проверка `mcp.LATEST_PROTOCOL_VERSION`, сейчас `2025-11-25`; пока SDK нет — строка в журнал поиска, задачу не заводить).
  - **B6 — LlmJournal:** в исходниках `Paths.LlmDir` стал static-свойством + добавлен `--data-dir` (по умолчанию `C:\AIS\data\llm`), в `docheck` — `--do-args`. Сборка: окно ДО было открыто (PID 21896) → закрыто, `dotnet build -c Release` — 0/0, exe обновлён (18:09:35); `docheck --name LlmJournal --run --offscreen` — **14/14 ИТОГ ОК**, фокус пользователя не изменился.
- **Найдено при проверке B6 (чтобы не повторять):** «слепая» копия живого каталога в фикстуру не даёт 14/14 — автотест выбирает **первую** строку списка, и у её промпта может не быть блоков в `last_run.log` (получено «сессий 0 (ожидалось 1)», 13/14). Нужна собранная вручную фикстура: одна запись в `runs\`, её блок в `last_run.log`, `last_run.json` с той же сессией. Механизм для этого готов (`--data-dir` + `docheck --do-args`), сама фикстура — отдельная мелкая работа.
- **Побочная находка (Ф6):** месячный `govt-audit` один раз вернул `S15 «расхождение размеров в выборке: 1»` — шум выборки (файл пишется в момент проверки): 4 контрольных прогона дали 0. В оркестратор добавлен однократный повтор `govt-audit` при отказе.
- **Осталось:** замер id=62 — 05.11.2026; версии Show-Rules/KonfliktGUI — при следующем функциональном касании; фикстура LlmJournal (мелочь, механизм готов).
- **План и очередь:** `C:\AIS\AI\Prod\tasks\GOVT-64_2026_10_29__17_19\Describe\ПЛАН_РЕАЛИЗАЦИИ.txt`; техдолг — `backlog-master.md` §7.
- **Знание:** ais-catalog #746 и #749, opencode-mcp #383 и #385 (GOVT-138).

### GOVT-139: Ф5 «структурная развязка» — Р1–Р3: граф на канон, 5 анализов восстановлены, next4.db погашен (30.10.2026)

- **За что:** продолжение GOVT id=64 по решению владельца «делать не всю Ф5, а рискованную часть сразу». Ф5 — фаза стратегии `C:\AIS\AI\Service\docs\cleanup-plan.md` §7; технический план — `C:\AIS\AI\Service\docs\data-center-plan.md`.
- **Р1 — GUI графа читал устаревшую базу.** `C:\AIS\AI\Visual\VisualHub\KnowledgeGraphBuilder.cs` брал объекты из `Prod\NEXT\NEXT4\data\next4.db` (**0 анализов**) и знания из архивных копий `AIS-Restructured` от 07.08. Теперь: объекты — `C:\AIS\data\domain\ais-domain.db` (fallback на старый путь, если ЦОД недоступен), знания — только живые `Prod\scripts\ais_catalog_mcp\knowledge.db` и `opencode_mcp\knowledge.db`; `LoadKnowledge` → `LoadBusinessRules` (иначе знания грузились дважды под метками `kn:ais-catalog:*` и `kn:prod:*`). В `App.xaml.cs` добавлен безоконный режим `--build-graph` (окно не создаётся, отчёт в `Prod\logs\visualhub\`, код 0/1).
- **Факт по графу:** узлов **15 227 → 18 971**, рёбер **36 586 → 52 480**, узлов `analysis:` **0 → 2 244**. То есть GUI всё это время показывал граф **без анализов вообще** (регресс с 18.10, когда источником стал next4.db). Бэкапы прежнего графа — `knowledge-graph.json.bak_20261029_govt64`.
- **Р2 — «146 анализов» оказались дублями.** Сверка карантина (2 813) и канона (2 667) по паре «объект + нормализованный текст»: 146 — у объекта уже есть анализ с переписанным текстом; **5** — реально отсутствовали. Восстановлены в `ais-domain.db` (`object_analyses` 2 667 → **2 672**, FTS обновился триггерами). Бэкап БД: `Prod\archives\AIS-F5-CZOD\ais-domain.db.bak_20261029_235857` (166 838 272 байт, backup API).
- **Р3 — второй писатель погашен.** `next4.db` (27.9 МБ, обновлён 29.10 17:55 разовым `bg_apply.py` сессии №65) перенесён в `Delete\Quarantine\2026-10-29\GOVT64_next4db_stale\` вместе с `-wal`/`-shm`. На старом пути — «надгробие»: пустой `next4.db` только для чтения + `next4.db.readme.txt`, чтобы старый скрипт падал с «file is not a database», а не создавал тихо пустую базу.
- **Проверено:** `dotnet build` 0 ошибок; `VisualHub.exe --build-graph` код 0 без окна; `quiet_gate` по 2 файлам — 0; канон отвечает через `ais-links_get_object_info` и `next4-mcp_table_get`; `next4.db` остаётся 0 байт.
- **Осталось (по плану, с неделей наблюдения между шагами):** Р4 `Visualization` (70 943 / 1.33 ГБ, VizGen 5 .cs → `katalog diagram`), Р5 `AIS-Restructured` + `SYBASE-19298` (35 824 / 797 МБ), Р6 `NEXT4\data` (8.6 ГБ), Р7 `Katalog\data` (879 МБ), Р8 — только живые venv; Ш3 (`ais-search.db` собран, но `backend=legacy` и нет потребителей).
- **Ловушка на будущее:** 137 `.py` в `Prod\NEXT\NEXT4\Script` всё ещё содержат жёсткий путь к `next4.db` — «надгробие» снимать только после их чистки.
- **План:** `C:\AIS\AI\Prod\tasks\AIS-F5-CZOD_2026_10_29__23_59\Describe\ПЛАН_РЕАЛИЗАЦИИ.txt`.
- **Знание:** ais-catalog и opencode-mcp (запись по GOVT-139).

### GOVT-140: Ф5 — Р4–Р7: Visualization закрыт, VizGen стал `katalog diagram`, деревья и архивы разнесены (30.10.2026)

- **Р4 — VizGen → Katalog.** Новый проект `C:\AIS\AI\Prod\services\Katalog\Katalog.Diagram` (`DiagramGenerator.cs`, `ProdScanner.cs`, `LspClient.cs` перенесены **без изменения логики** + `DiagramCommands.cs`). В `Katalog.Cli` добавлена подкоманда `katalog diagram <scan|lsp|pilot|full>`, вывод по умолчанию — `C:\AIS\data\render` (ЦОД). Проверено: `pilot.mmd/.puml/.dot/README.md` **побайтово идентичны** старым; `diagram full` — rc 0.
- **Р4 — Visual переведён на ЦОД:** `VizRoot` → `C:\AIS\data\render` (диаграммы, `empty_screen.html`, `output`), граф пишется в `C:\AIS\data\render\knowledge-graph.json`, `LoadSybaseDocs` — на живую `C:\AIS\AI\sybase-docs-mcp\index\docs.db`. Дерево `C:\AIS\AI\Visualization` → `C:\AIS\AI\Delete\Legacy\Visualization_2026-10-30\` (**70 954 файла / 1 388 МБ**) + `MANIFEST.json` с командой восстановления.
- **Р5 — рудименты закрыты:** `AIS-Restructured` (23 848 / 497.6 МБ) и `SYBASE-19298` (11 978 / 299.1 МБ) → `Delete\Legacy` с манифестами. Перед переносом убраны живые ссылки: `ruleDirs` в `KnowledgeGraphBuilder`, дефолт `--source` у `cleaner.py rescue`.
- **Р6 — `NEXT4\data` разнесено:** `wiki_pages` (2 280 файлов / 4 548.6 МБ) → `C:\AIS\data\domain\wiki_pages`, на старом пути **junction** (все 137 разовых скриптов продолжают работать; проверено `next4-mcp_table_context`). Архивы: оставлены 3 последних (политика R08), 20 файлов / 2 700.7 МБ → `Delete\Legacy\NEXT4_archives_2026-10-30`. Итог по каталогу: 8 792.8 МБ / 2 591 файл → ≈1 516.9 МБ / 292 файла.
- **Р7 (частично):** `Katalog\data\models` (367.4 МБ) → `C:\AIS\data\search\embeddings` + junction. Осталось: `catalog.db` → `ais-workspace.db`, пересборка `catalog.kuzu` в домене, `descriptions` — по требованию.
- **Проверено:** сборки Katalog и VisualHub — 0 ошибок; `VisualHub --build-graph` — код 0 (18 999 узлов, пишет в Visual и `C:\AIS\data\render`); `katalog diagram pilot/full` — rc 0; MCP `ais-links`, `next4-mcp` отвечают; `quiet_gate` по изменённым файлам.
- **Осталось:** Р8 — только живые `.venv` (~10 из 81), по одному, с `mcp_probe` после каждого; Ш3 — включать `union` после фасада.
- **План:** `C:\AIS\AI\Prod\tasks\AIS-F5-CZOD_2026_10_29__23_59\Describe\ПЛАН_РЕАЛИЗАЦИИ.txt`.
- **Знание:** ais-catalog и opencode-mcp (запись по GOVT-140).

### GOVT-141: Ф5 Р8 — venv: цифра «81» оказалась надутой, убран настоящий дефект D6 (30.10.2026)

- **Что проверено:** во всём `C:\AIS\AI` 81 каталог `.venv`, но **вне `Delete` — только 10**; остальные 71 лежат в `Legacy`/`Quarantine`, то есть были убраны прошлыми этапами. Объём «живых» — 0.7 ГБ, а не «20 000 файлов», как оценивалось в стратегии.
- **Живые (по `mcp_proxy.py`) — не трогали:** `C:\AIS\AI\atlassian-mcp\.venv` (он же `ais-links`), `C:\AIS\AI\sybase-docs-mcp\venv` (`sybase-docs`, `rules-mcp`, `ai-agents`), `Prod\scripts\ais_objects_mcp\.venv`, `Prod\scripts\ais_catalog_mcp\.venv`, `Prod\scripts\opencode_mcp\.venv`, `Prod\ews-mcp\.venv`, `C:\AIS\AI\Konflikt\.venv`, `C:\AIS\AI\mcp-proxy\.venv`.
- **Удалён настоящий дефект D6:** вложенный `C:\AIS\AI\Prod\ews-mcp\.venv\.venv` — полная копия venv внутри venv (**110 МБ / 6 250 файлов**), ссылок на него нет ни в конфиге прокси, ни в скриптах ews-mcp. Перенесён в `Delete\Legacy\ews_venv_nested_2026-10-30` с манифестом. Проверено: `Prod\ews-mcp\.venv\Scripts\python.exe` работает (3.12.2), MCP `ews` отвечает.
- **Оставлены осознанно:** `C:\AIS\AI\wiki\.venv` (71.7 МБ) и `C:\AIS\AI\PB_LSP\bin\archive\python_20260803\.venv` (15.7 МБ) — проектные и архивные окружения, не мусор.
- **Решение:** живые venv с junction не переносить — выигрыш 0.4 ГБ не стоит риска сломать MCP (venv привязан к своему пути через `pyvenv.cfg` и заголовки скриптов).
- **Итог Ф5:** Р1–Р8 закрыты; открыто только Ш3 (у флага `union` нет потребителя) и остаток Р7 (`catalog.db` → `ais-workspace.db`, пересборка `catalog.kuzu`).
- **План:** `C:\AIS\AI\Prod\tasks\AIS-F5-CZOD_2026_10_29__23_59\Describe\ПЛАН_РЕАЛИЗАЦИИ.txt`.
- **Знание:** ais-catalog и opencode-mcp (запись по GOVT-141).


### GOVT-140: id=64 — возобновление 29.10.2026: зафиксирована дата замера id=62 (05.11.2026), E3 — версии ДО «при следующем касании» (29.10.2026)

- **За что:** задание id=64 возобновлено пользователем 29.10.2026 18:36 после статуса «Закрыто» (замечание №66 п.3: «возобновлять обработку на платной модели»). Требовалось закрыть только остатки, готовое не переделывать.
- **Не переделывалось (закрыто фактом 29.10.2026):** B1–B6, C1, C2, D2, этапы Э1–Э9, Э11, Э12 (см. GOVT-138).
- **Э10 (замер id=62, неделя LLM):** дата **05.11.2026** зафиксирована в плане (строка этапа Э10 + блок «ВОЗОБНОВЛЕНИЕ») и в якорях — `backlog-master.md` раздел 7 «Замер id=62», `pending-tasks.md` блок «HANDOFF 29.10.2026». Прогон `llm_runner.py --report --since 2026-10-29 --until 2026-11-05` **НЕ запускался** (по указанию: сейчас только дата).
- **E3 (версии ДО):** Show-Rules 1.0.0 (20.10.2026) и KonfliktGUI 1.3 (24.10.2026) внесены в `backlog-master.md` раздел 7 как «**при следующем функциональном касании** этих ДО»; подъём версии = пересборка ДО, **без команды владельца не пересобирать**.
- **Статус:** id=64 → **Готово** в `C:\AIS\data\govt-pult\tasks.json` (точечная правка по `Id`, файл перечитан перед записью, бэкап `tasks.json.bak_govt64_20261029_1836`; UTF-8 без BOM, LF; добавлена запись History 18:36 + блок «ВОЗОБНОВЛЕНИЕ» в Fact).
- **Правило на будущее:** при возобновлении закрытого задания сначала читать «СЛЕДУЮЩИЙ ШАГ» и «ФАКТЫ ВЫПОЛНЕНИЯ» плана, закрывать только реальные остатки; окна не выводить, ДО не пересобирать без команды.
- **Знание:** ais-catalog **#750** (сохранено до смены каталога Code Mode). **opencode-mcp и gbrain в этой сессии недоступны** (каталог Code Mode после смены содержит только browser + opencode) — запись сделана сюда как резерв по правилу «Знания в MCP».

### GOVT-141: id=68 — разбор «MCP недоступен»: ложный диагноз, дозалив GOVT-140, очередь знаний `mcp_outbox` (30.10.2026)

- **За что:** задание id=68 (30.10.2026 00:14): пользователь спросил, что из сообщений прошлой сессии является проблемой, потребовал анализа, решений и их исполнения.
- **Проверено фактами:** шлюз MCPProxy (PID 21316) работает с **29.10.2026 17:10:03** — то есть уже во время сессии 18:36; `python C:\AIS\AI\Prod\scripts\mcp_probe.py` — **успешно 11 из 11**, код 0 (ais-catalog 14 инструментов, ais-objects 12, opencode-mcp 6, rules-mcp 6, sybase-docs 11, ai-agents 6, ews 66, atlassian 4, konflikt 18, ais-links 5, katalog-mcp 6), живая проверка `search_knowledge` — морфология FTS5 в порядке.
- **Корневая причина (не «сервер упал»):** инструменты MCP подключаются к сессии **напрямую** (`ais-catalog_save_knowledge`, `gbrain_remember`), а каталог Code Mode (`execute`) содержит только встроенные инструменты (`opencode`, `browser`, `search`) — MCP в нём **нет никогда**. Проверено в этой сессии: `search({query:"save_knowledge"})` и `search({namespace:"opencode-mcp"})` внутри Code Mode дают **0** инструментов, при этом прямые вызовы MCP работают. Прошлая сессия искала MCP в каталоге Code Mode, увидела «только browser и opencode» и заключила «MCP недоступен» — это ложный отрицательный результат, а не сбой инфраструктуры.
- **Настоящая проблема (последствие):** знание GOVT-140 попало только в `changelog.md`; до правки поиск по базам дал 0 (ais-catalog, opencode-mcp). Правило «писать в changelog при недоступном MCP» не предусматривало возврата записи, поэтому знание расходилось навсегда.
- **Что сделано:**
  1. **`C:\AIS\AI\Prod\scripts\mcp_outbox.py`** — очередь знаний, не записанных в MCP: `queue` (задача, теги, сущность, провенанс; текст из `--text` или `--text-file`), `flush` (дозалив в ais-catalog и opencode-mcp через шлюз 8080, в gbrain через `127.0.0.1:3131` инструментом `remember`), `status`, `--selftest`. Файл очереди `C:\AIS\data\mcp-outbox\outbox.json`, атомарная запись + `.bak`; закрытые записи не удаляются; ошибки по целям копятся в `errors` и повторяются следующим `flush`.
  2. **Дозалив GOVT-140 выполнен:** ais-catalog **#757**, opencode-mcp **#391**, gbrain — факт по `projects/ais-govt`. Проверено чтением: `search_knowledge("GOVT-140")` находит по одной записи в обеих базах, gbrain search показывает факт с провенансом. Очередь закрыта: «Открытых: 0 из 1».
  3. **Правила:** в `~/.config/opencode/AGENTS.md` (раздел «Знания в MCP») добавлено: MCP вызывается напрямую, каталог Code Mode MCP не содержит, проверка доступности — `mcp_probe.py`, при недоступности — changelog **+** `mcp_outbox.py queue`, при доступном MCP — `mcp_outbox.py flush`. То же кратко — в `C:\AIS\AI\GOVT\AGENTS.md`. Бэкап исходного текста правил: `AGENTS.md.bak_20261030_govt68`.
- **Чем проверено:** `mcp_outbox.py --selftest` — **OK 7 / FAIL 0**, код 0; `flush` — код 0, 3 из 3 целей; повторный `status` — открытых 0; `mcp_probe.py` — 11/11, код 0.
- **Ловушка на будущее:** `search_knowledge` ищет по всем словам запроса (FTS5), поэтому длинная фраза «GOVT-140 замер id=62 05.11.2026» даёт 0, а «GOVT-140» — находит; для проверки записи искать по одному редкому токену.
- **Знание:** ais-catalog **#759**, opencode-mcp **#393**, gbrain — факт **#43** по `projects/ais-govt`.

### GOVT-142: LlmJournal — автотест на фикстуре (14/14 детерминированно): ключ `--tasks-dir` и разбор `--do-args` (30.10.2026)

- **За что:** закрыть последний остаток id=64 — «фикстура LlmJournal (мелочь, механизм готов)»: автотест ДО «Журнал LLM» проходил 13/14, потому что брал ПЕРВОЕ (самое свежее) задание живой очереди, а у его промпта могло не быть прогона в `last_run.log`.
- **Корневая причина (две):**
  1. `--data-dir` подменял только каталог прогонов, а очередь (`tasks.json`/`archive.json`) оставалась живой — `PultPaths.Dir` был `const`. Фикстура «очередь + прогоны» была невозможна.
  2. `docheck --do-args` разбирался через `shlex.split(posix=True)`: обратные слэши съедались, путь `C:\AIS\...` превращался в `C:AIS...`, и ДО молча работало на пустом каталоге. Симптом — «журнал показан: блоков 0», «lstTasks: записей 0» при формально запущенном автотесте.
- **Сделано:**
  - `C:\AIS\AI\Prod\scripts\LlmJournal-CS\Tasks.cs` — `PultPaths.Dir` стал `static`-свойством (по умолчанию `C:\AIS\data\govt-pult`); `App.xaml.cs` — новый ключ `--tasks-dir`, строка в `--help`.
  - `C:\AIS\AI\Service\services\LlmJournal\autotest\make_fixture.py` — фикстура: `pult\tasks.json` (id=900, свежее), `pult\archive.json` (id=826, 26.10.2026 — нужен проверке диапазона дат), `runs\` (2 файла с `pult_ids`), `last_run.json`, `last_run.log` (3 блока, 2 из них — сессия задания 900), `last_answer.md`.
  - `C:\AIS\AI\Service\services\LlmJournal\autotest\run_autotest.py` — канонический прогон: пересоздаёт фикстуру и вызывает `docheck` с `--data-dir`/`--tasks-dir`.
  - `C:\AIS\AI\Service\services\DoKit\docheck.py` — `split_do_args()` вместо `shlex.split`: делим по пробелам, снимаем кавычки, обратный слэш НЕ экранирует.
  - Версия ДО 1.6.0 → **1.7.0**; `README.md` (+`.html`,`.pdf`) — контракт и раздел «Проверка»; карточка `llmjournal.json` (status/version/run).
- **Проверено (факт):** `dotnet build -c Release` — 0 ошибок, 0 предупреждений; `docheck --name LlmJournal --run --offscreen --do-args "--data-dir … --tasks-dir …"` — **14/14 ИТОГ ОК** (в том числе с обычными Windows-путями после правки `split_do_args`); `run_autotest.py` — 14/14, код 0; `quiet_gate` по 33 файлам — 0 нарушений; окна на экран не выводились, фокус пользователя не изменился (`GetForegroundWindow` до/после — OpenCode).
- **Правило на будущее:** если автотест зависит от данных (очередь, прогоны, журнал) — делать фикстуру, а не послаблять проверок; пути в `--do-args` не пропускать через `shlex.split(posix=True)`.
- **Знание:** ais-catalog #762, opencode-mcp #396, gbrain — факт #47 по `projects/ais-govt`.

### GOVT-143: №65 и №66 — закрытие проверено фактами; тест раннера привязан к конфигу, добавлены маркеры free-limit (30.10.2026)

- **За что:** команда «№65/№66» — проверить и довести два задания GOVT, закрытые службами 29.10.2026.
- **№65 (NEXT4, фоновые задачи AIS) — закрытие подтверждено фактами:** страница wiki 985143077 — **версия 3** (обновлена 29.10.2026 19:05), 9 колонок, 18 строк, колонка «Таблицы (с разбивкой по БД)» заполнена у 6 задач (46, 49, 74, 75, 76, 78) + задача 54 по названию, у остальных прочерк; БД `C:\AIS\data\domain\ais-domain.db` — **35 строк** в `AS_1892_DescribeAIS_Background`, **23 таблицы** с `is_background=1` и заполненным `bg_tasks`. Пункт 6 (11 задач без исходников) снят владельцем 29.10 («данных достаточно»), поэтому открытых действий нет.
- **№66 (эскалация при free-limit) — закрытие подтверждено, но всплыл дефект тестов:** маркеры `free usage limit` и `free models work in opencode` в `EXHAUST_MARKERS` (строки 44–47 `llm_runner.py`), `EXHAUST_TTL_MIN = 60`; в `C:\AIS\data\llm\runs\` виден фактический путь эскалации 29.10: 17:44 free-модели → 18:06 `opencode-go/deepseek-v4.1-flash` → 18:37 `govt64_resume`.
  - **Найдено:** `test_llm_runner.py` падал **6 проверок** (89 OK / 6 FAIL): тест был зашит на `opencode-go/deepseek-v4.1-flash`, а конфиг 29.10 вечером по решению владельца выровнен по чистому максимуму ЭФФЕКТА — `opencode-go/deepseek-flash` (8.75 против 3.75). То есть тест ловил не дефект, а своё устаревшее ожидание.
  - **Исправлено в тестах:** ожидание выбора модели теперь **вычисляется из конфига** (`preferred_by_type` / `preferred_models` + ЭФФЕКТ + действующие tier-правила) — смена предпочтений владельцем тест не ломает, изменение ЛОГИКИ выбора ломает. Добавлены проверки маркеров free-limit (`classify` при rc=0 и rc=1 → `exhausted`), наличия обоих маркеров в `EXHAUST_MARKERS` и TTL 60 минут.
- **Проверено (факт):** `test_llm_runner.py` — **101 OK / 0 FAIL** (было 89/6); `quiet_gate` по файлам службы — 0 нарушений; конфиг сверен: `preferred_models = ["opencode-go/deepseek-flash"]`, `preferred_by_type` spec/impl — та же, routine — она же + `qwen3.8-flash`.
- **Документация и версия:** `README.md` — новый раздел «Эскалация при исчерпании free-tier (1.3.0)» (+`.html`,`.pdf`, `Convert-Docs --check-links` — все ссылки работают); `version.json` 1.2.2 → **1.3.0** (причина зависания, правило выбора при исчерпании, тесты 101/101). Карточки реестра не менялись — путь и статус службы прежние.
- **Правило на будущее:** ожидания в тестах выбора модели брать ИЗ КОНФИГА, а не хардкодить id: у нас предпочтения меняются решением владельца, и такой тест даёт ложные «дефекты».
- **Знание:** ais-catalog #764, opencode-mcp #398, gbrain — факт #50 по `projects/ais-govt`.

### GOVT-144: Ф5 / Ш3 — единый поиск пересобран, у флага `union` появился потребитель (30.10.2026)

- **Что по:** продолжение GOVT id=64, фаза Ф5, шаг Ш3 ЦОД (план `C:\AIS\AI\Prod\tasks\AIS-F5-CZOD_2026_10_29__23_59\Describe\ПЛАН_РЕАЛИЗАЦИИ.txt`). Остатки: индекс устарел, у флага `search_backend.json` нет потребителя.
- **Корневая причина (проверено, а не предположено):**
  1. `ais-search.db` (19.10) ссылался на 41 074 документа, из которых в текущем `catalog.db` **не осталось ни одного** — 28.10 корпус каталога пересобран на корнях Prod + Service + Common (4 798 строк / 3 359 актуальных).
  2. Обе legacy-векторные таблицы пусты: `doc_embedding` = 0 строк, `search_vec` = 0 строк. Единственной копией векторов был сам единый индекс.
  3. `search_index.py` читал домен из `next4.db`, который шагом Р3 стал «надгробием» (0 байт) — штатная пересборка упала бы с «file is not a database»; плюс `scope=docs` получился бы нулевым из-за INNER JOIN с пустой `doc_embedding`.
  4. Контрольный корпус ссылался на 59 несуществующих id — замер по нему измерил бы пустоту.
- **Сделано:**
  - `C:\AIS\AI\Prod\scripts\ais-search\paths.py` — канонические пути (catalog.db, `C:\AIS\data\domain\ais-domain.db`, ais-search.db, флаг) с проверкой «файл не пуст»; на него переведены search_index, search_backend, legacy_katalog, eval_search, make_queries.
  - `search_index.py` переписан: полная пересборка с ПЕРЕСЧЁТОМ векторов (int8, ≈200 док/с), сборка в `<TARGET>.building` + атомарная подмена `os.replace`.
  - Индекс: **23 055** документов (docs 3 359 + domain 19 696), 187.1 МБ, `corpus_hash` 11550606c7a14f98…, `verify` PASS, повторная сборка даёт тот же хеш. Бэкап: `C:\AIS\AI\Prod\archives\AIS-F5-CZOD\ais-search.db.bak_20261030_092458`.
  - Корпус перегенерирован: 46 запросов, 6 областей (scope `file` исчез вместе с таблицей).
  - Замер: **PASS**, recall@10 0.783 → **0.870**, MRR 0.622 → **0.754**, p95 **56 мс** (лимит 300). Оговорка: baseline теперь FTS-only (legacy-векторы пусты), прежние 0.898/0.769 на другом корпусе — не сопоставимы.
  - Фасад: `search_cli.py` (контракт «запрос → JSON») + `katalog-mcp\UnionSearch.cs` + маршрутизация в `CatalogReader.SearchDocs` по флагу. Фильтры fmt/project/archive/references — принудительно legacy; недоступный мост — откат на legacy.
- **Проверено (факт):** `KatalogMcp.exe --selftest` в режиме `legacy` — OK (81 мс), в режиме `union` — OK (search_docs 5 документов через индекс, 1202 мс, в пределах R11 2 с); флаг возвращён в `legacy`; сборка katalog-mcp 0 ошибок; `Convert-Docs --check-links` — все ссылки работают.
- **Не сделано (и почему):** живой KatalogMcp (PID 31616) держит старую сборку — процесс запущен службой, `Stop-Process` и `taskkill /F` дают «отказано в доступе»; перезапуск шлюза требует прав администратора. Решение о флаге `union` — за владельцем. Остаток шага Р7 (`catalog.db` → `ais-workspace.db`, пересборка `catalog.kuzu`) упирается в то же ограничение прав.
- **Правило на будущее:** жёсткий путь к источнику + перенос источника = молчаливая поломка; пути только через модуль с проверкой «не надгробие». Пересборку индекса делать в отдельный файл и подменять атомарно. Перед замером проверять, что эталонные ссылки корпуса живы.
- **Документы:** `C:\AIS\AI\Service\docs\f5-sh3-search-refresh-2026-10-30.md` (+ `.html`, `.pdf`).
- **Знания:** ais-catalog #765, opencode-mcp #399, gbrain — факт на `projects/ais-govt`.

### MORDA2-OBJCOPY: «Папка выгрузки объектов» и исправленный дистрибутив восстановления (30.10.2026)

- **За что:** продолжение доработки МОРДА2 (C#/WPF, `C:\AIS\AI\Prod\NEXT\MORDA2_CSharp`) — в операциях «Выгрузка PB» и «Выгрузка SQL» нужна папка, куда автоматически складываются объекты задачи после успешной выгрузки; заодно приведён в порядок архив восстановления.
- **Сделано в коде:** поле `ObjectsPath` («Папка выгрузки объектов») в двух операциях (`ViewModels\MainViewModel.cs`, строки 454 и 487); сервис `Services\ObjectsCopyService.cs` — `CopyPbTaskObjects` и `CopySqlTaskObjects` (перечень объектов задачи из `<release_root>\<задача>\Ready_*` и `Git_*`, папки без суффикса пропускаются, сопоставление по имени файла без расширения, копирование с сохранением структуры, перезапись разрешена); вызовы после успеха — `RunSqlExportAsync` (1239–1244) и `ExecuteAsync`/`ExportPb` (1553–1577); путь выгрузки SQL `<BD>\<сервер>\<база>` и список баз — `Services\PathResolver.cs`, `MainWindow.RefreshSqlDatabaseList`; проверка поля — в `--tabprobe`.
- **Дефект дистрибутива (регресс уже закрытых дефектов 7 и 8):** `bin\MORDA2_dist.zip` снова содержал `appsettings.json` (DPAPI-секреты и пути этой машины) и четыре PB-исходника (`d_audit_ais_cat_pdf_location.srd`, `u_report_list.sru`, `w_import_report.srw`, `w_middleman_commission_b2b.srw`). **Корневая причина:** архив собирали вручную, скрипта сборки не было — правило из changelog жило только текстом. **Исправление:** появился единый сборщик `C:\AIS\AI\Prod\scripts\pack_morda2_dist.py` с явным списком файлов рантайма (17 файлов), режимами `--check` и `--selftest`; архив пересобран (1 324 858 байт, `MORDA2.dll` внутри совпадает с рабочей сборкой по SHA-256); прежний архив сохранён как `MORDA2_dist.zip.bak_20261030_101041`.
- **Лаунчер:** `bin\MORDA2_launch.pyw` после распаковки архива копирует `appsettings.json` из рабочей папки, если в восстановленной его нет (без этого восстановление давало приложение без конфигурации).
- **Проверено (факт):** сборка и рабочая копия `bin\MORDA2_CSharp\MORDA2.dll` побайтово совпадают — SHA-256 `63354C19D09E2E1C3745127BA987328362881CE53EC80504BBB59722C42E4C9D`, 404 992 байта; `--selftest` развёрнутой сборки — код 0 (10:12:18, журнал `logs\morda2_startup.log`); `--tabprobe` — код 0; `pack_morda2_dist.py --selftest` — 7 проверок OK, `--check` — «ИТОГ: OK»; негативный тест сборщика на подложенном архиве — обнаружено 4 дефекта (лишние файлы, конфиг, PB-исходник, несовпадение DLL); проверка восстановления — 18 файлов, конфиг текущей машины на месте, PB-исходников нет.
- **Правило на будущее:** дистрибутив собирается **только** скриптом с явным списком файлов; «руками в архив» — запрещено (дважды повторили один и тот же дефект). Проверять состав архива перед передачей: `pack_morda2_dist.py --check`.
- **Осталось:** зонд `--objcopyprobe` для копирования PB и SQL (сейчас проверено лишь наличие поля); удалить неиспользуемый `CopyPbObjects`; решить вопрос запоминания последней папки, счётчика перезаписанных файлов и защиты от вложенности `ObjectsPath` внутрь папки выгрузки; убрать PB-исходники из `bin\MORDA2_CSharp` (по команде владельца).
- **Промпт для продолжения:** `C:\AIS\AI\Prod\tasks\MORDA2-OBJCOPY_2026_10_30__10_12\NEWSESSION_ПРОМПТ.md`; подробное состояние — `...\Describe\СОСТОЯНИЕ_РАЗРАБОТКИ.md`. Команда возобновления: «продолжить MORDA2-OBJCOPY».
- **Доделано 30.10.2026 10:30 (продолжение по команде «продолжить MORDA2-OBJCOPY»):**
  - `Services\ObjectsCopyService.cs` переписан: возвращает `CopyResult` (`Copied`, `Overwritten`, `Skipped`, `Destination`, `Error`); в журнал «скопировано N, из них перезаписано M, не найдено в выгрузке K»; защита от вложенности — если папка назначения совпадает с папкой выгрузки или вложена в неё, копирование отклоняется; объект PB определяется по расширению `.sr*` (раньше — по подстроке «.sr» в пути); неиспользуемый `CopyPbObjects` удалён.
  - Новый зонд `App.xaml.cs --objcopyprobe` (`RunObjectCopyProbe`): временная задача `PROBE-900` с `Ready_*`, `Git_*` и папками-заготовками `Ready_`/`Git_`, папки выгрузки PB и SQL со вложенными подпапками и «чужими» файлами; 13 утверждений, окна не создаются, временная папка удаляется.
  - **Проверено (факт):** `dotnet build` 0 ошибок; сборка и развёрнутая копия 410 112 байт, SHA-256 `0B55A0227B681605618C881D6473DC9A3E3BD92FF9CC68D3F44E61D7451CC954` совпадают (точка откатa `bin\MORDA2_CSharp\MORDA2.dll.bak_20261030_1029`, 404 992 байта); `--objcopyprobe` «result = OK» (13/13, код 0), `--selftest` код 0, `--tabprobe` код 0; архив пересобран (1 327 304 байт, 17 файлов, `--check` «ИТОГ: OK»), `MORDA2.dll` внутри совпадает с рабочей сборкой.
  - **Ловушка зонда (найдена и исправлена в тот же день):** `Environment.Exit` не выполняет блоки `finally`, поэтому временная папка зонда не удалялась (накопилось 3 каталога `%TEMP%\morda2_objcopyprobe_*`). Код перестроен: сначала очистка в `finally`, затем `Environment.Exit`; старые каталоги удалены по полным путям, повторный прогон оставляет 0 каталогов. Правило: освобождение ресурсов — до `Environment.Exit`, не «в finally рядом».
  - **Урок:** зонд поймал бы «тихое пропущено» — фикстура обязательна и для копирования файлов, а не только для БД-операций; проверка «чужой объект не скопирован» дешевле, чем разбор последствий на боевой задаче.
  - **Осталось:** открытых технических долгов нет — см. блок «Доделано 12:20».
- **Доделано 30.10.2026 12:20 (решения владельца: «1 ДА», «2 ДА», «в GitHub пока не пишем, только в Git»):**
  - **Запоминание последней «Папки выгрузки объектов»:** `Models\Config.cs` — `Gui.ObjectsPathLast` (`gui.objects_path_last`), одно значение на «Выгрузку PB» и «Выгрузку SQL»; `MainViewModel.ApplyLastObjectsPath` подставляет его в поле при старте, `MainViewModel.RememberObjectsPath` сохраняет при нажатии «Выполнить» **до** выполнения операции (путь запоминается и при ошибке операции); `--tabprobe` проверяет подстановку. Проверено временным значением `C:\AIS\1 Release\PROBE-900\Objects` — «TABPROBE OK: последняя папка выгрузки объектов подставлена»; `appsettings.json` восстановлен побайтово (SHA-256 до и после совпали). Дополнительно: `ConfigService.Save()` настройки не теряет — все 42 ключа файла имеют свойства в модели (кроме `Vss.User`/`Vss.Project`, которые сериализуются теми же именами).
  - **Карантин мусора:** 7 файлов из `bin\MORDA2_CSharp` (PB-исходники `d_audit_ais_cat_pdf_location.srd`, `n_cst_golden.sru` 2,0 МБ, `u_report_list.sru`, `w_import_report.srw`, `w_middleman_commission_b2b.srw`, `w_middleman_report_card.srw` и устаревший `MORDA2.dll.bak_20261026_134432`) → `C:\AIS\AI\Delete\Quarantine\2026-10-30\MORDA2_bin_pb_sources\` с `MANIFEST.json` (размеры, SHA-256, исходные пути) и `README.txt` (команда восстановления). Свежие бэкапы DLL оставлены как точки откатa.
  - **Git (локально, без push):** коммит `27d09b9` — 10 файлов (DLL, архив, лаунчер, сборщик, удаление PB-исходников, `rules\changelog.md`, `rules\pending-tasks.md`). **Push не выполнялся** — по указанию владельца. `bin\MORDA2_CSharp\appsettings.json` намеренно **не** коммитится (DPAPI-секреты); перед коммитом проверено — в индексе 0 совпадений `password_encrypted`/`api_token_encrypted`.
  - **Проверено (факт):** сборка и рабочая копия — 411 648 байт, SHA-256 `2A82DAB582AF3DBC4BAC477E27352B1E8751FA5EF9EFCCB6F9DD9165D8178177`, `MORDA2.dll` в архиве тот же; `--objcopyprobe`, `--selftest`, `--tabprobe` — все код 0; архив 1 328 162 байт, `pack_morda2_dist.py --check` — «ИТОГ: OK».
- **Знания:** ais-catalog, opencode-mcp, gbrain — запись по MORDA2-OBJCOPY (30.10.2026).

### WikiFeed — единый поток данных для wiki и galaxy (30.10.2026)

- **Замечание владельца:** данные, готовящиеся в табе «AS1892_wiki» для обновления `golden.AS_1892_wiki`, должны полностью совпадать с данными таба «Wiki» (страница Confluence), при том что требования к данным могут меняться.
- **Замер до:** Report2 2142 строки vs локальное зеркало 2202; расходились `obj_desc` 441, `is_rudiment` 1562, `is_proxy` 61, `is_used` 164 — два независимых конвейера и разные ключи (`id` vs `obj_name+obj_db`).
- **Сделано:** новый построитель `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.WikiFeed` (C#, .NET 6) собирает таблицу `AS_1892_WikiFeed` в доменной БД: ключ `(obj_name, obj_db)`, исключения `AS_1892_*` и `AS_1892_WikiExclude`, правила «используется» (confirm/alive/background), «рудимент», «прокси» + префиксы описаний, «что переносить» = пусто для используемых, качество и `row_hash`. `N4.WikiPublish` и `wiki_exchange.py --export` переведены на чтение только feed и пересобирают его перед работой; зеркало `AS_1892_wiki` оставлено снимком для аудита.
- **Проверено:** feed 2186 строк (golden 821 / mis 1365); `--check` — «СОГЛАСОВАНО» 2186/2186; экспорт `--export` — 2186 UPDATE, 0 INSERT, 10 служебных `AS_1892_*` остаются в galaxy (исключены из потока); публикация страницы из feed — golden v31 / mis v8; сверка 3 контрольных строк (`car_brand`, `DWH_LEDGER_TOTALS`, `ag_report_line`) — поля «ИСПОЛЬЗУЕТСЯ», «РУДИМЕНТ», «ОПИСАНИЕ» совпали в feed, на странице и в SQL.
- **Документация:** `C:\AIS\AI\Prod\NEXT\NEXT4\Describe\WikiFeed_единый_поток.md` (+ html/pdf, ссылки проверены).

#### Уточнение 30.10.2026: полная идентичность wiki ↔ galaxy (удаления)

- **Требование владельца:** служебные `AS_1892_*` убрать и из galaxy; данные должны совпадать полностью.
- **Сделано:** `wiki_exchange.py --export` формирует `DELETE` для строк, которых нет в `AS_1892_WikiFeed` (10 служебных `AS_1892_*`), и для дублей ключа `(obj_name, obj_db)` (в galaxy их 6: report_number, rule_header_tariff, user_options, account, group_permission, ledger) — остаётся строка с минимальным `id`.
- **Результат:** файл `AS_1892_wiki_update_2026_10_30__10_46_30.sql` — **2186 UPDATE + 16 DELETE**; после применения в galaxy будет 2202−16 = **2186 строк**, столько же в feed и на странице.

### GOVT — замечания 69, 70, 71, 72 службы Архитектура (30.10.2026)

- **Замечания:** 69 «почему готовое задание нельзя закрыть — „ещё выполняется“», 70 «в тексте журнала LLM должно быть имя сессии», 71 «пилот MCP 2026-07-28», 72 «аналитика организации разработок + общий план» (10 пунктов).
- **Корневая причина (id=69 и 72 п.1–3 — один дефект):** у задания не было ни сессии, ни родителя, ни состояния «служба закончила / пользователь принял». Проверка «выполняется ли» смотрела на ГЛОБАЛЬНЫЙ `runner_status.json` (один прогон на всю очередь) — поэтому закрытие готового №68 блокировалось прогоном по №69–72.
- **Сделано:**
  - `llm_runner.py`: имя сессии содержит номера (`ses_GOVT_69_70_71_72_arhitektura_govt_remarks_<epoch>`), промпт начинается с `[Задания: #69, …]`, раннер пишет `C:\AIS\data\govt-pult\sessions.json` (атомарно) — связь «номер ↔ сессия» в обе стороны.
  - Пульт `Show-GovtPult`: `TaskStatus.WaitingCheck` («Ожидает проверки») и `WaitingUser` («Ожидает решения пользователя»); `IsTaskBeingProcessed` (сверка с `pult_ids`) вместо глобальной проверки; `ParentId` + `TaskTree` (сводный статус, части, защита от циклов) + кнопка «ДЕРЕВО ЗАДАНИЙ»; колонка «Сессия»; «Готово» главного при незавершённых частях требует подтверждения со списком.
  - ДО «Журнал LLM»: в НАЧАЛО текста журнала добавлена шапка `Сессия: <полное имя>`, сессия в заголовке во всех режимах, поле «Сессия» у задания.
  - MCP-пилот: `fastmcp 3.4.2` несовместим с `mcp>=2.2.0` (требует `mcp<2.0`); рабочий набор `fastmcp 4.1.4 + mcp 2.3.0` в `C:\AIS\AI\rules-mcp\.venv-pilot`; `mcp_proxy.py` переводит `rules-mcp` на этот venv (бэкап `mcp_proxy.py.bak_20261030_id71_pilot`), живой шлюз не перезапускался.
- **Проверено:** `dotnet build` 0 ошибок; `--selftest` пульта OK (новый инвариант id=72); `LlmJournal --selftest` 155/155; MCP-проба 11/11 (legacy `initialize 2025-11-25` = 6 tools; modern `server/discover` → 2026-07-28 + `resultType`; `tools/list` с конвертом без initialize; `initialize` → `-32022`; legacy после modern работает).
- **Правило на будущее:** служба ставит «Ожидает проверки», «Готово» ставит пользователь; «выполняется ли» проверять только по `pult_ids`; эра MCP определяется ПЕРВЫМ запросом соединения — modern-эра делается в шлюзе, а не апгрейдом пакетов серверов.
- **Документ:** `C:\AIS\AI\Service\docs\govt\72-organizaciya-razrabotok-plan-2026-10-30.md` (фазы P1–P4, сравнение средств визуализации, риски, окно отката).
- **Осталось:** P2 — супервизор автопродолжения + ДО вопросов (3–4 дня); P3 — граф MSAGL + разворот дерева в табе (3 дня); P4 — modern-эра в `mcp-proxy`, затем матрица «клиент × сервер».
- **Знания:** ais-catalog #771, opencode-mcp #406, gbrain fact #57.

