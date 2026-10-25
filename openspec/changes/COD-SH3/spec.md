# ЦОД Ш3 — Единый поиск (ais-search.db), фазы A–D

> Шаблон SDD: `C:\AIS\AI\Prod\openspec\specs\_template.md`.
> План: `C:\AIS\AI\Service\docs\data-center-plan.md` §9 (фазы A–D).
> Контракт: `C:\AIS\data\_contract\data-contract.md` (Ш1, согласован 17.10.2026).
> Дата создания: 18.10.2026. Статус: **готово к приёмке (18.10.2026)** — все сценарии S1–S8 закрыты, автопроверки 4/4, ручные сценарии 14/14 (см. `C:\AIS\AI\Prod\tasks\COD-SH3_2026_10_18__10_47\Describe\проверка_сценариев_S1-S8.txt`).

## Цель

Устранить дубль D1: два независимых векторных индекса (catalog.db `doc_embedding` 41 074 + next4.db `search_vec` 20 743) над одними и теми же векторами одной модели MiniLM (dim=384). Собрать единый индекс `C:\AIS\data\search\ais-search.db` с одним писателем-индексатором, замерить качество (recall@10, MRR, p95) против двух legacy-индексов и переключить потребителей флагом с возможностью отката без пересборки.

## Фактическая база (проверено 18.10.2026, probe в Describe задачи)

| Факт | Значение |
|---|---|
| catalog.db `doc_embedding` | 41 074 вектора, vec0(embedding float[384], doc_id PK, text_hash) |
| Документы Katalog под эмбеддингом (is_current=1, is_noise=0, is_archived=0) | 41 074 — **покрытие 100 %, досчитывать нечего** |
| next4.db `search_vec` | 20 743 вектора, BLOB float32[384] (len=1536), L2-нормализованы |
| next4.db `search_doc` | 20 743 (obj 10 505, candidate 6 589, jira 1 170, file 1 060, variant 983, wiki 436), покрытие векторами 100 % |
| Модель | одна и та же: paraphrase-multilingual-MiniLM-L12-v2, ONNX int8, dim=384 → векторы совместимы, переэмбеддинг НЕ нужен |
| sqlite-vec в Python | 0.1.9 установлен в системный Python 3.12 (проверен vec_version + чтение vec0) |
| numpy / onnxruntime / tokenizers | 2.5.0 / 1.27.0 / 0.23.1 — есть |

## Требования

- R1. Индексатор `search_index.py build` создаёт `C:\AIS\data\search\ais-search.db` с таблицами: `vec_index` (vec0: embedding float[384], id PK, scope, src_db, src_id, sha256), `doc_index` (текстовая карта: scope, src_db, src_id, name, title, path, body, sha256), `doc_index_fts` (FTS5 по name/title/body), `index_meta` (model, dim, built_at, счётчики, corpus_hash).
- R2. Векторы копируются из обоих источников без переэмбеддинга (ключ повторного использования — sha256/text_hash). Недостающие векторы досчитываются моделью только для документов, проходящих фильтр эмбеддинга, но не имеющих вектора (сейчас = 0).
- R3. Маппинг scope: Katalog `doc` → `docs`; next4 `src`: obj → `object`, candidate → `candidate`, wiki → `wiki`, jira → `jira`, file → `file`, variant → `variant`. Каждая строка хранит обратную ссылку (src_db, src_id) в источник.
- R4. Единый поисковый бэкенд `search_backend.py`: гибрид FTS5(bm25) + KNN(косинус) через RRF (k=60, как в next4_search.py), фильтр по scope, форма результата наследует legacy (id, scope, name/title, path, snippet, score).
- R5. Контрольный корпус запросов 30–50 шт. (`make_queries.py` → `queries.json`) с объективной эталонной истиной (имя объекта/документа = релевантный документ), покрытие всех scope.
- R6. Оценщик `eval_search.py` (фаза B): три бэкенда (legacy Katalog, legacy NEXT4, новый union) × корпус запросов → recall@10, MRR, p95 латентности по каждой области. Критерий приёмки: recall@10 нового индекса ≥ лучшего из двух legacy по каждой области; p95 ≤ 300 мс.
- R7. Флаг отката `search_backend` (legacy | union) в `C:\AIS\AI\Prod\config\search_backend.json`; отсутствие файла = legacy. Потребители в фазе A/B НЕ переключаются (переключение — фаза C).
- R8. Старые индексы (`doc_embedding`, `search_vec`) и их схемы НЕ трогаются до фазы D. ais-search.db открывается потребителями только на чтение; единственный писатель — search_index.py.
- R9. Воспроизводимость: повторный `build --full` создаёт идентичный по составу индекс (те же счётчики корпуса и corpus_hash).

