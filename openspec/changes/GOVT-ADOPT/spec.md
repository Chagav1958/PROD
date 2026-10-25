# GOVT-ADOPT — мандат: все ранее разработанные сервисы принимают единую организацию

> Спека SDD (мандат). Задача: **GOVT-ADOPT**. Дата: 19.10.2026.
> Заказчик: проект GOVT (центр общего развития, актор `GOVT`).
> Статус согласования: **ПРИНЯТА 19.10.2026** (решение владельца). Выполнение — по очереди из GOVT-13.
>
> **Смысл документа:** изменения организации (`C:\AIS\AI\Service\docs\govt\12-struktura-organizacii.md`)
> и координации (`09-koordinaciya-sessij.md`, `11-vladenie-rabotoj-i-peredacha.md`)
> **уже используются**. Этот мандат запрещает ранее разработанным сервисам «исправлять»
> новую организацию обратно и обязывает внести её в структуру своих проектов.
>
> По-сервисные задания на перестройку — `C:\AIS\AI\Service\docs\govt\13-perestroyka-servisov.md`.

---

## Цель

Зафиксировать единую организацию всех проектов как **обязательную** и перевести на неё ранее
разработанные сервисы, чтобы они не откатывали изменения структуры, а встраивались в неё.
Без этого каждая новая сессия будет «восстанавливать» привычное ей старое состояние, и город
снова расползётся.

---

## Требования

- **R1. Два уровня правил.** База — `C:\AIS\AI\Common\AGENTS.md` (общая для всех проектов);
  расширение проекта — `<Проект>\.opencode\agents-<проект>.md` (для AIS:
  `C:\AIS\AI\Prod\.opencode\agents-ais.md`). Рабочая копия `<Проект>\AGENTS.md` — **копия базы**;
  прямое редактирование запрещено.
- **R2. Подключение расширения.** Расширение проекта ДОЛЖНО быть подключено через массив
  `instructions` в `<Проект>\opencode.jsonc`. Любой сервис, восстанавливающий конфиги,
  ОБЯЗАН сохранять это подключение.
- **R3. Чтение правил — с обоих уровней.** Сервис, извлекающий правила или команды из
  `AGENTS.md`, ДОЛЖЕН читать **оба** файла (базу и расширение проекта) и не терять данные
  при разделении свода.
