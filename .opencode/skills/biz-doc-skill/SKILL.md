---
name: biz-doc-skill
description: Документирование бизнес-логики проекта AIS (цикл DOKI_AIS). Один документ = один бизнес-процесс: бизнес-логика + объекты PB + объекты SQL + особенности обработки. Сбор источников из Confluence (wiki), анализа PB/SQL (выгрузки PB_Main/PB_Current/BD), ТЗ Jira; сравнение новых знаний с MCP (ais-catalog/ais-objects) и их дополнение. Используй ТОЛЬКО когда задача — создать/дополнить документ цикла DOKI_AIS по бизнес-процессу.
---

# Документирование бизнес-логики AIS (цикл DOKI_AIS)

> Полные правила: `C:\AIS\AI\Prod\.opencode\biz-doc-rules.mdc`.
> Спека цикла: `C:\AIS\AI\Prod\DOKI_AIS\СПЕКА.md`. Шаблон: `C:\AIS\AI\Prod\DOKI_AIS\_шаблон.md`.

## 0. Предусловия (проверить ДО начала)

1. **Confluence доступен** — иначе `401`. Причина и решение: `rules-mcp_get_full_rule("atlassian")`
   (Confluence Server/DC — нужен свой креденшел, НЕ Jira-токен). Быстрая проверка:
   `python C:\AIS\AI\Prod\MCP_DIAG\Script\probe_confluence_now.py`.
2. **Тема задана** — пользователь указывает бизнес-процесс (тема). Если тема не задана — НЕ выдумывать, запросить.
3. MCP-инструменты `atlassian_*`, `ais-catalog_*`, `ais-objects_*`, `sybase-docs_*` присутствуют в списке (иначе см. `knowledge-first.mdc`).

## 1. Рабочий цикл одного документа (бизнес-процесса)

### Шаг 1 — Knowledge First (обязательно ПЕРВЫМ)
```
ais-catalog_search_knowledge("<тема/процесс>")
ais-catalog_get_business_rules("<процесс или целевая таблица>")
ais-objects_search_analyses("<тема>")
```
Выяснить, что уже задокументировано/сохранено, чтобы не дублировать.

### Шаг 2 — Сбор источников
- **Wiki (Confluence):** `atlassian_confluence_search` (пространства бизнес-описаний) → `atlassian_confluence_get_page`.
- **ТЗ (Jira):** `atlassian_jira_search` / `atlassian_jira_get_issue` по ключам, связанным с процессом.
- **Объекты PB:** `ais-objects_search_objects` / `ais-objects_get_object` (main = Production, current = Sandbox). Код читать ТОЛЬКО из выгрузок:
  - `C:\AIS\AI\Prod\PB_Main\<библиотека>\<объект>.sr*` (Production)
  - `C:\AIS\AI\Prod\PB_Current\<библиотека>\<объект>.sr*` (Sandbox)
- **Объекты SQL:** выгрузки `C:\AIS\AI\Prod\BD\galaxy\golden\` (Production) и `C:\AIS\AI\Prod\BD\dev_golden\golden\` (Sandbox), каталоги `Procedure\`, `Functions\`, `Tables\`, `Views\`, `Triggers\`.
- **Синтаксис:** `sybase-docs_search_docs` / `sybase-docs_validate_code` при разборе кода.

**Цепочка источника данных (СТРОГО):** PB-функция → DataWindow (`d_*.srd`, поле `procedure="execute ..."`) → хранимая процедура (`.sql`) → фактические таблицы. НЕ выбирать таблицу «по смыслу названия».

### Шаг 3 — Сравнение с MCP
Сопоставить собранное с найденным в Шаге 1. Выделить:
- что УЖЕ известно (не дублировать);
- что НОВОЕ / изменилось (это и фиксировать).

### Шаг 4 — Дополнение MCP (только новое, без дублей)
- `ais-catalog_add_business_rule` — логика процесса (process_name, target_table, условие, source_tables, related_pb_objects, yaml_rule, tags).
- `ais-catalog_save_knowledge` — СВОДНАЯ запись (не дробить!), явные теги: `DOKI_AIS`, имя процесса, ключевые таблицы/объекты.
- `ais-objects_save_analysis` — анализ ключевых объектов (по каждому объекту, src = main).
- Новые термины → `C:\AIS\AI\Prod\.opencode\glossary.mdc`; сокращения → `C:\AIS\AI\Prod\rules\abbreviations.md`.

### Шаг 5 — Написать документ
Заполнить `C:\AIS\AI\Prod\DOKI_AIS\_шаблон.md`, сохранить как `C:\AIS\AI\Prod\DOKI_AIS\Docs\<процесс>.md`.
Секции обязательны: Бизнес-логика / Объекты PB / Объекты SQL / Особенности обработки / Источники / Обновления MCP.

### Шаг 6 — Сборка и проверка
```
C:\AIS\AI\Prod\DOKI_AIS\Script\bin\DokiAis.Build.exe
```
Полный конвейер в одном exe: MD→HTML (встроенный конвертер) → PDF (Edge headless) →
`check` (0 проблем) → CHM (hhc.exe). Итог: `.md/.html/.pdf` в `Docs\`, `chm_out\doki-ais.chm`.
Отдельные шаги: `DokiAis.Build.exe md2html|pdf|check|chm`. Опция `-docs <путь>` — переопределить папку.

**Альтернатива (сохранённый Python-вариант, без .ps1):** `python C:\AIS\AI\Prod\DOKI_AIS\Script\build_docs.py`
(его могут использовать другие промпты/сессии — НЕ удалять).

### Шаг 7 — Регистрация
- Статус в `C:\AIS\AI\Prod\DOKI_AIS\INDEX.md` (`[~]` → `[x]`).
- Обновить `C:\AIS\AI\Prod\DOKI_AIS\Describe\ПЛАН_РЕАЛИЗАЦИИ.txt` (СЛЕДУЮЩИЙ ШАГ).
- Обновить якорь в `C:\AIS\AI\Prod\rules\pending-tasks.md`.
- Актуализировать сводную запись MCP (точка возобновления).

## 2. Правила, которые не нарушать

- Русский язык; латиница только в идентификаторах/коде; без конфиденциальных данных (ФИО, суммы, номера полисов — заменять `<...>`).
- Объекты PB/SQL читать только из выгрузок (`PB_Main`/`PB_Current`/`BD`), НЕ из `C:\SRC125\gold`.
- Полные пути в документе и в ответах.
- Новые `.ps1` не создавать; сборка — C# (`DokiAis.Build.exe`), Python-вариант сохранён в `Script\`.
- Продолжение только по команде «продолжить DOKI_AIS».

## 3. Быстрый чек перед завершением

- [ ] Knowledge First выполнен (до сбора).
- [ ] Источники: wiki + Jira + PB + SQL (цепочка DW→proc→таблицы).
- [ ] MCP дополнен: business_rule + знание + анализ (без дублей).
- [ ] Документ по шаблону, все 6 секций.
- [ ] `build_docs.py` отработал: html/pdf/chm, check_links 0.
- [ ] INDEX.md + ПЛАН + pending-tasks + MCP-сводка обновлены.
