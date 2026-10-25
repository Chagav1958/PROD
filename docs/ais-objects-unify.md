# Единый источник объектов и связей АИС (AIS-OBJECTS-UNIFY)

Дата: 18.10.2026
Спека: `C:\AIS\AI\Prod\openspec\changes\AIS-OBJECTS-UNIFY\spec.md`
Задача: AIS-OBJECTS-UNIFY (R1–R9)

## 1. Зачем

Объекты АИС (PB/SQL) и их связи хранились в **двух независимых базах**:
`next4.db` (богатый граф, 16 типов связей) и `objects.db` (каталог MCP-сервера
`ais-objects-mcp`). Потребители читали разные источники и получали расходящиеся данные.

Инвентаризация (R1) показала, что `objects.db` **почти целиком входит** в `next4.db`:
по ключу `name+kind` общих объектов 4 736 из 4 737 (99,98 %), уникальных в `objects.db` — 1,
уникальных в `next4.db` — 5 600; уникальных связей в `objects.db` — 95; анализов/описаний — 0.

## 2. Канонический источник

**`C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db`** — единственный канонический источник объектов
и связей. Физические таблицы:

| Таблица | Назначение |
|---|---|
| `AS_1892_DescribeAIS_Obj` | объекты (10 506 строк; `obj_id`, `obj_name`, `obj_kind`, `obj_type`, `obj_lib`, `obj_src`, `obj_db`, `obj_path`, `obj_size`, `obj_sha`, `obj_status`, `obj_priority`, `obj_by`, …) |
| `AS_1892_DescribeAIS_Lnk` | связи (44 409 строк; `lnk_from_obj`, `lnk_to_obj`, `lnk_dep`, `lnk_src`, `lnk_conf`, …) |
| `AS_1892_DescribeAIS_ObjDescribe` | описания объектов (генерируются конвейером N4) |

## 3. Слой совместимости (для MCP и конвейера)

MCP-сервер `ais-objects-mcp` (и шаги конвейера N4, напр. `N4.Export`) обращаются к таблицам
`objects`, `links`, `queue`, `object_dependencies`, `object_analyses`, `object_properties`.
Ранее это были view над `AS_1892_*` (только чтение) либо таблицы в `objects.db`.

Созданы **реальные таблицы** `objects`, `links`, `queue` в `next4.db` (надмножество колонок —
совместимы и с `ais-objects-mcp`, и с читателями N4) и **двусторонние триггеры синхронизации**
с `AS_1892_*` (вставка/удаление/обновление). Инструмент:

```
C:\AIS\AI\Prod\AIS-OBJECTS-UNIFY\Script\AisObjectsUnify\bin\Release\net6.0\AisObjectsUnify.exe compat
```

Обратимость: триггеры `trg_asy_*` переносят изменения канонических таблиц в совместимость,
`trg_obj_*` / `trg_lnk_*` — обратно (защита от дублей через `NOT EXISTS`).

## 4. MCP-контракт

- **Ключ объекта:** `name` + `kind` (без `lib` — в `objects.db` объекты дублировались по `src`).
- **Связи:** канонический граф `next4.db`, 16 типов `lnk_dep`:
  `sql_used`, `sysdepends`, `pb_call`, `pb_inherit`, `sql_proc`, `pb_contains`, `pb_dddw`,
  `pb_create`, `dyn_sql`, `sql_trigger_on`, `sql_has_trigger`, `fk_ref`, `pb_sql`, `data_sql`,
  `pb_menu`, `sql_table_use`.
- **Сервисы:**
  - `ais-links` (`C:\AIS\AI\Prod\scripts\ais_links_mcp\server.py`) — читает `AS_1892_DescribeAIS_Obj`/`_Lnk` напрямую;
  - `ais-objects` (`C:\AIS\AI\Prod\scripts\ais_objects_mcp\server.py`) — `DB_PATH` = `next4.db`
    (переопределяется переменной окружения `AIS_OBJECTS_DB`).
- **Согласованность:** объект, найденный в одном сервисе, находится и в другом (одинаковый `name+kind`).

## 5. Инструмент миграции и сопровождения

