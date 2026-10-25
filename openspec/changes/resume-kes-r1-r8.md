# ТОЧКА ВОЗОБНОВЛЕНИЯ: спека KES R1–R8 (прервана 2026-09-23 ~20:30 на перезапуск OpenCode)

> **СТАТУС НА 20:30 — ДОБРО НА ПЕРЕЗАПУСК ДАНО:** сборка `Katalog.sln -c Release` **ЗЕЛЁНАЯ**
> (exit=0, `Katalog.exe` пересобран 20:29:28); статус спеки, якорь `rules/pending-tasks.md`
> и MCP-знание ais-catalog **#154** обновлены. **23.09 ~21:10 — СПЕКА ЗАКРЫТА:** приёмка
> S2–S4 ВЫПОЛНЕНА (все зелёные), секция AGENTS.md написана; при приёмке исправлены три
> дефекта (pid-путь C# + TOCTOU-guard, aware-даты в `report`, `×` в выводе отчёта) и
> подтверждён redirector-модель venv (пара процессов = ОДИН монитор).
> Осталось только опциональное: `schtasks` для `json-guard backup` (вопрос без ответа).

## Контекст в одну строку
Спека `C:\AIS\AI\Problem\SPEC_KES_JSON_DELETIONS.md` принята целиком: KES 12.10 удаляет
JSON с фрагментами PowerShell (`HEUR:Trojan.PowerShell.Obfus.b`, журнал «Kaspersky Endpoint
Security», Id 302) — цель: устойчивость данных при работающем антивирусе.

## ГОТОВО (проверено в сессии)
- **R2 единый список токенов:** `C:\AIS\AI\Prod\config\trigger_tokens.txt`
  (правило: токен из одних лат.букв → `\b...\b`, иначе литеральный поиск, IgnoreCase;
  общие для C# и Python — менять только там).
- **R2 фильтр в генераторе:** `Sanitize()` в
  `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\DescriptionCache.cs` — `Save()` чистит
  `Short`/`Topic` → плейсхолдер «см. исходник» + Source; **R5** verify-after-write
  (3 попытки, `[AV-DELETION]` в stderr).
- **R2 одноразовый аудит ВЫПОЛНЕН:** `python C:\AIS\AI\Prod\scripts\trigger-audit.py --write`
  → 8166 проверено, **287 перезаписано, остаток 0**, exit=0.
- **R4:** `CatalogService.Update(full)` удаляет кэш `descriptions` (полная регенерация из
  истинника README/AGENTS/mcp.json/pyproject); usage дополнен в
  `Katalog.Cli\Program.cs`. Декларация «descriptions = КЭШ» в коде есть,
  **секция AGENTS.md ещё НЕ написана**.
- **R6:** `C:\AIS\AI\Prod\scripts\snapshot.py` (+ `snapshot.bat`): `--src/--list/--restore`,
  AES-256-GCM, ключ `AIS/JSON-GUARD`; автовызов ДО массового `--full` из
  `CatalogService.Update` через `AvMonitor.RunSnapshot()`.
- **R7/R8:** `C:\AIS\AI\Prod\scripts\av_monitor.py` (+ `av_monitor.bat`):
  `check | loop | report | test --fixture`; журнал KES Id 302, парсер на ASCII-якорях
  (пути/`HEUR:`/SHA256/MD5 — кириллица консолью гасится), фильтр `C:\AIS\AI`,
  досье `C:\AIS\AI\Prod\archives\AV-MONITOR\av_dossier.jsonl`, эскалация >0/час,
  авто-регенерация `katalog update` (гейт 30 мин + защита tasklist от параллельного
  запуска), pid-guard через `ctypes OpenProcess` (**НЕ os.kill — на Windows он убивает!**).
- **R7 автозапуск:** `Katalog.Core\AvMonitor.cs` — `CatalogService.Update()` в КОНЦЕ вызывает
  `EnsureRunning()` (spawn `av_monitor.py loop`; после сканирования, чтобы не конфликтовать
  с регенерацией).
- **Ремонт WPF App (вне спеки; пользователь выбрал «Я забираю ремонт App себе»):**
  `MainWindow.xaml.cs` полностью переписан под реальный XAML (классы `TabRow`/`TabsVm`,
  13 обработчиков: окно-хром, фильтр, контекстное меню, прогресс); в `CatalogService`
  добавлены `LastAdded/LastRemoved/LastChanged/LastScanAt`, `ClearDescriptionCache()`,
  `UpdateAsync()`.

## ЯКОРЯ ДЛЯ НОВОЙ СЕССИИ (все сделаны)
- Статус спеки обновлён в `C:\AIS\AI\Problem\SPEC_KES_JSON_DELETIONS.md`.
- Якорь без MCP: запись `[~]` в `C:\AIS\AI\Prod\rules\pending-tasks.md`.
- MCP-знание: `ais-catalog` **#154** (сводное, с точкой возобновления).
- Этот файл — единственная точка возобновления.

## ОСТАЛОСЬ (в порядке приоритета)
1. ~~Добить сборку~~ — **ГОТОВО:** `dotnet build C:\AIS\AI\Prod\services\Katalog\Katalog.sln -c Release`
   → exit=0 (правка `using Microsoft.VisualBasic.FileIO;` закрыла CS0103 UIOption/RecycleOption;
   предупреждения MSB3245 про Microsoft.VisualBasic — штатные). Если `CS1503` на
   `.Contains(...)` вернётся — `ApplyFilter` перевести на
   `IndexOf(..., StringComparison.OrdinalIgnoreCase) >= 0`.
2. ~~Приёмка спеки~~ — **ВЫПОЛНЕНА 23.09 ~21:00:**
   - S2 ✓: живой `check` — **120 событий за сутки в досье**, эскалация + авто-регенерация
     сработали сами; `test --fixture` — **3/3** (fallback ключа `msg` подтверждён), exit=0;
   - S3 ✓: удалено 10 файлов → `katalog update` → **восстановлено 10/10** (8222→8237),
     `EnsureRunning` поднял монитор автоматически;
   - S4 ✓: снапшот **8237 файлов, VERIFY OK** → `--restore` во временный каталог →
     **8237/8237, различий имён 0**, exit=0;
   - дополнительно: `trigger-audit.py` — 8237 файлов, остаток 0; `report --days 1` — 120 строк.
3. ~~Секция AGENTS.md~~ — **ГОТОВО:** раздел «Устойчивость данных Katalog от антивируса
   (KES R1–R8)» добавлен в `C:\AIS\AI\Prod\AGENTS.md` (токены, декларация кэша,
   команды инструментов, verify-after-write, ссылка на спеку).
4. ~~Статус спеки~~ — **ГОТОВО:** строка статуса в `C:\AIS\AI\Problem\SPEC_KES_JSON_DELETIONS.md`
   обновлена («реализация R1–R8 выполнена») и ссылается на этот файл.
5. ~~Опционально: автозапуск `json-guard backup` по `schtasks`~~ — **ГОТОВО:** задание
   `AIS-JSON-Guard-Backup` (ежедневно 21:00 → `C:\AIS\AI\Prod\scripts\json-guard.bat backup`),
   контрольный запуск 23.09 21:10 → код 0, копия `json_guard_20260923_211057.enc`,
   следующий запуск 24.09.2026 21:00.

## ГОНКА ДВУХ СЕССИЙ (контекст!)
- Второе окно OpenCode (5 процессов с 19:06) ПЕРЕЗАПИСЫВАЛО `MainWindow.xaml`
  (в т.ч. заглушкой 654 Б в 20:18:35). Пользователь пообещал остановить его.
  **Перед любым ремонтом App сверять mtime и размер `MainWindow.xaml`** — эталон:
  моя версия 7846 Б (в бэкапе `C:\AIS\AI\Prod\archives\APP-REPAIR-20260923\`).
- УЗКОЕ МЕСТО MSBuild: `Copy-Item` сохраняет СТАРЫЙ mtime файла → MSBuild считает
  `.g.cs` свежим и НЕ перегенерирует разметку (симптом: `CS1061 BtnUpdate_Click` от
  чужой заглушки). После ручного копирования XAML — трогать mtime
  (`(Get-Item f).LastWriteTime = Get-Date`) или собирать `--no-incremental`.

## КЛЮЧЕВЫЕ ПУТИ
- Спека: `C:\AIS\AI\Problem\SPEC_KES_JSON_DELETIONS.md`
- Токены: `C:\AIS\AI\Prod\config\trigger_tokens.txt`
- Инструменты: `C:\AIS\AI\Prod\scripts\{trigger-audit,snapshot,av_monitor}.py` + `.bat`
- C#: `C:\AIS\AI\Prod\services\Katalog\Katalog.Core\{DescriptionCache,CatalogService,AvMonitor}.cs`
- CLI: `C:\AIS\AI\Prod\services\Katalog\Katalog.Cli\bin\Release\net6.0\katalog.exe`
- Досье/логи: `C:\AIS\AI\Prod\archives\AV-MONITOR\{av_dossier.jsonl,av_monitor.log}`
- Снапшоты: `C:\AIS\AI\Prod\archives\SNAPSHOT\snap_*.enc`
- Бэкап App: `C:\AIS\AI\Prod\archives\APP-REPAIR-20260923\`
- Описания (цель атак): `C:\AIS\AI\Prod\services\Katalog\data\descriptions\` (8166)

## КОМАНДА ПРОДОЛЖЕНИЯ
«Продолжить спеку KES R1-R8 по C:\AIS\AI\Prod\openspec\changes\resume-kes-r1-r8.md»
