# Show-TaskPlan — Лаунчер TaskPlan GUI (СТАНДАРТ3)

**Версия:** 1.0.0 (2026-10-20, STANDART3)  
**Короткое имя:** `TASKPL`  
**Задача:** TASKPLAN-001  
**Исполняемый файл:** `C:\AIS\AI\Prod\scripts\Show-TaskPlan.exe`  
**Исходный код:** `C:\AIS\AI\Prod\scripts\Show-TaskPlan-CS\`

---

## Назначение

Show-TaskPlan — это C# WPF диалоговое окно (ДО), служащее лаунчером для основного интерфейса TaskPlan (`Show-TaskPlanGUI.pyw`). Окно отображает статус запуска и предоставляет кнопки «Запустить» и «Отмена».

Является частью проекта **TaskPlan** (планировщик задач с 4 вкладками: «Список задач», «Управление», «Тесты», «Импорт из TASK»).

---

## Контракт командной строки (СТАНДАРТ3, GOVT-02 §3)

| Флаг | Назначение |
|------|------------|
| `--version` | Вывести версию и дату сборки (окно не открывается) |
| `-h` / `--help` | Вывести справку (окно не открывается) |
| `--selftest` | Проверить себя: окно строится, все элементы на месте (окно не показывается, код возврата 0/4) |
| `--autotest <файл>` | Прогон сценария автотеста с проверками |
| `--journal-dir <каталог>` | Переопределить каталог журналов (по умолчанию `C:\AIS\AI\Prod\logs\do\Show-TaskPlan\`) |
| `--json` | Машиночитаемый вывод (JSON Lines) для ОБР |
| `--quiet` | Не показывать окно (только логи) |
| `--no-topmost` | Не поднимать окно поверх остальных (для автотестов) |

### Коды возврата

| Код | Значение |
|-----|----------|
| 0 | Успех |
| 1 | Ошибка выполнения (в т.ч. провал проверки автотеста) |
| 2 | Ошибка аргументов |
| 3 | Отказ (сработал guard) |
| 4 | Не прошёл `--selftest` |
| 5 | Таймаут |

---

## Технический журнал (СТАНДАРТ3 §5)

**Каталог:** `C:\AIS\AI\Prod\logs\do\Show-TaskPlan\`  
**Файл:** `tech_journal_<ГГГГММДД>_<ЧЧММСС>.log`  
**Формат:** `[ЧЧ:ММ:СС.ммм] [УРОВЕНЬ] сообщение`  
**Уровни:** `DEBUG`, `INFO`, `CLICK`, `AUTOTEST`, `WARN`, `ERROR`  
**Ротация:** последние 5 файлов (файлы закрываются перед удалением)  
**JSON Lines:** при флаге `--json` дублируется в `tech_journal_<штамп>.jsonl`  
**Секреты:** пароли маскируются как `pwd=***`

### Обязательные записи при запуске

1. `Window constructed`
2. `EXE path: <AppContext.BaseDirectory>`
3. `Args: <полная командная строка>`
4. `Loaded <N> rows` (если применимо)
5. `Journal: <путь к файлу журнала>`

---

## Автотест с проверками (СТАНДАРТ3 §4)

**Сценарий:** `C:\AIS\AI\Prod\scripts\autotest\Show-TaskPlan.autotest`  
**Трасса:** `autotest_trace.json` (в каталоге журнала)

### Команды
- `log <текст>` — запись в журнал
- `wait <мс>` — пауза
- `click <start|cancel|min|max|close>` — клик по кнопке
- `resize <W>,<H>` — изменение размера окна
- `close` — закрытие окна

### Ассерты
- `assert_visible <имя>` — элемент виден
- `assert_text <имя>=<значение>` — текст элемента
- `assert_log <УРОВЕНЬ>=<подстрока>` — запись в журнале
- `assert_file <путь>` — файл существует
- `assert_exit <код>` — ожидаемый код возврата

### 3 этапа (по GOVT-02)
1. **Открытие** — проверка построения окна, элементов, журнала
2. **Новая функциональность** — проверка специфичных функций (клики, статус)
3. **Регрессия** — базовые функции не сломаны (resize, кнопки, файл exe)

---

## Сборка

```powershell
# Перед сборкой закрыть запущенный exe
Get-Process Show-TaskPlan -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Milliseconds 400

# Сборка single-file
dotnet publish -c Release -r win-x64 --self-contained false -p:PublishSingleFile=true
```

**Результат:** `bin\Release\net6.0-windows\win-x64\publish\Show-TaskPlan.exe`  
**Установка:** копировать в `C:\AIS\AI\Prod\scripts\Show-TaskPlan.exe` (старый сохранить как `.bak_<дата>`)

---

## Дизайн (СТАНДАРТ2)

- Цвет фона: `#E8ECF0`
- Заголовок: градиент `#807080B0`, закругление 17,17,0,0
- Окно: `AllowsTransparency=True`, `WindowStyle=None`, `CornerRadius=18`
- Кнопки: овальные 3D (Glossy3DButton / Glossy3DButtonCancel)
- Тень: `DropShadowEffect Color="#404040" Direction="270" ShadowDepth="4" BlurRadius="10" Opacity="0.5"`
- Шрифт: Segoe UI

---

## Примеры использования

```powershell
# Проверка контракта (окно не открывается)
Show-TaskPlan.exe --version
Show-TaskPlan.exe --help
Show-TaskPlan.exe --selftest

# Прогон автотеста
Show-TaskPlan.exe --autotest "C:\AIS\AI\Prod\scripts\autotest\Show-TaskPlan.autotest"

# С JSON выводом для ОБР
Show-TaskPlan.exe --autotest "..." --json --journal-dir "C:\Temp\logs"

# Машинная приёмка (DoKit)
python C:\AIS\AI\Service\services\DoKit\docheck.py --name Show-TaskPlan --run
```

---

## Связанные артефакты

| Артефакт | Путь |
|----------|------|
| Исходный код | `C:\AIS\AI\Prod\scripts\Show-TaskPlan-CS\` |
| Сценарий автотеста | `C:\AIS\AI\Prod\scripts\autotest\Show-TaskPlan.autotest` |
| Журналы | `C:\AIS\AI\Prod\logs\do\Show-TaskPlan\` |
| Документация (md) | `C:\AIS\AI\Prod\docs\services\Show-TaskPlan.md` |
| Документация (html) | `C:\AIS\AI\Prod\docs\services\Show-TaskPlan.html` |
| Документация (pdf) | `C:\AIS\AI\Prod\docs\services\Show-TaskPlan.pdf` |
| Карта ДО | `C:\AIS\AI\Prod\docs\do-file-mapping.md` (короткое имя `TASKPL`) |
| Исполняемый файл | `C:\AIS\AI\Prod\scripts\Show-TaskPlan.exe` |

---

## История изменений

| Дата | Версия | Изменения |
|------|--------|-----------|
| 2026-10-20 | 1.0.0 | Перевод на контракт СТАНДАРТ3 (GOVT-02): CLI контракт, журнал, автотест с проверками, документация тройного формата |