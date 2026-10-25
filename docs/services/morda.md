# МОРДА — главное окно ПРОД-GUI (СТАНДАРТ3, Python/tkinter)

> **Версия:** 2.0 от 21.10.2026 (перенос с PowerShell на Python)
> **Родительский том:** [Главный том документации](../master-index.md)
> Связанный документ: [МОРДА2](morda2.md)

---

## 1. Назначение

МОРДА (заголовок окна «ПРОД-GUI») — главное окно автоматизации подготовки релизов AIS.
Предоставляет 18 операций, панель параметров, прогресс-бары, окно результата и полную
панель Настроек. С 21.10.2026 окно реализовано на Python/tkinter (контракт СТАНДАРТ3);
старый WPF-эталон на PowerShell сохранён в карантине.

**Файлы:**

| Файл | Назначение |
|------|-----------|
| `C:\AIS\AI\Prod\bin\Prod-GUI.pyw` | Точка входа окна (запуск без консоли, pythonw) |
| `C:\AIS\AI\Prod\bin\Prod-GUI.bat` | Бат-лаунчер (Windows-1251, вызывает .pyw) |
| `C:\AIS\AI\Prod\scripts\Prod-GUI.py` | Тонкая точка входа (вызов `morda_common.run_app`) |
| `C:\AIS\AI\Prod\scripts\morda_common.py` | Ядро окна: CLI, журнал, UI, автотест-движок, крипто (AES-256/DPAPI) |
| `C:\AIS\AI\Prod\scripts\morda_ops.py` | 18 операций: карточки, обработчики, маршрутизация |
| `C:\AIS\AI\Prod\scripts\Show-Morda.py` | Лаунчер с событием ДО (предпочитает .pyw, .ps1 — фолбэк) |
| `C:\AIS\AI\Prod\bin\Prod-GUI.ps1.original-deprecated` | Карантин старого WPF-эталона (восстановление из него) |

**Техжурнал:** `C:\AIS\AI\Prod\logs\do\МОРДА\` (tech_journal_*.log, autotest_trace.json, last_event.json).

---

## 2. Контракт СТАНДАРТ3 (CLI)

```
python C:\AIS\AI\Prod\scripts\Prod-GUI.py [--version] [--help] [--selftest]
       [--autotest <файл>] [--json] [--journal-dir <папка>] [--quiet] [--no-topmost]
