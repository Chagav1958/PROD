# SetupSecrets — Настройка секретов

## Назначение

Диалоговое окно для управления секретами проекта AIS: пароли Sybase, VSS, Jira, OpenCode API, EWS (Exchange) и токены MCP. Значения сохраняются в защищённые хранилища вне репозитория.

**Контракт:** СТАНДАРТ3 (GOVT-02) — жизненный цикл ДО.
**Короткое имя:** `SETUPSEC`
**Исполняемый файл:** `C:\AIS\AI\Prod\scripts\Setup-Secrets.exe`

---

## Контракт командной строки

| Флаг | Назначение |
|------|------------|
| `--version` | Версия и дата сборки |
| `--help` | Справка по флагам |
| `--selftest` | Проверка себя (окно строится, элементы на месте) без интерактива |
| `--autotest <файл>` | Прогон сценария автотеста |
| `--journal-dir <каталог>` | Переопределить каталог журналов |
| `--json` | Машиночитаемый вывод (JSON Lines) |
| `--quiet` | Не показывать журнал в консоли |
| `--no-topmost` | Не поднимать окно поверх (для автотестов) |

**Коды возврата:** 0 — успех, 1 — ошибка, 2 — аргументы, 3 — отказ, 4 — не прошёл `--selftest`, 5 — таймаут.

---

## Журнал

- **Каталог:** `C:\AIS\AI\Prod\logs\do\SetupSecrets\`
- **Файл:** `tech_journal_<ГГГГММДД>_<ЧЧММСС>.log`
- **Формат:** `[ЧЧ:ММ:СС.ммм] [УРОВЕНЬ] сообщение`
- **Уровни:** `DEBUG`, `INFO`, `CLICK`, `AUTOTEST`, `WARN`, `ERROR`
- **Ротация:** последние 5 файлов
- **JSON Lines:** при флаге `--json` — параллельный `.jsonl` файл

**Обязательные записи при запуске:**
- `Window constructed`
- `EXE path: <AppContext.BaseDirectory>`
- `Args: <аргументы командной строки>`
- `Loaded <N> rows` (количество загруженных секретов)

**Секреты:** в журнале маскируются как `pwd=***`.

---

## Автотест

Сценарий: `C:\AIS\AI\Prod\scripts\autotest\SetupSecrets.autotest`

**Этапы:**
1. **Открытие** — проверка конструктора окна, наличия всех элементов, записей в журнале.
2. **Новая функциональность** — заполнение всех полей, проверка текстов, сохранение, проверка записей о сохранении.
3. **Регрессия** — изменение размера окна, проверка базовых элементов, код выхода 0.

**Команды:** `log`, `wait`, `click`, `set_text`, `set_pwd`, `resize`, `close`.
**Ассерты:** `assert_visible`, `assert_text`, `assert_log`, `assert_file`, `assert_exit`.
**Трасса:** `autotest_trace.json` в каталоге журнала.

---

## Хранилища секретов

| Хранилище | Путь | Что хранит |
|-----------|------|------------|
| `.local_secrets.json` | `C:\AIS\AI\Prod\config\.local_secrets.json` | Sybase, VSS, Jira, OpenCode API (зашифровано DPAPI) |
| `credentials.env` | `%USERPROFILE%\.config\ews-mcp\credentials.env` | EWS (Exchange) — URL, email, логин, пароль |
| `ais-secrets` | `%USERPROFILE%\.ais-secrets\opencode\` | Jira PAT-токен, Confluence пароль, Google API-ключ |

**Шифрование:** DPAPI (CurrentUser) с энтропией `AIS.Secrets.2026`. Расшифровка работает только на том же компьютере под тем же пользователем.

---

## Интерфейс

Окно без стандартной рамки (`WindowStyle=None`, `AllowsTransparency=True`), скруглённые углы, тень. Верхняя панель — перетаскивание, двойной клик — максимизация. Кнопки: «Проверить», «Сохранить», «Отмена».

**Вкладки:**
- **Sybase** — пароль
- **VSS** — логин, пароль, Master Key
- **Jira** — API Token, Token
- **OpenCode API** — пароль
- **EWS (Exchange)** — сервер URL, email, логин, пароль
- **OpenCode / MCP (вне Git)** — Jira PAT-токен, Confluence пароль, Google API-ключ

---

## Сборка

```powershell
cd C:\AIS\AI\Prod\scripts\SetupSecrets
# Закрыть запущенный экземпляр перед сборкой
Get-Process Setup-Secrets -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Milliseconds 400

dotnet publish -c Release -r win-x64 --self-contained false -p:PublishSingleFile=true
# Результат: bin\Release\net6.0-windows\win-x64\publish\Setup-Secrets.exe
# Скопировать в C:\AIS\AI\Prod\scripts\Setup-Secrets.exe (старый → .bak_<дата>)
```

---

## Проверка приёмки (DoKit)

```powershell
python C:\AIS\AI\Service\services\DoKit\docheck.py --name SetupSecrets --run
```

Ожидаемый результат: **ПРОЙДЕНО: 12 | НЕ ПРОЙДЕНО: 0**, ИТОГ: ОК.

---

## Ссылки

- Спецификация СТАНДАРТ3: `C:\AIS\AI\Service\docs\govt\02-standart-do.md`
- Эталон реализации: `C:\AIS\AI\Prod\scripts\Show-TestMsg-CS\`
- Реестр сервисов: `C:\AIS\AI\Service\docs\services-registry.md`