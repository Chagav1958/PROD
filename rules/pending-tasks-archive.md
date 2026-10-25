# Архив завершённых задач (перенесено из «Отложенные задачи»)

Файл-архив. Актуальные (незавершённые) задачи — в `C:\AIS\AI\Prod\rules\pending-tasks.md`.

---

### AIS-OBJECTS-UNIFY — единый канонический слой объектов/связей АИС (17.10.2026) — ЗАВЕРШЕНО (принято 18.10.2026)

- **Статус:** [x] ЗАВЕРШЕНО — принято 18.10.2026: R1–R9 выполнены, сценарии S1–S7 пройдены
  (S3 — VisualHub и S4 — N4.Rudiment подтверждены визуально пользователем). Замечания, если появятся, — отдельными правками.
- **Спека:** `C:\AIS\AI\Prod\openspec\changes\AIS-OBJECTS-UNIFY\spec.md` (R1–R9, S1–S7; R3 приведён к фактам);
  долгоживущая копия — `C:\AIS\AI\Prod\openspec\specs\AIS-OBJECTS-UNIFY\spec.md`.
- **Миграция (18.10.2026, выполнена):** в `next4.db` перенесено 1 объект
  (`fn_get_signature_id_chaga`, SQL, obj_id=8587, obj_status='new') и 95 связей
  (inherits 63→pb_inherit, contains 31→pb_contains, dddw 1→pb_dddw). Объекты 10 505→10 506
  (distinct 10 336→10 337), связи 44 314→44 409; повторный прогон — 0 изменений (S5).
  Инструмент C#: `C:\AIS\AI\Prod\AIS-OBJECTS-UNIFY\Script\AisObjectsUnify`
  (команды: inspect, backup, migrate, compat, compat-deps, compat-check, setup, check,
  write-test, restore, verify).
  Бэкап до миграции: `C:\AIS\AI\Prod\archives\AIS-OBJECTS-UNIFY\2026_10_18__01_04`.
  Отчёт сверки: `C:\AIS\AI\Prod\tasks\AIS-OBJECTS-UNIFY_2026_10_17__14_20\Describe\отчёт_сверки_R8.md`.
- **Ключевой факт R1 (17.10.2026):** objects.db ПОЧТИ ЦЕЛИКОМ входит в next4.db: общих 4736
  из 4737 distinct (ключ name+kind); уникальных в objects.db — ровно 1; уникальных в next4.db — 5600;
  связи: общих пар 4198 из 4293, уникальных 95; анализы/описания — 0 строк. Ожидание спеки R3
  «~2000 PB» НЕ подтвердилось (правка спеки выполнена 18.10.2026).
- **R5/R6/R9 (18.10.2026, выполнены):**
  R5 — в `next4.db` создан слой совместимости (команды `compat` + `compat-deps`: таблицы
  objects/links/queue + `object_dependencies` = 37 370 троек, триггеры к `AS_1892_*`);
  `server.py` ais-objects-mcp: `DB_PATH` → `next4.db` (override `AIS_OBJECTS_DB`);
  проверка harness — 6/6 инструментов, 10 506 объектов; MCP `find_dependencies` отдаёт канонические типы.
  ИНЦИДЕНТ 18.10.2026 (Bug-91): триггер удаления «вверх» при пересборке снёс канонический граф →
  восстановлено командой `restore` из бэкапа `...\2026_10_18__07_29`; триггеры удаления «вверх»
  удалены; двойной прогон `compat-deps` — 0 потерь. Бэкап: `...\2026_10_18__07_57`.
  R6 — `C:\AIS\AI\Visual\VisualHub\KnowledgeGraphBuilder.cs`: источник → `next4.db`, связи из
  таблицы `links` (16 типов), сборка 0 ошибок; читатели конвейера — `N4.Export stats` 10506/44409.
  R9 — `C:\AIS\AI\Prod\docs\ais-objects-unify.md` (+ .html/.pdf). `spec_check`: OK=3 FAIL=0.
- **Приёмка S3/S4 (18.10.2026): подтверждена пользователем.** S3 — в графе VisualHub все 16 типов
  связей и работают все пункты фильтра типов (после исправления Bug-92: Table 2136, Procedure 3026,
  Function 310, Trigger 190, View 282, Index 1116, PK 660, FK 90, Grant 1, DDL 1; PB: DataWindow 1374,
  UserObject 691, Window 396, Structure 20, Menu 19, Application 1, Project 3, Pipeline 21);
  S4 — N4.Rudiment загружает 10 506 объектов без ошибок.
- **Дополнительно (18.10.2026):** `write-test` — запись через слой совместимости работает
  (вставки уходят в канонические таблицы, откат чистый); `check` — расхождений 0.
- **Финальный отчёт:** `C:\AIS\AI\Prod\tasks\AIS-OBJECTS-UNIFY_2026_10_17__14_20\Describe\отчёт_финальный.md`.
- **Эксплуатация слоя:** `AisObjectsUnify setup` (весь слой одной командой; обязателен после
  `restore` или пересоздания `AS_1892_*` конвейером); контроль — `AisObjectsUnify check`.
- **Наследие:** `objects.db` больше не источник (будет убран на карантин сервисом Cleaner —
  см. `scripts\ais-cleaner\rules.json`); после карантина потребуется перевод вспомогательных
  скриптов `scripts\analyze_batch.py` и `scripts\AutoTest-ProdObr.py` на `next4.db`.
- **Git:** локальный коммит `1b2b471` (rules/changelog.md, rules/pending-tasks.md,
  scripts/ais_objects_mcp/server.py). Push на 18.10.2026 НЕ выполнен: сервер GitHub отклонил
  (GH001) из-за большого файла `scripts/Show-Abbreviations.exe` (139 МБ) в более раннем коммите
  `7b7a75a` — требуется решение пользователя (удаление файла из истории / Git LFS).
- **Знания MCP:** ais-catalog id 532 (R1), 533 (миграция), 535 (R5/R6/R9), 538 (Bug-91),
  542 (финальное состояние), 543 (Bug-92), 544 (итог/принято), 545 (допработы).
- **Баг-записи:** `C:\AIS\AI\Prod\rules\changelog.md` — Bug-91, Bug-92.
- **Файлы задачи:** `C:\AIS\AI\Prod\tasks\AIS-OBJECTS-UNIFY_2026_10_17__14_20\Describe\`
  (`карта_данных.md`, `отчёт_сверки_R8.md`, `отчёт_финальный.md`, `ПЛАН_РЕАЛИЗАЦИИ.txt`);
  скрипты — `C:\AIS\AI\Prod\AIS-OBJECTS-UNIFY\Script\` (`inventory.py`, `inventory_report.json`,
  `AisObjectsUnify\`, `VisualHubGraphCheck\`, `ais_objects_live_check.py`).