```

| Параметр | Действие |
|----------|----------|
| `--version` | Версия окна (`2.0.0-py`) и код 0 |
| `--help` | Справка по CLI |
| `--selftest` | 12 проверок (журнал, config, крипто, 18 операций, tkinter, маска секретов); код 0 + `autotest_trace.json` |
| `--autotest <файл>` | Сценарий автотеста (`scripts\autotest\Prod-GUI.autotest`) |
| `--json` | JSON-формат журнала |
| `--journal-dir <папка>` | Свой каталог журнала |
| `--quiet` | Тихий режим (в консоль не печатается) |
| `--no-topmost` | Без режима «поверх всех окон» |

**Маска секретов:** пароли в журнале заменяются на `pwd=***` (проверяется selftest и docheck).

---

## 3. 18 операций

| № | Имя | Русское название | Пароль | Маршрут |
|---|-----|-----------------|--------|---------|
| 0 | Settings | Настройки параметров | нет | вкладка Настроек (чистый Python) |
| 1 | Run Tests | Запуск тестов | нет | `scripts\Run-Tests.ps1` |
| 2 | Export Service | Export Service (выгрузка проекта) | нет | `scripts\Export-Service.ps1` |
| 3 | Collect PROD Objects | Собрать объекты для вывода в ПРОД | нет | чистый Python (MD5 PB_Current vs Ready) |
| 4 | Export PB | Выгрузка PB: Current или Main | нет | `scripts\Export-PB.ps1` |
| 5 | Compare PB | Сравнение PB: Current и Main | нет | `scripts\Compare-PB.ps1` |
| 6 | SQL Export | Выгрузка SQL | **да** | `SqlExport.exe` / `SQL_exp_single.bat` |
| 7 | Compare SQL | Сравнение SQL: Current и Main | **да** | `scripts\Compare-SQL-Task.ps1` |
| 8 | Compare & Verify | Сравнение и проверка | **да** | `scripts\Compare-Export.ps1` |
| 9 | Create RFC | Создание RFC в Jira | **да** | `scripts\Create-RFC.ps1` |
| 10 | Jira Release Comment | Комментарий о релизе в Jira | **да** | `scripts\Add-ReleaseComment.ps1` |
| 11 | VSS: Get Latest | VSS: Получить последнюю версию | нет | чистый Python (`ss.exe`) |
| 12 | VSS: Check Status | VSS: Проверить статус | нет | чистый Python (`ss.exe`) |
| 13 | VSS: Who Is Using | VSS: Кто использует | нет | чистый Python (`ss.exe`) |
| 14 | VSS: Checkout | VSS: Извлечь | нет | чистый Python (`ss.exe`) |
| 15 | VSS: Checkin | VSS: Сохранить | нет | чистый Python (`ss.exe`) |
| 16 | VSS: Undo Check Out | VSS: Снятие резервирования | нет | чистый Python (`ss.exe`) |
| 17 | VSS: Object History | VSS: История объекта | нет | `scripts\VSS-History-Show.ps1 -ShowHistory -Automated` |

**Правила маршрутизации:**
- существующие `.ps1` вызываются ТОЛЬКО как `powershell -NoLogo -File` (без `-NoProfile`, без `-ExecutionPolicy Bypass`);
- чистый Python: Collect PROD (MD5), 6 VSS-операций (ss.exe), Настройки (AES-сохранение);
- вывод PowerShell декодируется utf-8 → cp866 → cp1251 (фолбэк);
- секреты (`password_encrypted`) расшифровываются автоматически: формат DPAPI или AES — определяется по заголовку блоба.

---

## 4. Архитектура переноса

```
Prod-GUI.pyw ──▶ Prod-GUI.py ──▶ morda_common.run_app("МОРДА", "ПРОД-GUI")
                                        │
                        ┌───────────────┴───────────────┐
                        ▼                               ▼
                 MordaApp (tkinter)              morda_ops.OPERATIONS
                 журнал, CLI, автотест           HANDLERS (18 операций)
```

- **Единое ядро** `morda_common.py` используют оба окна (МОРДА и МОРДА2) — различия только в `do_name`/`заголовке`;
- **Настройки** (операция 0) — отдельная вкладка: 11 параметров config + 2 поля пароля (шифрование AES-256 тем же мастер-ключом, история в `config\settings_history.json`);
- **Защита от мультиэкземплярности:** заголовок окна уникален для МОРДА («ПРОД-GUI»).

---

## 5. Автотесты

**Selftest** (12 проверок): журнал ДО, формат строки, каталог вне %TEMP%, config.json,
мастер-ключ DPAPI, пароль синхбазы AES, 18 операций, уникальность имён, маска `pwd=***`,
tkinter, контракт CLI.

**Сценарий:** `C:\AIS\AI\Prod\scripts\autotest\Prod-GUI.autotest` (19 команд, только UI-проверки):
открытие окна, `expect_ops 18`, выбор операций 0/3/6/17 с `check_fields`, поиск,
`check_overlap`, скриншот, журнал, `exit_ok`.

Запуск: `python C:\AIS\AI\Prod\scripts\Prod-GUI.py --autotest C:\AIS\AI\Prod\scripts\autotest\Prod-GUI.autotest`
(реальные операции НЕ выполняются).

---

## 6. Экономическая выгода

| Показатель | Ручной способ | МОРДА | Экономия |
|-----------|--------------|-------|----------|
| Выгрузка SQL (1046 процедур) | ~4 часа | ~3 минуты | **98.8%** |
| Сравнение PB-объектов | ~2 часа | ~30 секунд | **99.6%** |
| Создание RFC в Jira | ~30 минут | ~10 секунд | **99.4%** |
| VSS: Check Status (100+ объектов) | ~20 минут | ~10 секунд | **99.2%** |

**Годовая экономия** (при 20 релизах в год): **~200 часов** или **~25 рабочих дней** аналитика.

**Дополнительный выигрыш от переноса на Python (21.10.2026):** окно не удаляется
антивирусом (новых `.ps1` не создаётся), журнал и автотесты — единый контракт СТАНДАРТ3,
крипто и маска секретов проверяются автоматически.
