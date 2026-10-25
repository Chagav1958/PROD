# KATALOG-FULLTEXT — индексация полного текста документов

> Спека SDD. Задача: KATALOG-FULLTEXT. Дата: 19.10.2026.
> Статус согласования: **принята (19.10.2026)** — вариант A реализован, S1–S8 прогнаны.

## Цель

Сделать поиск KATALOG сопоставимым с Confluence: искать **по тексту документа**, а не
только по заголовку и описанию. Сейчас `doc_fts` = `fts5(key, title, description)`,
полного текста в индексе нет, а у выгруженных Confluence-HTML нет ни `<title>`, ни `<h1>` —
поэтому `tur_risk`, лежащий в теле страницы, не находится (0 результатов).

## Исходные данные (замер 19.10.2026)

| Факт | Значение |
|---|---|
| `doc_fts` | `fts5(key, title, description)` — тела нет |
| Таблица с телом | отсутствует |
| Векторный индекс | `DocText(title, name, description)` — тоже без тела |
| Wiki-доки с осмысленным заголовком | 117 из 1964 (6%) |
| Доки с описанием > 60 символов | 9 050 из 91 475 (10%) |
| `.html` в живом поиске (`CodeExt`) | отсутствует |
| `tur_risk` в файлах wiki | есть в 4 файлах, в индексе — нет |

Готовый образец экстрактора уже есть в проекте:
`C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.JiraAttach\Program.cs` (`ExtractText`,
`AppendXmlText`, `Decode`) — XLSX/XLSM/DOCX через `ZipArchive`+`XmlReader`,
PDF — эвристика по потокам, без внешних библиотек.

## Требования

- **R1. Колонка тела документа.** Добавить в `doc` колонку `body TEXT NOT NULL DEFAULT ''`
  (миграция `EnsureColumn`, идемпотентно).
- **R2. FTS по телу.** Пересоздать `doc_fts` как `fts5(key, title, description, body)`;
  триггеры `doc_fts_insert/update/delete` включить в `body`. Старые триггеры удалить
  перед пересозданием (иначе останутся с прежним набором колонок).
- **R3. Извлечение текста при сканировании.** Новый `TextExtractor` в `Katalog.Core`
  (портируется из `N4.JiraAttach`, без внешних зависимостей):
  - `.html/.htm` — снять теги, декодировать HTML-сущности, нормализовать пробелы;
  - `.md/.txt/.csv` — `ReadTextSmart` (BOM → UTF-8 → CP1251);
  - `.pdf` — эвристика по потокам (`(...)` и hex-строки);
  - `.docx/.xlsx/.xlsm` — `ZipArchive` + `XmlReader` (как в образце);
  - `.xls/.doc` — грубое извлечение строк (Latin1 + CP1251);
  - `.chm` — как сейчас (заголовок), тело не требуется.
- **R4. Ограничение объёма.** В `body` писать не более **N символов** (по умолчанию
  100 000) — защита от гигантских HTML (421 КБ и больше). Полный файл не хранить.
- **R5. Запись в БД.** `Scanner.AddFile` заполняет `Doc.Body`; `Db` пишет `body` в
  `doc` при вставке/обновлении; триггер переносит в FTS.
- **R6. Переиндексация.** `katalog update --full` заполняет `body` для всех документов;
  инкрементальный `update` — только для изменённых файлов (по `updated_at`/размеру).
- **R7. Векторный индекс — по телу.** `Db.DocText` дополнить `body`, чтобы семантический
  поиск тоже работал по содержимому (с тем же лимитом N).
- **R8. Живой поиск — HTML.** Добавить `.html`, `.htm`, `.xhtml` в
  `ContextSearch.CodeExt` (чтобы wiki-страницы находились и без индекса).
- **R9. Заголовки Confluence.** `DescriptionCache.ExtractHtmlDescription`: если нет
  `<h1>`/`<title>` — брать `og:title`, затем заголовок из хлебных крошек, затем
  осмысленный текст первого абзаца; имя файла — только как последний вариант.
- **R10. Точная фраза с подчёркиванием.** Для запросов с `_` (например `tur_risk`)
  добавлять вариант точного поиска подстроки (`LIKE`) в `FtsAttempts`, чтобы не терять
  составные идентификаторы при разбиении токенизатором на `tur`+`risk`.
  *Доработка 19.10.2026 (замечание пользователя):* строгий режим `context --exact`
  ищет фразу **целым словом** (`PhraseMatch.cs`; граница — не буква/цифра/`_`):
  `tur_risk` не находит `tur_risks`/`tur_risk2type`, но находит `dbo.tur_risk`.
  Простой поиск (без `--exact`) остаётся подстрочным.
- **R11. Совместимость.** Существующие команды (`search`, `context`, `embed`, `graph`,
  `domains`, `update`, `stats`) работают как прежде; при пустом `body` поиск ведёт себя
  как раньше.
- **R12. Размер БД.** Учесть рост `catalog.db`: `body` до N символов × ~91 тыс. документов.
  Ожидаемая оценка — в отчёте; при превышении порога (например +1,5 ГБ) уменьшить N
  или хранить тело только для актуальных документов (`is_current=1`).

## Сценарии приёмки

- **S1:** WHEN выполнен `katalog update --full` THEN у документов с текстом `body`
  непустой; у `.html` из `data\wiki` — содержит текст страницы.
