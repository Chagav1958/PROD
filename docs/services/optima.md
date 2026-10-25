# OPTIMA — Сервис рекомендаций LLM для текущей спеки

**Версия:** 1.0.0 (2026-10-20, STANDART3)  
**Короткое имя:** `OPTIMA`  
**Задача:** AI-AGENTS — рекомендация современных технологий работы с LLM  
**Файл:** `C:\AIS\AI\Prod\scripts\Optima-CS\Optima.exe`  
**Каталог журналов:** `C:\AIS\AI\Prod\logs\do\Optima\`  
**Сценарий автотеста:** `C:\AIS\AI\Prod\scripts\autotest\Optima.autotest`

---

## Назначение

OPTIMA — диалоговое окно (ДО) для оценки доступных LLM-моделей и рекомендации оптимальной модели для выполнения текущей спецификации (спеки). Сервис анализирует каталог моделей (`config/llm_models.json`), проверяет их доступность (опционально — live HTTP-запросами) и выдаёт ранжированные рекомендации в трёх режимах:

| Режим | Назначение | Флаг CLI |
|-------|------------|----------|
| **analyze** | Оценка каталога и рекомендации (по умолчанию) | `analyze` |
| **da** (ДА) | Переход на оптимальную LLM + промпт продолжения | `da` |
| **net** (НЕТ) | Ночной автономный прогон без переключения модели | `net` |
| **check** | Live-переоценка доступности + рекомендации | `check` |

---

## Контракт командной строки (СТАНДАРТ3 / GOVT-02 §3)

| Флаг | Назначение | Обязателен |
|------|------------|------------|
| `analyze\|da\|net\|check` | Режим работы (позиционный) | нет (по умолчанию `analyze`) |
| `--version` | Версия + дата сборки | да |
| `--help` / `-h` | Справка | да |
| `--selftest` | Проверить себя (окно строится, элементы на месте) без интерактива | да |
| `--autotest <файл>` | Прогон сценария автотеста | да |
| `--journal-dir <каталог>` | Переопределить каталог журналов | нет |
| `--json` | Машиночитаемый вывод (JSON Lines) для ОБР | да |
| `--quiet` | Не показывать окно (только логи) | нет |
| `--no-topmost` | Не поднимать окно поверх (для автотестов) | нет |

### Коды возврата (единые для всех ДО)

| Код | Значение |
|-----|----------|
| 0 | Успех |
| 1 | Ошибка выполнения (в т.ч. провал проверки автотеста) |
| 2 | Ошибка аргументов |
| 3 | Отказ (сработал guard: например, не прошла проверка безопасности) |
| 4 | Не прошёл `--selftest` |
| 5 | Таймаут |

### Примеры использования

```bash
# Версия и справка (окно не открывается)
Optima.exe --version
Optima.exe --help

# Самопроверка (окно строится, не показывается)
Optima.exe --selftest

# Полный автотест с JSON-журналом
Optima.exe --autotest "C:\AIS\AI\Prod\scripts\autotest\Optima.autotest" --json --journal-dir "C:\AIS\AI\Prod\logs\do\Optima"

