# KATALOG context — сервис поиска контекста (документация + код) со строгим режимом

> Спека SDD. Задача: KATALOG-CONTEXT. Дата: 16.10.2026. Проект: `C:\AIS\AI\Prod\services\Katalog`.
> Статус согласования: **предложена** (ожидается добро оператора).

## Цель

Добавить в CLI KATALOG команду `katalog context` — сервис поиска контекста для
LLM-агентов и разработчика: подобрать релевантные фрагменты (документы, код, тексты)
по запросу, в двух режимах источников и с опцией строгого (точного) поиска.

## Источники (по ответам оператора 16.10.2026)

1. **Документация** — индекс `catalog.db` (`doc` + FTS5 `doc_fts`): md/html/htm/txt/pdf/docx/xlsx/chm.
   Быстро, релевантность по bm25, фильтры актуальности.
2. **Код и вообще всё** — документация из индекса + живой обход файловой системы
   `C:\AIS\AI` по кодовым/текстовым расширениям (`.cs`, `.py`, `.sql`, `.bat`, `.cmd`,
   `.ps1`, `.json`, `.jsonc`, `.xml`, `.yml`, `.yaml`, `.toml`, `.cfg`, `.ini`, `.js`, `.ts`, `.tsx`, `.jsx`, `.pb`, `.sr*`, `.txt`) —
   потому что в индексе кода нет (проверено 16.10.2026: в `doc` только документация).

## Требования

- **R1.** Команда `katalog context <запрос...> [--docs|--all] [--limit N]`.
  По умолчанию режим `docs` (только индекс документации). `--all` — документация
  из индекса + живой поиск по коду/текстам ФС.
- **R2.** Опция `--exact "<фраза>"` — строгий дословный поиск: в индексе — точное
  вхождение фразы (LIKE `%фраза%`, без морфологии, префиксов и гибрида); в файлах —
  подстрока в строке. Регистр — без учёта регистра.
- **R3.** Опция `--path <путь>` — строгое ограничение области: в режиме `docs` —
  фильтр по префиксу `full_path`; в режиме `all` — обход только указанной папки
  (файла). Путь должен существовать, иначе понятная ошибка и код возврата ≠ 0.
- **R4.** Выдача: для каждого совпадения — источник (`индекс`/`файл`), заголовок
  (для кода — имя файла), полный путь, фрагмент (для индекса — snippet с «…»;
  для кода — строка с номером строки и ±2 строки контекста), счётчик найденного.
  `--limit N` ограничивает выдачу (по умолчанию 20, максимум 200).
- **R5.** Обход ФС в режиме `all` исключает: `ExcludedDirs` сканера (`bin`, `obj`,
  `node_modules`, `.venv`, `venv`, `__pycache__`, `.git`, `.vs`, `.idea`, `.vscode`,
  `packages`, `site-packages`, `dist-info`, `env`, `.hg`, `.svn`, `.pytest_cache`,
  `chm_cache`, `*.egg-info`), собственный кэш `data\descriptions`, папки `Temp`
  и `Logs` по имени; файлы >1 МБ читаются через `DescriptionCache.ReadTextSmart`
  с ограничением байт (без падения на любой кодировке).
- **R6.** Сборка `Katalog.sln -c Release` — 0 ошибок; существующие команды
  (`search`, `embed`, `graph`, `update`, ...) не изменяют поведение (регресс — 0).
- **R7.** Документация в тройном формате: раздел «context» в
  `C:\AIS\AI\Prod\services\Katalog\README.md` и в
  `C:\AIS\AI\Prod\docs\katalog-v1.2-polnaya-dokumentaciya.md` (+ .html, .pdf через
  `C:\AIS\AI\Prod\scripts\Convert-Docs.ps1`).

## Сценарии приёмки

- **S1:** WHEN `katalog context "инкрементальное сканирование" --limit 5` THEN выдаётся
  до 5 документов из индекса с заголовком, полным путём и snippet, код возврата 0.
- **S2:** WHEN `katalog context "ReadTextSmart" --all --limit 10` THEN помимо документов
  из индекса найдены строки в `.cs`-файлах с именем файла, номером строки и контекстом ±2.
- **S3:** WHEN `katalog context --exact "EnsureVec(out string error)" --all` THEN
  выдаются только файлы, содержащие дословно эту фразу (в т.ч. `Db.cs`), без
  морфологических/префиксных расширений.
- **S4:** WHEN `katalog context "поиск" --path C:\AIS\AI\Prod\services\Katalog` THEN
  совпадения ограничены указанной папкой (и в индексе, и в обходе ФС).
- **S5:** WHEN указан несуществующий `--path` THEN выводится понятное сообщение
  об ошибке и код возврата ≠ 0 (ничего не ищется).
- **S6:** WHEN запрос не дал совпадений THEN выводится «Совпадений нет», код 0.
- **S7:** WHEN выполнена сборка и прогон `search`/`embed --limit 1`/`graph stats`
  THEN команды работают как до изменения (регрессии нет).
- **S8:** WHEN нужен дословный поиск по документам индекса (`--exact` в режиме
  `docs`) THEN метод `Db.SearchStrict` применяет точный LIKE с экранированием
  спецсимволов и фильтром актуальности (is_current/is_noise/is_archived).

## Затронутые объекты

| Файл | Изменение |
|---|---|
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\ContextSearch.cs` | **новый** — логика поиска контекста (индекс + живой обход ФС) |
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Db.cs` | новый публичный метод `SearchStrict` (точный substring по `doc`) |
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\Program.cs` | `"context" => Context(args)` + метод `Context` + строка в `Usage()` |
| `C:\AIS\AI\Prod\services\Katalog\README.md` | раздел «context» (+ html, pdf) |
| `C:\AIS\AI\Prod\docs\katalog-v1.2-polnaya-dokumentaciya.md` | раздел «context» (+ html, pdf) |

## Вне области

- HTTP/MCP-сервер контекста (только CLI-команда в этом этапе).
- Индексация кода в `doc_fts` / эмбеддинги кода (кандидат следующего этапа).
- WPF-интерфейс команды.
- Автодополнение и релевантность по векторам для кода.

## Критерии готовности

- [ ] `dotnet build C:\AIS\AI\Prod\services\Katalog\Katalog.sln -c Release` — 0 ошибок.
- [ ] S1–S6 прогнаны фактически, результаты зафиксированы в ответе и в знании MCP.
- [ ] S7 (регрессия) — зелёный.
- [ ] README + полная документация обновлены в тройном формате (md+html+pdf).
- [ ] Знание `ais-catalog` сохранено (итог, ловушки, точка возобновления).
- [ ] `C:\AIS\AI\Prod\docs\katalog-stage3-resume.md` обновлён (строка этапа).

## Исполняемые проверки

    ```check file S1 path=C:\AIS\AI\Prod\services\Katalog\Katalog.Core\ContextSearch.cs expect=exists
    ```
    ```check file S2 path=C:\AIS\AI\Prod\services\Katalog\Katalog.Core\ContextSearch.cs expect=contains:SearchFiles
    ```
    ```check file S3 path=C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\Program.cs expect=contains:Context(args)
    ```
    ```check file S8 path=C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Db.cs expect=contains:SearchStrict
    ```