- **R4. Размещение сервисов.** Общий (кросс-проектный) сервис ДОЛЖЕН находиться в
  `C:\AIS\AI\Service\services\<Имя>\`. Сервис проекта — в папке своего проекта. Перенос
  сервиса между зонами — только по решению владельца.
- **R5. Аренда ресурса.** Перед записью в общий ресурс (БД, конфиг, общий файл, карантин)
  сервис ДОЛЖЕН взять аренду сервисом `Leases` и освободить её в `finally`.
- **R6. Своя зона и TTL.** Временные файлы — только `<Проект>\temp\<сервис>\<дата>\`;
  журналы — только `<Проект>\logs\<сервис>\`; у временных артефактов ДОЛЖЕН быть объявлен TTL.
- **R7. Только карантин.** Сервис НЕ удаляет данные: он переносит их в
  `C:\AIS\AI\Delete\Quarantine\<дата>\<правило>\` с манифестом. Удаление по маске имени запрещено.
- **R8. Карточка сервиса.** Каждый сервис ДОЛЖЕН иметь карточку (id, короткое имя, назначение,
  владелец, путь, точка входа, команда запуска, статус, спецификация, документация,
  зависимости, TTL-зоны) и быть внесённым в реестр `C:\AIS\AI\Service\docs\services-registry.md`.
- **R9. Фиксация соответствия.** Каждый сервис ДОЛЖЕН зафиксировать применение мандата
  разделом «Соответствие GOVT» в своём `README.md` или спеке и сообщить об этом через
  `kf_post` (доска `konflikt`).
- **R10. Запрет отката.** Если сервис обнаруживает несоответствие ожидаемому **старому**
  состоянию (например, «в `AGENTS.md` нет таблицы команд проекта»), он ОБЯЗАН адаптироваться
  к новой структуре, а **не** восстанавливать прежнее расположение файлов или правил.
- **R11. Единый классификатор мусора.** Правила классификации — только
  `<Проект>\config\katalog.rules.json`. Второй набор правил в сервисе не допускается.
- **R12. Данные вне рабочего дерева.** Базы, дампы, wiki и модели ДОЛЖНЫ находиться в
  `C:\AIS\data\` (в старых местах — junction), а не внутри рабочего дерева проекта.

---

## Сценарии приёмки

- **S1:** WHEN проверяется база правил THEN она содержит ссылку на расширение проекта.
- **S2:** WHEN проверяется рабочая копия проекта THEN она содержит ссылку на расширение
  (то есть является копией базы, а не старым сводом).
- **S3:** WHEN проверяется расширение AIS THEN файл существует.
- **S4:** WHEN проверяется конфиг проекта THEN расширение подключено через `instructions`.
- **S5:** WHEN проверяется база THEN в ней нет упоминаний `golden`.
- **S6:** WHEN проверяется база THEN в ней нет упоминаний `next4.db`.
- **S7:** WHEN проверяются общие сервисы THEN сервис `CommonRules` на месте.
- **S8:** WHEN проверяются общие сервисы THEN сервис `Leases` на месте.
- **S9:** WHEN проверяется координация THEN реестр аренд существует.
- **S10:** WHEN проверяется координация THEN рантайм исключён из git.
- **S11:** WHEN проверяется карантин THEN автономный восстановитель на месте.
- **S12:** WHEN проверяются документы организации THEN структура на месте.
- **S13:** WHEN проверяются документы организации THEN задания на перестройку на месте.
- **S14:** WHEN сервис восстанавливает конфиг THEN подключение расширения сохраняется
  (проверяется вручную по сценарию сервиса).

---

## Затронутые объекты

| # | Объект | Требование |
|---|---|---|
| S1 | `C:\AIS\AI\Common\scripts\Sync-CommonRules.ps1` | R1, R2 |
| S2 | `C:\AIS\AI\Prod\scripts\update_abbreviations.py` | R3 |
| S3 | `C:\AIS\AI\Prod\scripts\OpenCodeRecovery` | R2, R10 |
| S4 | `C:\AIS\AI\Prod\scripts\json-guard.py` | R2 |
| S5 | `C:\AIS\AI\Prod\scripts\ais-cleaner` | R5, R6, R7, R11, R12 |
| S6 | `C:\AIS\AI\Prod\services\Katalog` | R8, R11, R12 |
| S7 | `C:\AIS\AI\Prod\scripts\MoveArch` | R4, R7 |
| S8 | `C:\AIS\AI\Service\services\ServicesRegistry` | R8 |
| S9 | `C:\AIS\AI\Konflikt\` (`konflikt_core.py`, `protocol.md`, `README.md`) | R5, R8 |
| S10 | `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.*` | R5, R12 |
| S11 | `C:\AIS\AI\Prod\scripts\Out-LastOutput.ps1`, `PRODOBR`, МОРДА / МОРДА2 | R6 |
| S12 | `C:\AIS\AI\Prod\scripts\spec_check.bat` | R9 |
| S13 | `gbrain` (MCP-память) | R5 |
| S14 | `C:\AIS\AI\Common\.opencode\*.mdc` | R1 |
| S15 | `TaskPlan` и его документация | R3, R8 |

Детальные задания — `C:\AIS\AI\Service\docs\govt\13-perestroyka-servisov.md`.

---

## Вне области

- Перенос данных в `C:\AIS\data\` (junction) — отдельная задача по `data-center-plan.md`.
- Генерируемый реестр сервисов (`Service\registry\ais-registry.db`) — спека
  `KATALOG-SERVICE-REGISTRY`.
- СТАНДАРТ3 для диалоговых окон (единые журналы, ассерты автотеста) — GOVT-02, фаза Ф2.
- Утилизация рудиментов верхнего уровня `C:\AIS\AI` — `cleanup-plan.md`.
- Любые правки объектов PowerBuilder и SQL (`SYBASE-*` / `SUPRT-*`) — вне области.

---

## Критерии готовности

- [x] Мандат согласован владельцем — **19.10.2026**.
- [x] Сценарии S1–S13 зелёные (`spec_check.bat`: OK=13 FAIL=0, покрытие 13/14).
- [ ] Каждый сервис из таблицы «Затронутые объекты» имеет раздел «Соответствие GOVT».
- [ ] Каждый сервис сообщил о выполнении через `kf_post`.
- [ ] В `C:\AIS\AI\Service\docs\services-registry.md` нет сервисов без карточки.
- [ ] Ни один сервис не восстановил старое расположение правил/файлов (проверка: база без AIS-специфики, рабочая копия равна базе).
- [ ] Знание сохранено в `ais-catalog` (итог + ловушки + точка возобновления).

---

## Исполняемые проверки

```check file S1 path=C:\AIS\AI\Common\AGENTS.md expect="contains:agents-ais.md"
```

```check file S2 path=C:\AIS\AI\Prod\AGENTS.md expect="contains:agents-ais.md"
```

```check file S3 path=C:\AIS\AI\Prod\.opencode\agents-ais.md expect=exists
```

```check file S4 path=C:\AIS\AI\Prod\opencode.jsonc expect="contains:.opencode/agents-ais.md"
```

```check file S5 path=C:\AIS\AI\Common\AGENTS.md expect=notcontains:golden
```

```check file S6 path=C:\AIS\AI\Common\AGENTS.md expect=notcontains:next4.db
```

```check file S7 path=C:\AIS\AI\Service\services\CommonRules\sync_common_rules.py expect=exists
```

```check file S8 path=C:\AIS\AI\Service\services\Leases\leases.py expect=exists
```

```check file S9 path=C:\AIS\AI\Konflikt\registry\session_leases.json expect=exists
```

```check file S10 path=C:\AIS\AI\Konflikt\.gitignore expect="contains:session_leases.json"
```

```check file S11 path=C:\AIS\AI\Delete\_restore\restore.py expect=exists
```

```check file S12 path=C:\AIS\AI\Service\docs\govt\12-struktura-organizacii.md expect=exists
```

```check file S13 path=C:\AIS\AI\Service\docs\govt\13-perestroyka-servisov.md expect=exists
```

---

## Точка возобновления (для сессии GOVT)

1. **Knowledge First:** `ais-catalog_search_knowledge("GOVT")` → id 541, 562, 564, 565, 566.
2. Решение аналитика: кто исполнитель перестройки (сессии сервисов или актор `GOVT`) и сроки.
3. Порядок: S3, S4 → S2, S9 → S10, S5 → S1, S6, S7 → S8, S12, S13, S14, S15 → S11 (после Ф2).
4. По каждому сервису — проверка приёмки **до** перехода к следующему.
