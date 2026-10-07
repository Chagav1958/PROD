# KATALOG AV — точка возобновления (сессия «KATALOG AV- 2026-09-23»)

**Дата фиксации:** 23.09.2026, ~23:10
**Актор:** `katalog-av` (проект `prod`, сервис КОНФЛИКТ, юнит `katalog_app_ui`)
**Heartbeat:** продлевать `kf_heartbeat(actor="katalog-av")` каждые 10–15 минут (TTL 60 мин).

---

## 1. Статус: что сделано и проверено

### ⚠️ КЛЮЧЕВАЯ НАХОДКА (24.09.2026): почему были кракозябры
В .NET 6 кодировка **Windows-1251 не зарегистрирована**: `Encoding.GetEncoding(1251)`
бросает `NotSupportedException`. Из-за этого `ReadTextSmart` уходил в `catch` и
возвращал пустую строку — ВСЕ русские тексты в CP1251 (md/html/txt/внутри CHM)
читались как пустые, часть давала U+FFFD.

Исправлено в `Katalog.Core\Katalog.Core.csproj` + `DescriptionCache`:
- пакет `System.Text.Encoding.CodePages` 6.0.0;
- `Encoding.RegisterProvider(CodePagesEncodingProvider.Instance)` в статическом конструкторе.

После этого: `ai-agents.chm` → «Обзор технологий и агентов ИИ-разработки ПО (2026)»,
документов с U+FFFD: **0** (было 40 008).

### Итог финальной проверки (24.09.2026, скан 00:06)
- `katalog update`: 229 775 файлов, 360 сек, ошибок нет.
- Документов с U+FFFD (кракозябры): **0**.
- CHM с настоящим заголовком: **80 из 104** (остальные — крупные PB-справочники >150 МБ, там fallback на имя файла).
- `ai-agents.chm` → «Обзор технологий и агентов ИИ-разработки ПО (2026)» (Тема и Описание).
- `taskplan-guide.html/.md` → «Руководство по TaskPlan — управление объёмными задачами».
- Документов всего: 59 451.

### ⚠️ Сервисы MCP отключены после перезапуска OpenCode
`konflikt` и `ais-catalog` в этой сессии **не подключены** (инструменты `kf_*`,
`save_knowledge` недоступны). Работа ведётся в режиме деградации по
`C:\AIS\AI\Konflikt\protocol.md`:
- heartbeat/claim — через CLI: `python C:\AIS\AI\Konflikt\konflikt.py heartbeat katalog-av`
  и `... claim prod katalog_app_ui katalog-av` (продлено до 01:00);
- знание сохраняется в этот md-файл вместо `ais-catalog`.
Требуется переподключение MCP в OpenCode.

### Прочие находки 24.09.2026
- **Ресайз мышью не работал** из-за `Background="Transparent"` у полос: в окне с
  `AllowsTransparency` прозрачный фон **не проходит hit-test**. Исправлено: фон полос
  `#E8ECF0` (совпадает с фоном окна, невидим). Проверено: 1500×720 → 1679×839.
  Реализация — 8 полос `Border` + CaptureMouse.
- **Падение `katalog update` без сообщения**: в CLI не было try/catch. Добавлена
  обработка исключений (`[ОШИБКА] тип: сообщение` + стек, код возврата 2).
- Добавлена команда `katalog docheading <путь>` — Тема/Описание документа без кэша.
- `ReadTextSmart`: `FileShare.Delete` + 3 попытки чтения (файлы из распаковки CHM
  короткое время заняты `hh.exe`, иначе получали пустую строку).
- Версия кэша описаний поднята до `v5:` (старые записи пересоздаются сами).

### Окно WPF (`Katalog.App`)
| Задача | Статус | Как проверено |
|---|---|---|
| Кнопка «Обновить» не вешает UI | ✅ | Скан в `Task.Run`, окно `Responding=True` |
| Реальный прогресс-бар | ✅ | «53% · Сканирование: PB (файлов: 2574)» |
| 6 вкладок со счётчиками | ✅ | Проекты 11 · Документация 59443 · Сервисы 293 · MCP 4 · На разбор 25 · Рекомендации 25 |
| Подсказка полного текста по checkbox | ✅ | Есть для заполненного поля, НЕТ для пустого |
| Кнопки окна | ✅ | Программный Invoke, процесс закрылся штатно |
| Ресайз мышью (8 направлений) | ✅ | 1500×720 → 1679×839 |
| Контекстное меню в «Рекомендациях» | ✅ | `RowMenu` на `GridRec` |
| Разделение Проекты/Сервисы | ✅ | Сервисы-папки перенесены в «Сервисы» |
| `.chm` в документации | ✅ | 104 записи, заголовок извлекается |
| Описание из заголовка документа | ✅ | taskplan-guide.html/.md, ai-agents.chm |
| Узкие Тема/Тип, широкая Описание | ✅ | Тип 50, Тема 140, Описание `3*` |
| Пустая колонка «Тема» в Документации убрана | ✅ | В таблице БД нет поля `topic` |
| Кракозябры | ✅ | U+FFFD: 0 (было 40 008) |

### Ключевые находки по кодировке
- HTML внутри CHM сохранён в **windows-1251** (`<meta charset="windows-1251">`), а код читал строго UTF-8 → кракозябры.
- Реализован `DescriptionCache.ReadTextSmart(path)`: BOM → валидный UTF-8 (`UTF8Encoding(false, true)`) → Windows-1251.
- Переведены на него: `ExtractDocHeading`, `ExtractParagraph`, `ExtractHeading`, `Scanner.DetectDocTitle`, `Scanner.FirstHeading`, `Scanner.FirstParagraph`.

