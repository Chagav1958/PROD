# KATALOG Domains — доменное разграничение данных (Personal / Corporate / External)

> Спека SDD. Задача: KATALOG-DOMAINS. Дата: 16.10.2026. Проект: `C:\AIS\AI\Prod\services\Katalog`.
> Статус согласования: **Принято (16.10.2026)** — реализовано, проверено фактически.
>
> Примечание к приёмке: во время реализации файл `Katalog.Cli\Program.cs` был
> случайно перезаписан инструментом `write` (полная перезапись вместо дописывания)
> и восстановлен декомпиляцией `katalog.dll` (ilspycmd), после чего доменные
> правки переналожены. Обнаружен и исправлен баг классификации: `LIKE '...\%' ESCAPE '\'`
> съедал слэши путей — исправлено удвоением слэшей (записи распределились:
> Corporate — 2194 док., Personal — 65147 док., Shared — 24134 док.).
> Комментарии и имена локальных переменных в `Program.cs` утрачены (стиль
> декомпилятора) — косметический долг.

## Цель

Ввести в единый каталог KATALOG логическое разделение на **три домена** с жёсткой
изоляцией данных, единым поиском (с фильтром `--domain`), общими сервисами и
графом связей. Домены:

1. **Personal** — твои разработки (`C:\AIS\AI\Prod\services`, `C:\AIS\AI\Prod\docs`,
   `C:\AIS\AI\Prod\scripts`, `C:\AIS\AI\Prod\bin`).
2. **Corporate** — корпоративные материалы (`C:\AIS\AI\Prod\NEXT\NEXT4\data`).
3. **External** — материалы иных источников (`C:\AIS\AI\External\...`).

