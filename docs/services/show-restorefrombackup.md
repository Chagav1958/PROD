# Show-RestoreFromBackup — восстановление файлов из бэкапов

**Версия:** 1.0.0 (2026-10-20, STANDART3)  
**Короткое имя:** `RSTBAK`  
**Проект:** AIS / GOVT-02 (СТАНДАРТ3)

---

## Назначение

Диалоговое окно для восстановления критически важных файлов проекта AIS из резервных копий. Сканирует заданный список файлов, проверяет их наличие, ищет отсутствующие в известных папках бэкапов и восстанавливает по требованию пользователя.

---

## Контракт командной строки (СТАНДАРТ3 §3)

| Флаг | Назначение |
|------|------------|
| `--version` | Показать версию и дату сборки |
| `--help` | Показать справку |
| `--selftest` | Самотест: окно строится, элементы на месте (код 0 или 4) |
| `--autotest <файл>` | Прогон сценария автотеста |
| `--journal-dir <каталог>` | Переопределить каталог журналов |
| `--json` | Машиночитаемый вывод (JSON Lines) |
| `--quiet` | Не показывать окно (только логи) |
| `--no-topmost` | Не поднимать окно поверх (для автотестов) |

**Коды возврата:**
- `0` — успех
- `1` — ошибка выполнения
- `2` — ошибка аргументов
- `3` — отказ (guard)
- `4` — не прошёл `--selftest`
- `5` — таймаут

---

## Примеры запуска

```cmd
Show-RestoreFromBackup.exe --version
Show-RestoreFromBackup.exe --help
Show-RestoreFromBackup.exe --selftest
Show-RestoreFromBackup.exe --autotest C:\AIS\AI\Prod\scripts\autotest\Show-RestoreFromBackup.autotest --journal-dir C:\Temp\logs
Show-RestoreFromBackup.exe --json --quiet
```

---

## Интерфейс

### Основные элементы

| Элемент | Имя (x:Name) | Назначение |
|---------|--------------|------------|
| Таблица файлов | `dgFiles` | Список файлов со статусами (OK / MISS / RESTORED) |
| Поле поиска | `txtSearch` | Фильтр по имени файла или статусу |
| Сводка | `lblSummary` | «Всего: N | Отсутствует: M | Восстановлено: K» |
| Прогресс-бар | `pbRestore` | Прогресс восстановления |
| Кнопка «Восстановить отсутствующие» | `btnRestoreMissing` | Восстановить только файлы со статусом MISS |
| Кнопка «Восстановить все» | `btnRestoreAll` | Восстановить все файлы из списка |
| Кнопка «Закрыть» | `btnCancel` | Закрыть окно |

### Горячие клавиши / действия заголовка

- Перетаскивание за заголовок — перемещение окна
- Двойной клик по заголовку — развёрнуть/свернуть
- Кнопки заголовка: `━` (свернуть), `☐` (развернуть), `✕` (закрыть)

---

## Логика работы

1. **При запуске** — определяется корень проекта (по наличию `opencode.jsonc`), сканируется список из 39 критически важных файлов.
2. **Статусы:**
   - `OK` — файл на месте
   - `MISS` — файл отсутствует, ищется в бэкапах
   - `RESTORED` — файл успешно восстановлен
3. **Папки бэкапов (поиск):**
   - `archives\SNAPSHOT`
   - `Restore`
   - `Restore\OLD`
   - `archives\FIX`
   - `archives\opencode_backup`
   - `archives\powershell_backup`
4. **Восстановление** — копирование из найденного бэкапа в целевую папку с созданием директорий при необходимости.

---

## Журналирование (СТАНДАРТ3 §5)

**Каталог:** `C:\AIS\AI\Prod\logs\do\Show-RestoreFromBackup\` (переопределяется `--journal-dir`)

**Файл:** `tech_journal_<ГГГГММДД>_<ЧЧММСС>.log`

**Формат:** `[ЧЧ:ММ:СС.ммм] [УРОВЕНЬ] сообщение`

**Уровни:** `DEBUG`, `INFO`, `CLICK`, `AUTOTEST`, `WARN`, `ERROR`

**Обязательные записи при запуске:**
- `Window constructed`
- `EXE path: <путь>`
- `Args: <аргументы>`
- `Loaded 39 rows`

**Ротация:** последние 5 файлов (файл закрывается перед удалением).

**JSON Lines** при флаге `--json`: `{ts, level, ev, msg}`

**Секреты:** пароли маскируются как `pwd=***`.

---

## Автотест (СТАНДАРТ3 §4)

**Сценарий:** `C:\AIS\AI\Prod\scripts\autotest\Show-RestoreFromBackup.autotest`

**3 этапа:**
1. **Открытие** — проверка видимости элементов, количества строк, сводки
2. **Новая функциональность** — фильтр поиска, восстановление отсутствующих
3. **Регрессия** — базовые функции (закрытие)

**Команды:** `log`, `wait`, `click`, `set_search`, `resize`, `close`

**Ассерты:** `assert_visible`, `assert_text`, `assert_rows`, `assert_log`, `assert_file`, `assert_exit`

**Трасса:** `autotest_trace.json` в каталоге журнала.

---

## Документация (тройной формат)

| Формат | Путь |
|--------|------|
| Markdown | `C:\AIS\AI\Prod\docs\services\Show-RestoreFromBackup.md` |
| HTML | `C:\AIS\AI\Prod\docs\services\Show-RestoreFromBackup.html` |
| PDF | `C:\AIS\AI\Prod\docs\services\Show-RestoreFromBackup.pdf` |

Конвертация: `powershell -NoLogo -File C:\AIS\AI\Prod\scripts\Convert-Docs.ps1 -DocsDir <временный_каталог>`

---

## Короткое имя

Зарегистрировано в `C:\AIS\AI\Prod\docs\do-file-mapping.md`:

```
RSTBAK  Show-RestoreFromBackup  C:\AIS\AI\Prod\scripts\Show-RestoreFromBackup.exe
```

---

## Сборка

```cmd
cd C:\AIS\AI\Prod\scripts\Show-RestoreFromBackup-CS
dotnet publish -c Release -r win-x64 --self-contained false -p:PublishSingleFile=true
copy bin\Release\net6.0-windows\win-x64\publish\Show-RestoreFromBackup.exe C:\AIS\AI\Prod\scripts\Show-RestoreFromBackup.exe
```

Старый exe сохраняется как `.bak_<дата>`.

---

## Приёмка (DoKit)

```cmd
python C:\AIS\AI\Service\services\DoKit\docheck.py --name Show-RestoreFromBackup --run
```

Ожидаемый результат: **12 из 12, ИТОГ ОК**.