## Сценарии приёмки

- S1: WHEN `search_index.py build` запущен THEN создаётся ais-search.db с 61 817 векторов (41 074 docs + 20 743 domain) и `index_meta` заполнен; старые БД не изменяются.
- S2: WHEN индекс собран повторно (`build --full`) THEN счётчики corpus_hash и число строк совпадают с предыдущей сборкой (R9).
- S3: WHEN запрос «w_sprw_all» через union-бэкенд с scope=object THEN объект w_sprw_all входит в top-10.
- S4: WHEN запрос имени документа Katalog (например имя .md-файла) через union-бэкенд с scope=docs THEN документ входит в top-10.
- S5: WHEN `eval_search.py` прогнан по всем трём бэкендам THEN отчёт содержит recall@10, MRR, p95 по каждой области и общий вердикт относительно критериев R6.
- S6: WHEN recall@10 нового индекса по любой области ниже legacy-baseline THEN вердикт отчёта — FAIL с перечнем проблемных запросов (переключение запрещено).
- S7: WHEN p95 union-бэкенда > 300 мс THEN вердикт — FAIL с профилем латентности.
- S8: WHEN `search_backend.json` содержит `{"backend": "legacy"}` THEN потребители читают legacy-индексы; смена на `union` — единственное действие переключения (без пересборки).

## Затронутые объекты

| Объект | Действие |
|---|---|
| `C:\AIS\data\search\ais-search.db` | создаётся (фаза A) |
| `C:\AIS\AI\Prod\scripts\ais-search\search_index.py` | создаётся (индексатор, писатель) |
| `C:\AIS\AI\Prod\scripts\ais-search\search_backend.py` | создаётся (единый бэкенд чтения) |
| `C:\AIS\AI\Prod\scripts\ais-search\legacy_katalog.py` | создаётся (read-only адаптер baseline Katalog) |
| `C:\AIS\AI\Prod\scripts\ais-search\make_queries.py` + `eval\queries.json` | создаётся (контрольный корпус) |
| `C:\AIS\AI\Prod\scripts\ais-search\eval_search.py` | создаётся (фаза B, оценка) |
| `C:\AIS\AI\Prod\config\search_backend.json` | создаётся (флаг, = legacy) |
| `C:\AIS\AI\Prod\NEXT\NEXT4\Script\next4_search.py` | только импорт функций (baseline NEXT4), без правок |
| catalog.db / next4.db | только чтение |

## Вне области

- Фаза C (переключение KATALOG/NEXT4 потребителей на union) и фаза D (удаление `doc_embedding`/`search_vec`) — отдельные шаги после наблюдения.
- Переэмбеддинг корпуса, смена модели, нарезка чанков.
- MCP-фасад `ais-data` (Ш4) — следующий шаг ЦОД.
- Изменение схем catalog.db / next4.db.

## Критерии готовности

- [x] ais-search.db собран: 61 817 векторов, index_meta заполнен, старые БД без изменений (S1).
- [x] Повторная сборка воспроизводима (S2): corpus_hash 84c425f0… идентичен при двух сборках.
- [x] Контрольный корпус 30–50 запросов покрывает все 7 scope, эталонная истина объективна (R5): 49 запросов.
- [x] Отчёт фазы B: recall@10 ≥ baseline по каждой области, p95 ≤ 300 мс (R6, S5–S7): union 0.898 ≥ 0.769, p95 66 мс, регрессий 0.
- [x] search_backend.json = legacy; откат флагом подтверждён (R7, S8).
- [x] Знания сохранены в ais-catalog, handoff обновлён, реестр сервисов дополнен.
- [ ] Принято по спеке: все сценарии S1–S8 закрыты (приёмка — аналитиком).

## Исполняемые проверки

    ```check file S1 path=C:\AIS\data\search\ais-search.db expect=exists
    ```
    ```check file S1 path=C:\AIS\AI\Prod\scripts\ais-search\search_index.py expect=exists
    ```
    ```check file S5 path=C:\AIS\AI\Prod\scripts\ais-search\eval\queries.json expect=exists
    ```
    ```check file S8 path=C:\AIS\AI\Prod\config\search_backend.json expect="contains:legacy"
    ```