- **S2:** WHEN `katalog search "tur_risk"` THEN находятся wiki-страницы, содержащие это
  слово в теле (в частности `966532453`), а не только `tur_policy`/`risk_list2002`.
- **S3:** WHEN `katalog context "tur_risk" --all` THEN wiki-страницы находятся и живым
  поиском (`.html` добавлен в `CodeExt`).
- **S4:** WHEN открыт заголовок wiki-страницы THEN он осмысленный (не `966532453`),
  доля осмысленных заголовков у wiki-доков выросла (было 6%).
- **S5:** WHEN `katalog search "tur_risk" --semantic` THEN результат по телу документа
  (вектор построен с учётом `body`).
- **S6:** WHEN выполнен повторный `update` без изменений THEN `body` не перезаписывается
  (инкрементальность), код 0.
- **S7:** WHEN измерен размер `catalog.db` до/после THEN рост в пределах отчёта R12.
- **S8:** WHEN прогнаны `search/context/embed/graph/domains/stats` THEN регрессии нет.

## Затронутые объекты

| Объект | Изменение |
|---|---|
| `Katalog.Core\TextExtractor.cs` | **новый**: извлечение текста (html/pdf/docx/xlsx/xls/doc/md/txt/csv) |
| `Katalog.Core\Db.cs` | колонка `body`, пересоздание `doc_fts` (+body), триггеры, `DocText` с body, запись body |
| `Katalog.Core\Scanner.cs` | заполнение `Doc.Body` в `AddFile` |
| `Katalog.Core\Model.cs` | поле `Body` у `Doc` |
| `Katalog.Core\DescriptionCache.cs` | улучшение извлечения заголовка HTML (og:title/крошки) |
| `Katalog.Core\ContextSearch.cs` | `.html/.htm/.xhtml` в `CodeExt`; точная фраза с `_` |
| `Katalog.Core\KatalogConfig.cs` | лимит N символов тела (настройка) |
| `Katalog.Cli\Program.cs` | при необходимости — ключ `--body-limit` (опц.) |

## Вне области

- OCR сканированных PDF (изображения) — не делаем.
- Хранение полного текста без лимита.
- Переработка UI (кроме отображения фрагмента — по возможности без изменений).
- Извлечение текста из `.chm` целиком (только заголовок, как сейчас).
- Внешние библиотеки (PdfPig/OpenXml) — не подключаем, используем порт `N4.JiraAttach`.

## Критерии готовности

- [x] `dotnet build Katalog.sln -c Release` — 0 ошибок.
- [x] `update --full` заполнил `body`; размер БД измерен и в пределах R12
      (190 → 389 МБ без векторов; 519 МБ после embed — итог +330 МБ при пороге 1,5 ГБ).
- [x] S1–S8 прогнаны фактически, результаты зафиксированы
      (`tasks\KATALOG-FULLTEXT\Describe\отчёт_приёмки_KATALOG-FULLTEXT.md`).
- [x] Регрессия `search/context/embed/graph/domains/stats` — зелёная (все код 0;
      `spec_check` OK=3 FAIL=0).
- [x] Документация обновлена (md+html+pdf): `docs\services\katalog.*` §16.
- [x] Знание `ais-catalog` сохранено (итог #557 + ловушки + точка возобновления).

## Исполняемые проверки

    ```check file S1 path=C:\AIS\AI\Prod\services\Katalog\Katalog.Core\TextExtractor.cs expect=exists
    ```

    ```check file S2 path=C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Db.cs expect=contains:body
    ```

    ```check file S3 path=C:\AIS\AI\Prod\services\Katalog\Katalog.Core\ContextSearch.cs expect=contains:.html
    ```

## Риски и ловушки

- **Триггеры FTS.** `CREATE TRIGGER IF NOT EXISTS` не обновит существующие триггеры —
  их нужно `DROP TRIGGER` перед пересозданием, иначе `body` не попадёт в FTS.
- **Пересоздание FTS.** `doc_fts` создаётся `IF NOT EXISTS` — при смене набора колонок
  таблицу нужно пересоздать (`DROP TABLE doc_fts` + `CREATE`), затем переиндексировать.
- **Кодировки.** HTML из Confluence — UTF-8; `.xls/.doc` — бинарные; использовать
  `ReadTextSmart`/`Decode` из образца.
- **Гигантские файлы.** Лимит N обязателен (421 КБ HTML и больше).
- **Рост БД.** См. R12 — измерить до/после, при необходимости ограничить `is_current=1`.

## Точка возобновления (для новой сессии)

1. **Knowledge First:** `ais-catalog_search_knowledge("KATALOG-FULLTEXT")`,
   `ais-catalog_search_knowledge("tur_risk")` (знание #554 — диагностика).
2. Шаг 1: `TextExtractor` (порт из `N4.JiraAttach`) + юнит-проверка на
   `C:\AIS\AI\Prod\NEXT\NEXT4\data\wiki\966532453.html` (должен вернуть текст с `tur_risk`).
3. Шаг 2: схема БД (`body`, пересоздание FTS, триггеры) + запись в `Scanner`.
4. Шаг 3: `update --full` + замер размера БД.
5. Шаг 4: `.html` в `CodeExt`, заголовки Confluence, точная фраза с `_`.
6. Шаг 5: S1–S8 + документация + знания.