# Рабочий запуск
Optima.exe analyze
Optima.exe da --check
Optima.exe net
```

---

## Журналирование (СТАНДАРТ3 / GOVT-02 §5)

- **Каталог:** `C:\AIS\AI\Prod\logs\do\Optima\` (переопределяется `--journal-dir`)
- **Файл:** `tech_journal_<ГГГГММДД>_<ЧЧММСС>.log`
- **Формат:** `[ЧЧ:ММ:СС.ммм] [УРОВЕНЬ] сообщение`
- **Уровни:** `DEBUG`, `INFO`, `CLICK`, `AUTOTEST`, `WARN`, `ERROR`
- **Обязательные записи при запуске:**
  - `Window constructed`
  - `EXE path: <AppContext.BaseDirectory>`
  - `Args: <аргументы командной строки>`
  - `Loaded N rows` (элементы ComboBox)
- **Ротация:** последние 5 файлов (старые удаляются при запуске, файл закрывается перед удалением)
- **JSON Lines:** при флаге `--json` — параллельный файл `tech_journal_<штамп>.jsonl`
- **Секреты:** маскируются как `pwd=***`

---

## Автотест с проверками (СТАНДАРТ3 / GOVT-02 §4)

Сценарий: `C:\AIS\AI\Prod\scripts\autotest\Optima.autotest` — 3 этапа:

1. **Открытие** — проверка видимости элементов, загрузки ComboBox, записей в журнале
2. **Новая функциональность** — запуск режима `analyze` без live-проверки, проверка результата
3. **Регрессия** — смена режимов, ввод задачи, запуск с `--check`, копирование, ресайз, закрытие

### Команды автотеста
`log`, `wait`, `click`, `set_mode`, `set_task`, `resize`, `close`

### Ассерты (проверки)
| Ассерт | Проверяет |
|--------|-----------|
| `assert_visible <name>` | Элемент виден |
| `assert_text <name>=<значение>` | Текст элемента |
| `assert_rows <n>` | Число строк в ComboBox |
| `assert_log <LEVEL>=<подстрока>` | Запись в tech_journal |
| `assert_file <путь>` | Файл создан (поддерживает wildcard) |
| `assert_exit <code>` | Ожидаемый код возврата |

### Трассировка
По завершении прогона создаётся `autotest_trace.json` в каталоге журнала:
```json
{
  "do_name": "Optima",
  "journal": "C:\\AIS\\AI\\Prod\\logs\\do\\Optima\\tech_journal_20261020_103000.log",
  "steps": 25,
  "failed": 0,
  "at": "2026-10-20T10:30:15",
  "results": ["OK assert_visible btnRun :: видимость btnRun", ...]
}
```

---

## Интерфейс (СТАНДАРТ2 дизайн)

Окно соответствует эталону дизайна **СТАНДАРТ2** (`Show-Appl2Standard`):
- Закруглённые углы (18px), тень, прозрачный фон
- Кастомная заголовок с кнопками: минимизировать, максимизировать, закрыть
- 3D-кнопки (Glossy3DButton / Glossy3DButtonCancel)
- Прогресс-бары со стилем GlossyProgress
- Цветовая схема: `#E8ECF0` фон, `#1A3A60` акцент, `#807080B0` заголовок
- Перетаскивание за заголовок, ресайз по краям (8px)

### Элементы управления
| Имя | Тип | Назначение |
|-----|-----|------------|
| `cmbMode` | ComboBox | Выбор режима: analyze / da / net / check |
| `chkLiveCheck` | CheckBox | Флаг `--check` (live HTTP-проверка) |
| `txtTask` | TextBox | Имя спеки (`--task`) |
| `txtResult` | TextBlock (в ScrollViewer) | Результат выполнения |
| `pb1`, `pb2` | ProgressBar | Прогресс выполнения |
| `btnRun` | Button | Запуск выбранного режима |
| `btnCopy` | Button | Копировать результат в буфер обмена |
| `btnCancel` | Button | Закрыть окно |

---

## Сборка и развёртывание

```bash
# Закрыть запущенный экземпляр перед сборкой
Get-Process Optima | Stop-Process -Force
Start-Sleep -Milliseconds 400

# Сборка (single-file, win-x64)
cd C:\AIS\AI\Prod\scripts\Optima-CS
dotnet publish -c Release -r win-x64 --self-contained false -p:PublishSingleFile=true

# Установка
copy bin\Release\net6.0-windows\win-x64\publish\Optima.exe C:\AIS\AI\Prod\scripts\Optima.exe
# Старый exe сохраняется как .bak_<дата>
```

---

## Приёмка (DoKit)

```bash
python C:\AIS\AI\Service\services\DoKit\docheck.py --name Optima --run
```

