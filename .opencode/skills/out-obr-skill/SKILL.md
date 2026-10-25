---
name: out-obr-skill
description: Анализ вывода ДО (диалоговых окон) и автоисправление ошибок: команды ОБР/OUT/OUTPL, чтение журналов ДО из Prod\logs\do\<имя>\ по явному событию ДО (last_event.json), распознавание ошибок, циклы автоисправления ЦИКЛ N. Используй ТОЛЬКО при командах ОБР, OUT, OUTPL, ОБРВСЕ, ЦИКЛ, анализе журналов операций GUI. Не используй для обычных вопросов.
---

# ОБР / OUT / OUTPL — анализ вывода и диагностика

> Полный источник: `C:\AIS\AI\Prod\AGENTS.md` (команды OUT/ОБР, OUTPL) и `C:\AIS\AI\Prod\scripts\Out-LastOutput-Migrated.py`

## Команды

| Команда | Суть |
|---------|------|
| **OUT / ОБР** | Анализ вывода **указанного ДО**: `scripts\Out-LastOutput-Migrated.py --do-name <имя>` |
| **ОБРВСЕ** | Анализ ошибки → исправить → проверить |
| **OUTPL** | Анализ ошибок TaskPlan: `Out-TaskPlan.ps1` (лог `temp\taskplan_last_output.log`) |

## Источник берётся ЯВНО из события ДО (S11)

- Журналы ДО пишутся в `C:\AIS\AI\Prod\logs\do\<имя>\` (**НЕ** в `%TEMP%`).
- Каждое ДО при старте пишет `Prod\logs\do\<имя>\last_event.json` с точным путём журнала.
- При **двух и более открытых ДО** команда анализирует **УКАЗАННОЕ** (`--do-name`),
  а НЕ «самый свежий файл» (это была ошибка старого `Out-LastOutput.ps1`).
- Список открытых ДО: `--list`. Все сразу: `--all`.
- Совместимость 1 релиз: старые пути (`temp\last_output.log`, `%TEMP%\tech_journal_*.log`)
  читаются только флагом `--legacy`.

## Порядок действий при ОБР

1. Определить ДО: `python C:\AIS\AI\Prod\scripts\Out-LastOutput-Migrated.py --list`
   (если ДО одно — можно без имени; при двух и более имя ОБЯЗАТЕЛЬНО)
2. Запустить анализ указанного ДО: `python C:\AIS\AI\Prod\scripts\Out-LastOutput-Migrated.py --do-name <имя>`
3. Найти ошибку/исключение в журнале
4. Проанализировать причину (искать в `search_bug` / Knowledge First)
5. Исправить код
6. Повторить операцию и убедиться, что ошибки нет

## ЦИКЛ N — автоисправление операции

`ЦИКЛ <номер_ОП>` → запуск `scripts\auto_fix_loop.ps1 -OpNumber N` → чтение `temp\last_output.log` → исправление и повтор (макс. 100 итераций). Критерий успеха: `SUCCESS: Операция выполнена`/`эмулирована`. Таймаут команды ≥ 300000 ms; внутренний таймаут 180000 ms (обычные ОП), infinite для диалоговых (ОП 18).

## OUTPL (TaskPlan)

- 8 типов ошибок: TASK_PATH_ERROR, TRACKER_MISSING_PLAN, TRACKER_JSON_ERROR, GUI_LAUNCH_FAIL, GUI_AUTOMATION_FAIL, PS51_SYNTAX_ERROR, TEST_FAILURE, LOGGER_MISSING
- Диагностика `[ERROR]+[FIX]` по каждому типу
- `-AutoFix` убивает зависшие GUI-процессы
- Fix Cycle: `Out-TaskPlan-FixCycle.ps1`

## Важно

- Запуск PS через bash: `powershell -NoLogo -File ...` (НИКОГДА `-NoProfile` — Bug-046)
- Кракозябры в выводе → проверить `[Console]::OutputEncoding`, убрать `-NoProfile`