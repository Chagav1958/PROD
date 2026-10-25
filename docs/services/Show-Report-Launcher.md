# Show-Report-Launcher — запуск отчёта по задаче

**Версия:** 1.1.0 (2026-10-20, STANDART3)  
**Короткое имя:** `RPTLNCH`  
**Статус:** Переведено на контракт СТАНДАРТ3 (GOVT-02)  
**Технология:** C# .NET 6 WPF (WinExe)  
**Исходный код:** `C:\AIS\AI\Prod\scripts\Show-Report-Launcher-CS\`

---

## Назначение

Диалоговое окно для выбора задачи и запуска формирования отчёта (`Show-Report.ps1`). Окно соответствует дизайну СТАНДАРТ2 (скруглённые углы, 3D-кнопки, затемнение фона) и реализует полный жизненный цикл по СТАНДАРТ3: контракт CLI, единый технический журнал, автотест с проверками.

---

## Контракт командной строки (СТАНДАРТ3 §3)

| Флаг | Назначение | Обязателен |
|------|------------|------------|
| `--version` | Вывод версии и даты сборки | да |
| `--help` / `-h` | Справка по использованию | да |
| `--selftest` | Самопроверка (окно строится, элементы на месте) без интерактива | да |
| `--autotest <файл>` | Прогон сценария автотеста | да |
| `--journal-dir <каталог>` | Переопределить каталог журналов | нет |
| `--json` | Машиночитаемый вывод (JSON Lines) для ОБР | да |
| `--quiet` | Не показывать окно (только логи) | нет |
| `--no-topmost` | Не поднимать окно поверх других (для автотестов) | нет |

### Коды возврата

| Код | Значение |
|-----|----------|
| 0 | Успех |
| 1 | Ошибка выполнения (в т.ч. провал проверок автотеста) |
| 2 | Ошибка аргументов |
| 3 | Отказ (сработал guard) |
| 4 | Не прошёл `--selftest` |
| 5 | Таймаут |

### Примеры

```cmd
Show-Report-Launcher.exe --version
Show-Report-Launcher.exe --help
Show-Report-Launcher.exe --selftest
Show-Report-Launcher.exe --autotest "C:\AIS\AI\Prod\scripts\autotest\Show-Report-Launcher.autotest"
Show-Report-Launcher.exe --autotest "..." --json --journal-dir "C:\logs"
```

---

## Журналирование (СТАНДАРТ3 §5)

- **Каталог:** `C:\AIS\AI\Prod\logs\do\Show-Report-Launcher\` (переопределяется `--journal-dir`)
- **Файл:** `tech_journal_<ГГГГММДД>_<ЧЧММСС>.log`
- **Формат строки:** `[ЧЧ:ММ:СС.ммм] [УРОВЕНЬ] сообщение`
- **Уровни:** `DEBUG`, `INFO`, `CLICK`, `AUTOTEST`, `WARN`, `ERROR`
- **Ротация:** оставляются последние 5 файлов
- **Секреты:** маскируются как `pwd=***`
- **JSON Lines:** при флаге `--json` создаётся параллельный файл `.jsonl`

### Обязательные записи при запуске

```
[HH:mm:ss.fff] [INFO] Window constructed
[HH:mm:ss.fff] [INFO] EXE path: C:\AIS\AI\Prod\scripts\Show-Report-Launcher-CS\bin\Release\net6.0-windows\win-x64\publish\
[HH:mm:ss.fff] [INFO] Args: Show-Report-Launcher.exe --autotest ...
[HH:mm:ss.fff] [INFO] Loaded N tasks
[HH:mm:ss.fff] [INFO] Journal: C:\AIS\AI\Prod\logs\do\Show-Report-Launcher\tech_journal_20261020_123456.log
```

---

## Автотест с проверками (СТАНДАРТ3 §4)

**Сценарий:** `C:\AIS\AI\Prod\scripts\autotest\Show-Report-Launcher.autotest`

Три этапа:
1. **Открытие** — проверка конструкции окна, наличия элементов, записей в журнале
2. **Функциональность** — выбор задачи, запуск отчёта, проверка кликов
3. **Регрессия** — базовые кнопки управления окном (min/max/cancel)

### Команды автотеста

| Команда | Описание |
|---------|----------|
| `log <текст>` | Запись в журнал с уровнем AUTOTEST |
| `wait <мс>` | Пауза |
| `click <имя>` | Клик по кнопке: `open`, `cancel`, `min`, `max`, `close` |
| `select <значение>` | Выбор в ComboBox |
| `close` | Закрытие окна |

### Проверки (ассерты)

| Ассерт | Проверяет |
|--------|-----------|
| `assert_visible <имя>` | Элемент виден |
| `assert_text <имя>=<значение>` | Текст элемента совпадает |
| `assert_rows <N>` | Число строк в ComboBox |
| `assert_log <УРОВЕНЬ>=<подстрока>` | Запись в журнале |
| `assert_file <путь>` | Файл существует |
| `assert_exit <код>` | Ожидаемый код возврата |

### Артефакт прогона

По завершении создаётся `autotest_trace.json` в каталоге журнала:

```json
{
  "do_name": "Show-Report-Launcher",
  "journal": "C:\\AIS\\AI\\Prod\\logs\\do\\Show-Report-Launcher\\tech_journal_20261020_123456.log",
  "steps": 15,
  "failed": 0,
  "at": "2026-10-20T12:35:00",
  "results": [
    "OK assert_log INFO=Window constructed :: журнал INFO=Window constructed",
    "OK assert_visible btnOpen :: видимость btnOpen",
    ...
  ]
}
```

---

## Дизайн (СТАНДАРТ2)

- **Размеры:** 520 × 240
- **Фон:** `#E8ECF0` (светло-серый)
- **Закруглённые углы:** 18 px (внешняя рамка), 17 px (заголовок)
- **Тень:** `DropShadowEffect` (Color `#404040`, Depth 4, Blur 10, Opacity 0.5)
- **Заголовок:** градиент `#807080B0`, текст «ОТЧЁТ — ввод задачи», кнопки ━ ☐ ✕
- **Кнопки:** 3D-стиль `Glossy3DButton` (синий градиент) и `Glossy3DButtonCancel` (серый градиент)
- **Элементы:** ComboBox для выбора задачи, текстовые подсказки