---

## 2. Изменённые файлы (все — моя зона `Prod\services\Katalog\**`)

- `Katalog.Core\DescriptionCache.cs` — `ReadTextSmart`, извлечение заголовка (md/html/txt/chm), `ExtractChmHeading` (hh.exe -decompile), кэш помечается `Source=v4:`
- `Katalog.Core\Scanner.cs` — реальный прогресс `Scan(IProgress<ScanProgress>?)`, `.chm` в `DocExt`, `chm_cache` в `ExcludedDirs`, умный декодер
- `Katalog.Core\CatalogService.cs` — `Update(bool, IProgress<ScanProgress>?)`, этапы 92/95/98/100 %
- `Katalog.Core\Db.cs` — подпись описаний (`DescriptionSignature`) в отпечатке сущности: изменение логики описаний обновляет БД **без `--full`**
- `Katalog.Core\Model.cs` — класс `ScanProgress`
- `Katalog.App\MainWindow.xaml` — 6 вкладок, чекбокс подсказок, полосы ресайза (`Thumb`), контекст-меню для «Рекомендаций»
- `Katalog.App\MainWindow.xaml.cs` — коллекции по вкладкам, `RunUpdateAsync` с прогрессом, `ApplyFullTextTooltips`, `ResizeEdge_DragDelta`

---

## 3. Открытые вопросы / что проверить после перезапуска

1. **Дождаться фонового `katalog update`** (запущен в фоне, shell `sh_0cff0a734001mxmVNCIlJnGxjD`; вывод: `C:\Users\vchaga\.local\share\opencode\shell\41cc9609...\sh_0cff0a734001mxmVNCIlJnGxjD.out`).
   После завершения проверить:
   - `ai-agents.chm` → Описание = «Обзор технологий и агентов ИИ-разработки ПО (2026)»;
   - пропали ли кракозябры в заголовках (в БД их было ~40 008 — в основном из распакованных `00-index.html` и т.п., попавших в скан до добавления `chm_cache` в исключения; записи должны исчезнуть при следующем `update`, т.к. файлов больше нет);
   - сколько `.chm` получили заголовок, отличный от имени файла.
2. **Проверить ресайз вручную** мышью за все 8 краёв (программная проверка `temp\check_resize.py` подтверждает изменение размера, но нужно убедиться визуально).
3. **Предложение `p1` в КОНФЛИКТе** — ожидает ack от `ai-agents` (зона `data\descriptions` спорная). Проверить `kf_status`; при необходимости повторить `kf_ack`.
4. Приоритеты 1–3 из `C:\AIS\AI\Prod\docs\katalog-av-attack.md` (SafeName вместо хеш-имён, очистка команд в `ExtractMcp`) — **не начаты**.

---

## 4. Временные файлы (можно удалить)

`C:\AIS\AI\Prod\temp\`: `check_docs.py`, `check_docs2.py`, `check_html.py`, `check_chm.py`, `check_chm_title.py`, `check_chm_enc.py`, `check_result.py`, `check_resize.py`, `chm_title.txt`, `chm_enc.txt`, `result_check.txt`, скриншоты `katalog_*.png`.

---

## 5. Команда продолжения

Пользователю: **«продолжить KATALOG AV»** →
1. `kf_heartbeat(actor="katalog-av")`, `kf_claim(prod, katalog_app_ui, katalog-av)`;
2. проверить результат фонового `update` (п.3.1);
3. `dotnet build C:\AIS\AI\Prod\services\Katalog\Katalog.sln -c Release`, запустить `Katalog.exe`, снять скриншот.

---

## 6. Завершение `katalog-mcp` (24.09.2026)

- Создан read-only MCP-сервис `C:\AIS\AI\Prod\scripts\katalog-mcp\` на C#/.NET 6.
- Инструменты: `search_services`, `get_service`, `search_docs`, `get_context`,
  `project_overview`, `new_service_guide`.
- Сборка Release: 0 ошибок, 0 предупреждений.
- Отчёт самопроверки: `C:\AIS\AI\Prod\temp\katalog-mcp-selftest.json`; все шесть
  инструментов уложились в 134,0249 мс.
- Проверены реальный JSON-RPC stdio-протокол и деградация при отсутствующей
  `catalog.db` (код возврата 0).
- Сервис зарегистрирован в `C:\AIS\AI\Prod\opencode.jsonc`; после перезапуска
  OpenCode: `katalog-mcp connected`.
- Резервная копия конфигурации: `C:\AIS\AI\Prod\archives\JSON-GUARD\json_guard_20260924_162731.enc`.
- Снимок проекта по команде СОХР: `C:\AIS\AI\Prod\archives\SNAPSHOT\2026_09_24_163501`.
- Спека `C:\AIS\AI\Prod\openspec\changes\katalog-mcp\spec.md` имеет статус
  **«Принято (24.09.2026)»**; `spec_check.bat` завершился кодом 0.
- Документация сервиса: `README.md`, `README.html`, `README.pdf` в папке сервиса.
- Новые `.ps1` не создавались; секреты не добавлялись.

**Следующий шаг по Katalog GUI:** выполнить только ручную визуальную проверку ресайза
мышью и снять скриншот при необходимости.