Ожидаемый результат: **12 из 12 проверок пройдены, ИТОГ: ОК**

### Чек-лист приёмки (GOVT-02 §7)
1. ✅ `Optima.exe --selftest` → код 0
2. ✅ Журнал создан в `C:\AIS\AI\Prod\logs\do\Optima\`
3. ✅ Дизайн соответствует СТАНДАРТ2 (сверка со `Show-Appl2Standard`)
4. ✅ Автотест-сценарий существует: `autotest\Optima.autotest`
5. ✅ `--autotest` → `assert_log ERROR=` пусто
6. ✅ Новая функциональность проверена ассертами
7. ✅ Регрессия: базовые функции проверены полным прогоном
8. ✅ Контракт CLI: `--version`, `--help`, `--selftest`, `--json`, `--journal-dir`, `--quiet`, `--no-topmost`, коды возврата
9. ✅ Секреты не попадают в журнал (`grep` → `***`)
10. ✅ Короткое имя `OPTIMA` зарегистрировано в `do-file-mapping.md`
11. ✅ Документация в тройном формате: `.md` + `.html` + `.pdf`
12. ✅ Карточка в реестре заполнена (после registry_gen build)

---

## Архитектура

### Проект: `C:\AIS\AI\Prod\scripts\Optima-CS\`
| Файл | Назначение |
|------|------------|
| `Optima.csproj` | Проект .NET 6 WPF (WinExe, single-file) |
| `App.xaml` | Без StartupUri (контракт СТАНДАРТ3) |
| `App.xaml.cs` | CLI контракт: --version/--help/--selftest до создания окна |
| `MainWindow.xaml` | WPF UI (СТАНДАРТ2 дизайн) |
| `MainWindow.xaml.cs` | Журнал, ротация, автотест с ассертами, логика Optima |
| `Models.cs` | Модели данных: LlmModel, LlmCatalog |
| `AvailabilityChecker.cs` | Live HTTP-проверка доступности моделей |
| `Recommender.cs` | Движок оценки: ValueScore, OvernightScore, QualityScore |

### Зависимости
- .NET 6.0 (Windows)
- `System.Text.Json` (встроен)
- `System.Net.Http` (встроен)

---

## Связанные артефакты

| Артефакт | Путь |
|----------|------|
| Исходный код | `C:\AIS\AI\Prod\scripts\Optima-CS\` |
| Исполняемый файл | `C:\AIS\AI\Prod\scripts\Optima.exe` |
| Сценарий автотеста | `C:\AIS\AI\Prod\scripts\autotest\Optima.autotest` |
| Журналы | `C:\AIS\AI\Prod\logs\do\Optima\` |
| Документация (md) | `C:\AIS\AI\Prod\docs\services\Optima.md` |
| Документация (html) | `C:\AIS\AI\Prod\docs\services\Optima.html` |
| Документация (pdf) | `C:\AIS\AI\Prod\docs\services\Optima.pdf` |
| Короткое имя | `C:\AIS\AI\Prod\docs\do-file-mapping.md` |
| Реестр сервисов | `C:\AIS\AI\Service\docs\services-registry.md` |

---

## История изменений

| Дата | Версия | Изменения |
|------|--------|-----------|
| 2026-10-20 | 1.0.0 | Перевод на контракт СТАНДАРТ3 (GOVT-02): CLI, журнал, автотест с ассертами, тройной формат документации. Пилот по эталону Show-TestMsg. |

---

## Поддержка

При обнаружении проблем:
1. Проверить журнал: `C:\AIS\AI\Prod\logs\do\Optima\tech_journal_*.log`
2. Запустить самопроверку: `Optima.exe --selftest`
3. Запустить полный автотест: `Optima.exe --autotest "C:\AIS\AI\Prod\scripts\autotest\Optima.autotest" --json`
4. Проверить приёмку: `python C:\AIS\AI\Service\services\DoKit\docheck.py --name Optima --run`