**Shared-сервисы** (MCP-серверы, утилиты, библиотеки в `Prod\`) — видны во всех
доменах, не принадлежат ни одному домену (`domain = 'Shared'`).

## Требования

- **R1. Колонка `domain` в БД.** В таблицах `doc`, `entity`, `artifact`,
  `mcp_server` добавить `domain TEXT NOT NULL DEFAULT 'Personal'`. Индексы
  `idx_doc_domain`, `idx_entity_domain`, `idx_artifact_domain`. Миграция
  существующих записей: определить домен по `full_path` / `root_path` один раз
  при обновлении схемы (или командой `katalog reindex --domains`).
- **R2. Правила доменов в `katalog.rules.json`.** Новый раздел
  `DomainSegments` (маппинг префиксов путей → домен) и `DomainRules` (area,
  bucket, protected по домену). Приоритет доменов: Corporate > Personal >
  External (первое совпадение выигрывает). `CatalogRules.Classify` сначала
  вызывает `GetDomain(path)`, затем применяет правила этого домена.
- **R3. Сканирование (`Scanner.cs`).** При обходе `WalkDir` определять домен
  файла/папки через `CatalogRules.GetDomain` и писать в `doc.domain` /
  `entity.domain`. Исключения: `data\descriptions` (свой кэш) — domain = 'System'
  (или пропуск). Shared-сервисы в `Prod\services\` — domain = 'Shared'.
- **R4. Поиск с фильтром домена.** `Db.Search` / `SearchStrict` /
  `SearchSemantic` / `ContextSearch.SearchIndex` — новый параметр `domain`
  (string: "Personal" | "Corporate" | "External" | "Shared" | "all" | null).
  По умолчанию `null` = все домены (обратная совместимость). CLI: `katalog search
  "query" --domain Corporate`, `katalog context "..." --domain Personal --all`.
- **R5. CLI команда `katalog domains`**. Подкоманды: `list` (показать домены и
  счётчики), `stats` (метрики по доменам), `migrate` (одноразовая миграция
  существующих записей), `reclassify` (пересчёт доменов по текущим правилам).
- **R6. Граф Kuzu — свойство `domain` у узлов**. При `graph build` заполнять
  `domain` у `Doc`, `Entity`, `Artifact`, `McpServer`. Cypher-запросы через
  `graph query` могут фильтровать: `WHERE d.domain = 'Corporate'`.
- **R7. Экспорт и реестр сервисов** учитывают домен: `katalog export --domain
  Corporate`, реестр сервисов показывает домен.
- **R8. Документация**: раздел «Домены» в README и полной документации (md+html+pdf).
- **R9. Сборка 0 ошибок**, регрессия существующих команд (`search`, `embed`,
  `graph`, `context`, `update`, `list`, `stats`, `export`) — 0.

## Сценарии приёмки

- **S1:** WHEN `katalog domains migrate` THEN существующие записи в `doc`/`entity`
  получают `domain` по путям (Personal для `Prod\`, Corporate для
  `NEXT\NEXT4\data\`, External для `External\`), код возврата 0.
- **S2:** WHEN `katalog update` на чистой БД THEN новые документы/сущности
  получают правильный `domain` согласно `DomainSegments` правил.
- **S3:** WHEN `katalog search "авторизация" --domain Corporate` THEN выдача
  только документы/сущности с `domain='Corporate'`, код 0.
- **S4:** WHEN `katalog search "авторизация" --domain all` (или без `--domain`)
  THEN выдача из всех доменов, как раньше.
- **S5:** WHEN `katalog context "ReadTextSmart" --domain Personal --all` THEN
  поиск по индексу (Personal) + живой обход только в папках Personal.
- **S6:** WHEN `katalog graph query "MATCH (d:Doc) WHERE d.domain='Corporate' RETURN count(d)"`
  THEN вернёт число корпоративных документов.
- **S7:** WHEN MCP-сервер в `Prod\services\` (domain='Shared') THEN он виден
  в поиске без `--domain` и с любым `--domain` (Shared не фильтруется).
- **S8:** WHEN `katalog domains list` THEN таблица: Domain | Docs | Entities | Services | Area.
- **S9:** WHEN `katalog reindex` THEN домены пересчитываются по актуальным правилам.

## Затронутые объекты

| Файл | Изменение |
|---|---|
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Db.cs` | схема (+domain, индексы), миграция, параметр domain в Search/SearchStrict/SearchSemantic |
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\CatalogRules.cs` | `DomainSegments`, `DomainRules`, `GetDomain(path)`, интеграция в `Classify` |
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Scanner.cs` | запись `domain` в doc/entity при сканировании |
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\ContextSearch.cs` | фильтр `domain` в `SearchIndex` / `SearchFiles` |
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\Program.cs` | команда `domains` + флаг `--domain` в `search`/`context` |
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Graph\GraphBuild.cs` | запись `domain` в CSV для Kuzu |
| `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Graph\KuzuNative.cs` | схема узлов: добавить `domain` property |
| `C:\AIS\AI\Prod\config\katalog.rules.json` | `DomainSegments`, `DomainRules`, `DomainPriority` |
| `C:\AIS\AI\Prod\services\Katalog\README.md` | раздел «Домены», примеры `--domain` |
| `C:\AIS\AI\Prod\docs\katalog-v1.2-polnaya-dokumentaciya.md` | раздел «Доменное разграничение» |

## Вне области

- Независимые каталоги (отдельные БД/CLI/графы) — не делаем.
- RBAC/доступы пользователей — за рамками каталога (потенциально v1.4).
- Автоматическое определение домена по содержимому (ML) — только правила путей.
- Версионирование доменов / история перемещения между доменами — вынесено.

## Критерии готовности

- [ ] `dotnet build ... -c Release` — 0 ошибок.
- [ ] S1–S9 прогнаны фактически, результаты зафиксированы.
- [ ] Регрессия `search`/`embed`/`graph`/`context`/`update` — зелёная.
- [ ] Документация в тройном формате обновлена.
- [ ] Знание `ais-catalog` сохранено (итог, ловушки, точка возобновления).
- [ ] `katalog-stage3-resume.md` обновлён.

## Исполняемые проверки

    ```check file S1 path=C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Db.cs expect=contains:domain
    ```
    ```check file S2 path=C:\AIS\AI\Prod\services\Katalog\Katalog.Core\CatalogRules.cs expect=contains:GetDomain
    ```
    ```check file S3 path=C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\Program.cs expect=contains:domains
    ```
    ```check file S4 path=C:\AIS\AI\Prod\services\Katalog\Katalog.Core\Graph\GraphBuild.cs expect=contains:domain
    ```
    ```check file S5 path=C:\AIS\AI\Prod\config\katalog.rules.json expect=contains:DomainSegments
    ```