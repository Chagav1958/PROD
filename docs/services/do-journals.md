# Журналы ДО — единый контракт (GOVT-13 S11)

> **Версия:** 1.0 от 20.10.2026
> **Стандарты:** GOVT-02 (СТАНДАРТ3, DoKit), GOVT-12 (структура), GOVT-13 S11
> **Родительский том:** [Главный том документации](../master-index.md)

---

## 1. Назначение

Задача S11: журналы диалоговых окон (ДО) переносятся из `%TEMP%` в общий каталог
проекта, а команда ОБР берёт источник **явно**, а не по «свежести» файлов.

Проблема, которую это устраняет: старый `Out-LastOutput.ps1` выбирал самый свежий
`%TEMP%\tech_journal_*.log`. При **двух открытых ДО** он мог проанализировать не то окно,
а также читал журналы, оставшиеся от прошлых запусков.

---

## 2. Контракт

### 2.1. Каталог журналов

Все ДО пишут технический журнал в:

```
C:\AIS\AI\Prod\logs\do\<имя ДО>\
    tech_journal_<ГГГГММДД>_<ЧЧММСС>.log      — текстовый журнал (СТАНДАРТ3)
    tech_journal_<ГГГГММДД>_<ЧЧММСС>.jsonl    — JSON Lines (при --json)
    last_event.json                            — ЯВНОЕ событие ДО (источник для ОБР)
    events.jsonl                               — журнал событий ДО
    autotest_trace.json                        — трасса автотеста (СТАНДАРТ3)
```

`%TEMP%` для журналов ДО **не используется**.

### 2.2. Событие ДО `last_event.json`

Пишется при старте и закрытии окна; содержит точный путь журнала:

```json
{
  "do": "PRODOBR",
  "event": "start",
  "ts": "2026-10-20T18:05:00",
  "pid": 12345,
  "journal": "C:\\AIS\\AI\\Prod\\logs\\do\\PRODOBR\\tech_journal_20261020_180500.log",
  "journal_dir": "C:\\AIS\\AI\\Prod\\logs\\do\\PRODOBR",
  "argv": ["Show-ProdObr-GUI.py"],
  "legacy": {
    "last_output": "C:\\AIS\\AI\\Prod\\temp\\last_output.log",
    "temp_glob": "C:\\Users\\<user>\\AppData\\Local\\Temp\\tech_journal_*.log"
  }
}
```

### 2.3. Команда ОБР

```
python C:\AIS\AI\Prod\scripts\Out-LastOutput-Migrated.py --list
python C:\AIS\AI\Prod\scripts\Out-LastOutput-Migrated.py --do-name <имя>
python C:\AIS\AI\Prod\scripts\Out-LastOutput-Migrated.py --all
python C:\AIS\AI\Prod\scripts\Out-LastOutput-Migrated.py --do-name <имя> --json
```

| Ситуация | Поведение ОБР |
|---|---|
| Указано `--do-name` | анализируется **ровно это** ДО |
| Открыто одно ДО, имя не указано | анализируется оно |
| Открыто **два и более** ДО, имя не указано | **отказ** (код 3) + список ДО: «укажите `--do-name`» |
| Событий нет | сообщение «нет вывода ДО» (не выдумывать) |
| `--legacy` | добавляет старые пути (совместимость 1 релиз) |

---

## 3. Совместимость (1 релиз)

Старые источники **читаются**, но не используются по умолчанию:

- `C:\AIS\AI\Prod\temp\last_output.log` (МОРДА / STANDART1);
- `%TEMP%\tech_journal_*.log` (МОРДА2 / STANDART2);
- `%TEMP%\prodobr_journal_*.log` (ПРОДОБР, старое).

Доступ — флагом `--legacy`. Новые журналы всегда пишутся в `Prod\logs\do\<имя>\`.

---

## 4. Переведённые ДО (S11)

| ДО | Было (.ps1) | Стало (.py) | Журнал |
|---|---|---|---|
| ПРОДОБР | `Show-ProdObr-GUI.ps1` | `Show-ProdObr-GUI.py` | `logs\do\PRODOBR\` |
| ПРОДОБР (тест) | `AutoClick-ProdObr.ps1` | `AutoClick-ProdObr.py` | `logs\do\PRODOBR\` |
| ПРОДОБР (автотест) | `AutoTest-ProdObr.ps1` | `AutoTest-ProdObr.py` | `logs\do\PRODOBR\` |
| МОРДА2 (закрытие) | `Close-MordaWindows.ps1` | `Close-MordaWindows.py` | `logs\do\МОРДА2\` |
| МОРДА (автотест) | `Test-MORDAAutoRun.ps1` | `Test-MORDAAutoRun.py` | `logs\do\МОРДА\` |
| ОБР (анализ) | `Out-LastOutput.ps1` | `Out-LastOutput-Migrated.py` | — |
| МОРДА2 (окно) | `bin\Prod-GUI_STANDART2.ps1` | окно остаётся `.ps1`; журнал через `Show-Morda.py` | `logs\do\МОРДА2\` |
| МОРДА (окно) | `bin\Prod-GUI.ps1` | окно остаётся `.ps1`; журнал через `Show-Morda.py` | `logs\do\МОРДА\` |

**Окна МОРДА/МОРДА2 (мост, S11).** Сами окна (`Prod-GUI.ps1`, `Prod-GUI_STANDART2.ps1`)
пока на PowerShell. Чтобы их журнал попадал в `logs\do\<имя>`, лаунчеры `bin\Prod-GUI*.bat`
вызывают `scripts\Show-Morda.py`: он подменяет `TEMP`/`TMP` дочернего процесса на каталог ДО
(тогда `$env:TEMP\tech_journal_*.log` оказывается в `logs\do\<имя>`) и пишет `last_event.json`.
Полный перенос самих окон на Python — отдельная задача (19 операций, VSS/SQL/Jira).

Общий слой: `scripts\do_common.py` (каталог журнала, событие ДО, старые пути).

---

## 5. Соответствие GOVT

| Требование | Как выполнено |
|---|---|
| GOVT-02 (СТАНДАРТ3) | журнал через библиотеку DoKit; контракт `--version/--help/--selftest/--json/--journal-dir` |
| GOVT-12 (структура) | журналы — рантайм в `Prod\logs\<сервис>\`; данные вне дерева |
| GOVT-13 S11 | журналы ДО в `Prod\logs\do\<имя>\`; явный источник вместо эвристики `%TEMP%` |
| Запрет новых `.ps1` | новые реализации — Python; старые `.ps1` выведены из эксплуатации (`.deprecated`) |
| Безопасность ввода | автоклик — через UIAutomation `InvokePattern` (без `SendInput`/перемещения курсора), запуск только по `--yes` |

---

## 6. Проверка

```
python C:\AIS\AI\Prod\scripts\Out-LastOutput-Migrated.py --selftest
```

Самопроверка создаёт два ДО (с разной свежестью) и подтверждает, что команда выбирает
**указанное** ДО, а свежесть на выбор не влияет.
