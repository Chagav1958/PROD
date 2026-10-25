# Сервис «Show-RestoreDialog» — восстановление OpenCode из снапшотов (СТАНДАРТ3)

> **Версия:** 1.0.0 от 20.10.2026 · **Стандарт:** СТАНДАРТ2 (дизайн) + СТАНДАРТ3 (жизненный цикл, GOVT-02)

---

## 1. Назначение

Диалоговое окно для восстановления конфигурации OpenCode из ранее созданных снапшотов (архивов в `archives/OpenCode/Snapshot_*`). Позволяет выбрать снапшот из списка или ввести дату вручную, запускает скрипт `Restore-OpenCode.ps1` и показывает прогресс. Полностью соответствует контракту СТАНДАРТ3.

---

## 2. Область применения

| Параметр | Значение |
|---|---|
| Тип задач | восстановление OpenCode после сбоя или удаления антивирусом |
| Входные данные | снапшоты в `archives/OpenCode/Snapshot_*`, дата в формате `YYYYMMDD_HHMMSS` |
| Выходные данные | окно диалога, технический журнал, трасса автотеста, восстановленные файлы OpenCode |

---

## 3. Команды (контракт СТАНДАРТ3)

| Команда | Назначение |
|---|---|
| `Show-RestoreDialog.exe` | обычный запуск окна |
| `--version` | версия и дата сборки (окно **не** открывается) |
| `--help` | справка по контракту (окно **не** открывается) |
| `--selftest` | самопроверка: окно строится, элементы на месте (код 0 или 4) |
| `--autotest <файл>` | прогон сценария с проверками, автозакрытие |
| `--journal-dir <каталог>` | переопределить каталог журнала |
| `--json` | дополнительно писать журнал в JSON Lines |
| `--quiet` | не дублировать журнал в консоль |
| `--no-topmost` | не поднимать окно поверх |

**Коды возврата:** 0 успех · 1 ошибка (в т.ч. провал проверки автотеста) · 2 аргументы · 3 отказ · 4 не прошёл `--selftest` · 5 таймаут.

---

## 4. Технический журнал

| Параметр | Значение |
|---|---|
| Каталог | `C:\AIS\AI\Prod\logs\do\Show-RestoreDialog\` (по умолчанию) |
| Файл | `tech_journal_<ГГГГММДД>_<ЧЧММСС>.log` |
| Формат | `[ЧЧ:ММ:СС.ммм] [УРОВЕНЬ] сообщение` |
| Уровни | `DEBUG`, `INFO`, `CLICK`, `AUTOTEST`, `WARN`, `ERROR` |
| Ротация | последние 5 журналов |
| JSON Lines | `tech_journal_<штамп>.jsonl` при флаге `--json` |
| Трасса автотеста | `autotest_trace.json` в том же каталоге |

---

## 5. Автотест

Сценарий: `C:\AIS\AI\Prod\scripts\autotest\Show-RestoreDialog.autotest` (3 этапа: открытие → ввод даты → регрессия).

Поддерживаемые команды: `log`, `wait`, `set_date`, `select_snapshot`, `click` (restore, cancel, min, max, close), `resize`, `close`.
Поддерживаемые проверки: `assert_visible`, `assert_text`, `assert_rows`, `assert_log`, `assert_file`, `assert_exit`.

---

## 6. Интеграция

| Сервис | Связь |
|---|---|
| `DoKit` | проверка: `docheck.bat --name Show-RestoreDialog --run` |
| `ServicesRegistry` | карточка ДО в реестре |
| `Out-LastOutput-Migrated.py` | журнал ДО читается командой `ОБР` (источник — событие ДО) |

---

## 7. Реализация

| Компонент | Технология | Путь |
|---|---|---|
| ДО | C# .NET 6 WPF | `C:\AIS\AI\Prod\scripts\Show-RestoreDialog-CS\` |
| exe (single-file) | `dotnet publish -c Release -r win-x64 --self-contained false -p:PublishSingleFile=true` | `C:\AIS\AI\Prod\scripts\Show-RestoreDialog.exe` |
| Сценарий автотеста | текст | `C:\AIS\AI\Prod\scripts\autotest\Show-RestoreDialog.autotest` |