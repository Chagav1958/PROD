# Альтернативные технологии для KATALOG

## Вердикт по GBrain

**GBrain не подходит как замена KATALOG** — это персональная memory-слоя для LLM-агентов (markdown + PGLite + граф связей), а не file-catalog витрина. KATALOG решает другую задачу: реестр 49 сущностей PROD, GUI на 6 вкладок, сканирование ФС, рекомендации по наведению порядка. У GBrain нет аналога WPF-витрины, нет сканера ФС, нет CLI `update/list/recommend/export`.

Косвенная польза: **подключить GBrain как MCP к OpenCode** (есть в официальной доке `docs/mcp/OPENCODE.md`):
```
opencode mcp add gbrain --env GBRAIN_HOME=$HOME -- "$(command -v gbrain)" serve --surface full
```
Бонусы:
- Антивирусная проблема JSON-кэша не возникает вовсе — GBrain пишет в `~/.gbrain/`, а не в `C:\AIS\AI\data\`.
- Долговременная память агента между сессиями (не теряем контекст KATALOG).
- `gbrain think "что у нас в Prod для PB-отчётов"` — синтезированный ответ с цитатами.

Минусы:Bun runtime overhead; PGLite + embeddings на диске; требует свой setup (не .NET). Запуск **отдельной фичей** OpenCode, не часть KATALOG.

## Таблица альтернатив

### Категория A: замена SQLite внутри KATALOG

| Технология | Что даёт | Плюсы | Минусы | Для KATALOG |
|---|---|---|---|---|
| **DuckDB + FTS5** | OLAP-движок с полнотекстовым поиском | 10-50× быстрее SQLite на сканах; аналитические отчёты GO | Не для point lookups; multi-writer ограничен | ⭐ Аналитика "сколько сервисов с .ps1" |
| **SQLite FTS5** | Полнотекстовый поиск в текущей SQLite | Минимальный код: `CREATE VIRTUAL TABLE entity_fts USING fts5(...)` | Ломает текущую схему (миграция) | ⭐ Замена LIKE-фильтра |
| **LanceDB** | Локальная векторная БД | Семантический поиск без облака | Embedder ~50MB (sentence-transformers) | ⭐ V1.4 |
| **sqlite-vec** | Вектор-расширение для SQLite | Гибрид FTS5 + vector в одной БД | Доп. расширение | ⭐ Лучший баланс |

### Категория B: граф-БД вместо SQLite

| Технология | Что даёт | Плюсы | Минусы | Для KATALOG |
|---|---|---|---|---|
| **Kuzu** | Embedded граф (C++) | Лёгкий, DuckDB-стиль; property-graph; Cypher | Не prod-ready в 2026, ранний | ⭐ V2.0: граф связей "кто-от-кого-зависит" |
| **LadybugDB** | Embedded граф (Go) | Лёгкий, похож на Neo4j | Тоже ранний | ⭐ Альтернатива |
| **ArcadeDB** | Multi-model (граф + документ + KV + поиск) | 25M+ nodes; быстрее Neo4j; MIT | JVM overhead для 49 entities | ⚠ Overkill |
| **FalkorDB** | Граф поверх Redis | RediSearch встроен | Зависит от Redis | ❌ Не используется |
| **Neo4j Community Edition** | Зрелая граф-БД | Cypher; vector search; tooling | JVM overhead; тяжёлый desktop | ❌ Overkill |

### Категория C: витрины поверх ФС (НЕ для KATALOG)

| Технология | Для чего | Вердикт |
|---|---|---|
| **Spacedrive** | Local file manager с виртуальной FS | ⚠ 2.0 Beta ноябрь 2026 — рано интегрировать |
| **TagSpaces** | GUI tagger файлов | ❌ Дублирует KATALOG |
| **TMSU** | FUSE tag-filesystem | ❌ Только Linux |
| **Obsidian + Dataview** | Markdown-вики с индексами | ⚠ Сложно автоматизировать scan |

### Категория D: AI-слои

| Технология | Что даёт | Для KATALOG |
|---|---|---|
| **GBrain** | Persistent agent brain (markdown + PGLite + граф) | ⚠ Подключить как MCP к OpenCode, не замена |
| **Graphiti** | Temporal knowledge graph (Python) | ⭐ Если делаем граф версий |
| **Cognee** | Knowledge engine (vector + graph) | ⭐ Для рекомендательного движка |

## Приоритезированный план

| Шаг | Что | Когда | Усилие | Эффект |
|---|---|---|---|---|
| 1 | Markdown-кэш в data/descriptions/ (вместо JSON) | v1.2 | 2 часа | Устраняет 2 из 4 причин AV-атаки |
| 2 | Починить кодировку в ExtractDoc + ExtractMcp (BOM → UTF-8 → CP1251 fallback) | v1.2 | 1 час | Устраняет кракозябры |
| 3 | SQLite FTS5 для entity/doc/services | v1.3 | 3-4 часа | Полнотекстовый поиск без JSON-кэша |
| 4 | LanceDB / sqlite-vec для embeddings | v1.4 | 1 день | Семантический поиск "по смыслу" |
| 5 | DuckDB + FTS5 для CLI-отчётов | v1.4 | 4 часа | Аналитика типа OLAP |
| 6 | Kuzu граф связей (опционально) | v2.0 | 1 неделя | "что использует Katalog", "от чего зависит PB_LSP" |
| 7 | Подключить GBrain к OpenCode как MCP | отдельная фича | 30 мин | Память агента между сессиями |

## Чего НЕ делать

- ❌ Neo4j — JVM overhead не оправдан для 49 сущностей.
- ❌ GBrain как основной каталог — overhead от Bun + PGLite не оправдан.
- ❌ Spacedrive 2.0 — Beta ноябрь 2026, слишком рано.
- ❌ Obsidian/TMSU/TagSpaces — дублируют KATALOG.

## Полный путь файла

`C:\AIS\AI\Prod\docs\katalog-tech-alternatives.md`

## Резюме для пользователя

**GBrain не подходит как основной каталог** — это персональная memory для LLM-агента, не file-catalog. Наша задача KATALOG решается эффективнее текущим стеком (SQLite) + точечными улучшениями:

1. **Сейчас** — Markdown-кэш вместо JSON (убивает 2 причины AV-атаки) + починить кодировку (EncodeSafeReader)
2. **v1.3** — SQLite FTS5 (полнотекстовый поиск)
3. **v1.4** — LanceDB или sqlite-vec (семантический поиск)
4. **v2.0** — Kuzu как граф связей (опционально)
5. **отдельная фича** — подключить GBrain как MCP к OpenCode для долговременной памяти агента

**Технологии-изгои** (не подходят для KATALOG):
- Neo4j — JVM overhead для 49 entities
- ArcadeDB / FalkorDB — overkill
- Spacedrive 2.0 — Beta ноябрь 2026, рано
- TagSpaces / TMSU / Obsidian — дублируют KATALOG

**Технологии-лидеры** (рекомендуются):
- **SQLite FTS5** — мгновенно, минимальный код
- **sqlite-vec** — гибрид FTS5 + embeddings в одной БД
- **Kuzu** — embedded граф БД (C++) заменяет наши SQL JOIN-ы на Cypher
- **GBrain** — как MCP к OpenCode (не как замена)