---

## Сборка и развёртывание

```cmd
cd C:\AIS\AI\Prod\scripts\Show-Report-Launcher-CS
# Закрыть запущенный экземпляр перед сборкой
dotnet publish -c Release -r win-x64 --self-contained false -p:PublishSingleFile=true
# exe копируется в C:\AIS\AI\Prod\scripts\Show-Report-Launcher.exe
```

---

## Приёмка (DoKit)

```cmd
python C:\AIS\AI\Service\services\DoKit\docheck.py --name Show-Report-Launcher --run
```

Ожидаемый результат: **12 из 12 проверок пройдены, ИТОГ ОК**.

---

## Связанные файлы

| Файл | Назначение |
|------|------------|
| `C:\AIS\AI\Prod\scripts\Show-Report-Launcher-CS\App.xaml` | Точка входа WPF (без StartupUri) |
| `C:\AIS\AI\Prod\scripts\Show-Report-Launcher-CS\App.xaml.cs` | Контракт CLI (--version/--help/--selftest) |
| `C:\AIS\AI\Prod\scripts\Show-Report-Launcher-CS\MainWindow.xaml` | Разметка окна (СТАНДАРТ2) |
| `C:\AIS\AI\Prod\scripts\Show-Report-Launcher-CS\MainWindow.xaml.cs` | Журнал, автотест с проверками |
| `C:\AIS\AI\Prod\scripts\autotest\Show-Report-Launcher.autotest` | Сценарий автотеста (3 этапа) |
| `C:\AIS\AI\Prod\docs\services\Show-Report-Launcher.{md,html,pdf}` | Документация тройного формата |
| `C:\AIS\AI\Prod\logs\do\Show-Report-Launcher\` | Технические журналы |