`C:\AIS\AI\Prod\AIS-OBJECTS-UNIFY\Script\AisObjectsUnify` (C#/.NET 6, `Microsoft.Data.Sqlite`):

| Команда | Действие |
|---|---|
| `inspect` | состояние схем (типы, ID, словари значений, зависимости view) |
| `backup` | консистентная копия `next4.db` и `objects.db` в `C:\AIS\AI\Prod\archives\AIS-OBJECTS-UNIFY\<дата_время>` |
| `migrate [--dry-run]` | перенос уникального из `objects.db` в `next4.db` (идемпотентно) |
| `compat` | создание слоя совместимости (таблицы objects/links/queue + триггеры) — идемпотентно |
| `compat-deps` | синхронизация `object_dependencies` (зависимости для ais-objects) с каноническим графом — идемпотентно |
| `compat-check` | прогон DDL сервера `ais-objects-mcp` против `next4.db`: проверка запуска И создание вспомогательных таблиц (`object_properties`, `object_analyses`, `analyses_fts`, `object_comparisons`) |
| `setup` | одна команда: `compat` → `compat-check` → `compat-deps` (весь слой целиком, идемпотентно) |
| `check` | сверка совместимости с каноническими таблицами (ожидается расхождений 0) + контроль отсутствия триггеров удаления «вверх» |
| `restore <бэкап>` | восстановление `next4.db` из файла бэкапа (SQLite backup API) |
| `verify` | счётчики канонических таблиц после операций |

### Правило безопасности триггеров (важно!)

Триггеры распространяют изменения из совместимых таблиц в канонические **только для вставок
и обновлений**. Триггеры удаления «вверх» (`objects`/`links`/`object_dependencies` → `AS_1892_*`)
**запрещены**: массовая пересборка совместимости (`DELETE FROM object_dependencies`) вызывала
каскадное удаление канонического графа (инцидент 18.10.2026, восстановлено из бэкапа).
Удаления распространяются только вниз (канонические `AS_1892_*` → совместимость).

Выполнено 18.10.2026: миграция 1 объекта + 95 связей; повторный прогон — 0 изменений.

## 6. Эксплуатация

- **Первичная настройка / после восстановления из бэкапа** — одна команда:
  `AisObjectsUnify setup` (создаёт таблицы совместимости, вспомогательные таблицы сервера и
  синхронизацию зависимостей). После `restore` это обязательно: вспомогательные таблицы
  (`object_properties`, `object_analyses`, `analyses_fts`) живут только в рабочей БД.
- **После правки `server.py`** сервер MCP должен быть перезапущен (шлюз `MCPProxy` кэширует
  процесс): `C:\AIS\AI\mcp-proxy\Restart-MCPProxy.bat` (нужны права администратора) либо
  переоткрытие OpenCode.
- **Если конвейер N4 пересоздаст таблицы `AS_1892_*`** — повторить `setup` (идемпотентно),
  затем `check` (ожидается расхождений 0).
- **Откат** — из бэкапа `C:\AIS\AI\Prod\archives\AIS-OBJECTS-UNIFY\<дата_время>` командой
  `AisObjectsUnify restore <бэкап>`; после отката — `setup`.

---

## 7. Наследие `objects.db` (не источник)

Файл `C:\AIS\AI\Prod\scripts\ais_objects_mcp\objects.db` **больше не источник** объектов/связей:
`ais-objects-mcp` читает канонический `next4.db`. Файл оставлен на месте, чтобы не ломать
вспомогательные скрипты, которые ещё обращаются к нему напрямую (данные в нём устаревшие):

| Потребитель | Назначение | Статус |
|---|---|---|
| `C:\AIS\AI\Prod\scripts\db_backup.py` | резервное копирование БД (в т.ч. `objects.db`) | безвредно (только бэкап) |
| `C:\AIS\AI\Prod\scripts\ais-cleaner\cleaner.py` | чистка временных данных (путь по умолчанию) | безвредно |
| `C:\AIS\AI\Prod\scripts\analyze_batch.py` | пакетный анализ объектов | читает устаревшие данные |
| `C:\AIS\AI\Prod\scripts\AutoTest-ProdObr.py` | автотест (анализы объектов) | читает устаревшие данные |

При переводе этих скриптов на `next4.db` учтите: словари полей совместимы
(`objects`, `object_dependencies`), ключ — `name` + `kind`. Копии `objects.db` есть в
`C:\AIS\AI\Prod\archives\AIS-OBJECTS-UNIFY\2026_10_18__01_04` и `...__07_29`.

Проверка записи в слой совместимости (для конвейера и MCP) — `AisObjectsUnify write-test`
(вставки в транзакции с откатом: подтверждает, что писатели работают и канонические
таблицы обновляются через триггеры).
