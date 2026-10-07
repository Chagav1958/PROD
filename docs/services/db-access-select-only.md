# Сервис «db-access-select-only» — строгий запрет доступа к ASA SQL кроме SELECT

> **Спека сервиса:** `C:\AIS\AI\Prod\docs\services\db-access-select-only.md`
> **Дата:** 01.10.2026 · **Статус:** внедрено (часть AS-1892-N4-8, группа A, R1–R5)
> **Связь:** спека задачи `C:\AIS\AI\Prod\openspec\changes\AS-1892-N4-8\spec.md`

---

## 1. Назначение

Вернуть и закрепить **постоянный** (не однодневный, как «ЭКСТРА») запрет на любые
обращения к ASA SQL (`galaxy.golden` и любые другие БД ASE), кроме команды `SELECT`.
Рабочий контур ДО_NEXT (`N4.Rudiment.Team`) работает через локальную БД
(`C:\AIS\AI\Prod\NEXT\NEXT4\data\next4.db`); изменения данных — пакетами `.sql`
через сервис обновления (Э5).

## 2. Запрещённые команды (R1)

На ASA SQL запрещены: `INSERT`, `UPDATE`, `DELETE`, `CREATE`, `ALTER`, `DROP`,
`TRUNCATE`, `GRANT`, `REVOKE`, `EXEC/EXECUTE` (включая `sp_helpobjectdef`,
`sp_who`, `sp_helpobject`), `BEGIN TRAN`/`COMMIT`/`ROLLBACK`.
Разрешён только `SELECT`.

## 3. Составные части

| Часть | Путь | Назначение |
|---|---|---|
| Файл режима | `C:\AIS\AI\Prod\config\db_access.json` | `"mode": "select_only"` (или `off` только для аварийного разблокирования по явному решению пользователя) |
| Журнал разблокирования | `C:\AIS\AI\Prod\temp\db_access_log.jsonl` | Факт перевода режима в `off` (кто/когда/почему) |
| Гвард | `C:\AIS\AI\Prod\NEXT\NEXT4\Script\ais_select_only.py` | `--check <файл.sql>` — проверка команд; код 0 = только SELECT, 1 = найдена запрещённая команда, 2 = файл не найден |
| Правило в AGENTS.md | `C:\AIS\AI\Prod\AGENTS.md` | Раздел «Команды» → группа A (R1–R5) |
| Правило в sql-rules.mdc | `C:\AIS\AI\Prod\.opencode\sql-rules.mdc` | Раздел «ПРАВИЛО A» (постоянный запрет) |
| Спека задачи | `C:\AIS\AI\Prod\openspec\changes\AS-1892-N4-8\spec.md` | Группа A, R1–R5, сценарии S1–S8 |

## 4. Порядок работы для скриптов и утилит (R4)

1. Перед выполнением любого скрипта/утилиты, которые обращаются к ASE, — прогнать гвард:
   `python C:\AIS\AI\Prod\NEXT\NEXT4\Script\ais_select_only.py --check <файл.sql>`
2. Если файл содержит не-`SELECT` команды — гвард вернёт код 1, выполнение отменить.
3. При отсутствии отметки проверки в протоколе (журнале операции) — отказ.

## 5. Режимы (R2)

- `select_only` — рабочий режим (единственный по умолчанию).
- `off` — аварийное разблокирование **только по явному решению пользователя**;
  каждый факт перевода пишется в `temp\db_access_log.jsonl` (строка JSONL:
  timestamp, user, reason, mode_prev → mode_new).

## 6. Верификация

- Гвард на файле только с `SELECT` → код 0.
- Гвард на файле с `INSERT`/`UPDATE`/`DELETE`/`EXEC` и т.п. → код 1 с номером строки.
- Проверено 01.10.2026: эталон пройден (см. протокол в `Describe\` задачи).

## 7. История

| Дата | Изменение |
|---|---|
| 01.10.2026 | Внедрение по спеке AS-1892-N4-8 (группа A): файл режима, гвард, правила в AGENTS.md и sql-rules.mdc, этот документ; перевод `extra.md` из «однодневного» в постоянный запрет |

---

**ФАЙЛЫ**
```
C:\AIS\AI\Prod\docs\services\db-access-select-only.md
C:\AIS\AI\Prod\config\db_access.json
C:\AIS\AI\Prod\NEXT\NEXT4\Script\ais_select_only.py
C:\AIS\AI\Prod\AGENTS.md
C:\AIS\AI\Prod\.opencode\sql-rules.mdc
```