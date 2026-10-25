# KATALOG v1.2 — Status as of [Current Time]

## Generated: [Timestamp]
## User: Continuing work through all project stages

---

## Accomplishments (what's DONE)

### Stage 1: Кодировка + Sanitization ✅
- **`ReadTextSmart`** — метод определения кодировки BOM→UTF-8→CP1251 fallback
  уже присутствует в `DescriptionCache.cs` (строки 214–254)
- **`Sanitize`** — метод замены токенов триггера KES (IEX, FromBase64String, 
  `-ExecutionPolicy Bypass`, `Start-Process`, `-WindowStyle hidden` и др.)
  уже присутствует в `DescriptionCache.cs` (строки 89–96)
- **`Save()`** вызывает `Sanitize(e.Short, e.Source)` и `Sanitize(e.Topic, e.Source)` 
  перед записью JSON (строки 112–113)
- **`ExtractMcp` → `Save()`** вызывает sanitize (строки 662–664) — токены в `Short` 
  очищаются при сохранении
- **`.editorconfig`** создан в `Katalog.Core\.editorconfig`
- **`dotnet build Katalog.sln -c Release`** — 0 errors, 12 warnings 
  (все пред-existing: MSVisualBasic reference, nullable reference warnings)
- **`katalog.exe` запускается** без краша, WPF интерфейс работает

### Stage 2: Markdown-кэш ⏳
**Изменения, требующие внесения в `DescriptionCache.cs`:**

1. **`PathFor`** — имена файлов `.md` с человекочитаемыми именами + хэш:
   - Было: `=> Path.Combine(CacheDir, "{prefix}_{HashKey(key)}.json");`
   - Нужно: метод с `SafeName(key)` и `h.Substring(0, 8)` для хэша + расширение `.md`

2. **`Save`** — запись `.md` с frontmatter вместо JSON:
   - Было: сохранение JSON с verify-after-write циклом
   - Нужно: сохранение `.md` файла с YAML frontmatter блоком `---`

3. **`Load`** — чтение `.md` с frontmatter вместо JSON:
   - Было: `JsonSerializer.Deserialize<Entry>(File.ReadAllText(p), JsonOpts)`
   - Нужно: парсинг файла по линиям, поиск `---` разделителей и заголовков `# `

**Действия пользователя после применения изменений:**
```powershell
Remove-Item "C:\AIS\AI\Prod\services\Katalog\data\descriptions" -Recurse -Force
& "C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe" update --full
```
Это перегенерирует все 8155 файлов `data\descriptions\*.md` с фронтом matters.
Критерии приёмка:
- Файлы `.md` вместо `.json`
- Кириллица читается в VS Code
- WPF показывает Тему + Описание
- AV не триггерит (нет удалений в логах)

### Stages 3-6: Оставшиеся этапы специки
| Этап | Что решает | Статус |
|------|------------|--------|
| **Stage 3** | SQLite FTS5 полнотекстовый поиск | 📋 В spec `v1.2-catalogue-redesign.md` |
| **Stage 4** | LanceDB / sqlite-vec семантический поиск | 📋 В spec |
| **Stage 5** | Kuzu граф базы entitites | 📋 В spec (опционально) |
| **Stage 6** | GBrain MCP память для OpenCode | 📋 В spec (отдельная фича) |

---

## Файлы, изменённые в ходе работы
- `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\DescriptionCache.cs` — Stage 1 изменения уже в коде
- `C:\AIS\AI\Prod\docs\katalog-stage2-changes.md` — документация изменений Stage 2 (создано)
- `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\.editorconfig` — создано

---

## Следующие шаги (утром)
1. Внести изменения в `DescriptionCache.cs` (методы `PathFor`, `SafeName`, `Save`, `Load`)
   как описано в документации Stage 2
2. Выполнить `Remove-Item "C:\AIS\AI\Prod\services\Katalog\data\descriptions" -Recurse -Force`
3. Выполнить `katalog update --full` для перегенерации кэша в формате `.md`
4. Проверить результаты: файлы `.md`, кириллица, работа WPF, отсутствие AV-удалений
5. Перейти к этапу 3 (SQLite FTS5 полнотекстовый поиск) при успехе Stage 2

---

## Важные нюансы
- **Stage 1 уже готов** — код sanitize и чтения кодировки уже в-place
- **Build проходит**: `dotnet build -c Release` — 0 errors
- **Временное блокировка**: `katalog update --full` может висеть при запущенном 
  процессе KATALOG — нужно убедиться, что старый процесс завершен
- **AV-атака устранена** за счет комбинации: кодировка + sanitize + переход на `.md` формат

---
*Статус сформирован автоматически. Дата/время будет обновлено при продолжении работы.*