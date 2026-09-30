# INSTRUCTION — ДО_NEXT (N4.Rudiment.Team), задача AS-1892, сборка 30.09.2026 14:49

## Что нового в этой версии

1. **Диалог «Параметры выгрузки»** — кнопки «ЭКСПОРТ ВЫБРАННЫХ» и «ЭКСПОРТ ВСЕГО»:
   - Вид: Все / PB / SQL (по умолчанию SQL);
   - Тип: Все / Table / Procedure / Function / View / Trigger (по умолчанию Table);
   - БД: Все / golden / mis (по умолчанию golden);
   - Статус: Все / Используется в АИС / Островной / Не используется (по умолчанию Все);
   - галка «Правила полей wiki» (включена);
   - Формат: Markdown / CSV / JSON / **SQL INSERT** / **SQL UPDATE** / **SQL с проверкой** / **HTML** / **XLS**.
2. **Новые форматы выгрузки** (таблица назначения SQL: `AS_1892_DescribeAIS_Report`, БД golden):
   - SQL INSERT — все колонки, пустые поля → NULL;
   - SQL UPDATE — только НЕпустые поля (не затирает данные), ключ `obj_name`, строки без полей — `-- no-op`;
   - SQL с проверкой (ASA): есть строка → UPDATE, нет → INSERT (`if exists ... begin update ... end else begin insert ... end ... go`);
   - HTML и XLS — 18 колонок как таблица wiki «Таблицы для системы AIS» (страница 985143066);
   - кодировка SQL-файлов — Windows-1251 без BOM (для isql/dbArtisan); html/xls — UTF-8.
3. **Вкладка «🛰 Wiki»** — сервис подготовки и обновления страницы Confluence:
   - «Обновить данные» — подготовка записей (SQL Table «Используется в АИС» + правила полей);
   - «Скачать с wiki» — GET страницы (body.storage + version), парсинг таблицы 18 колонок;
   - «Расхождения» — сравнение: новых / изменённых / совпавших;
   - «Бэкап прежних данных» — сохранение текущего состояния страницы в `backups\wiki_<дата-время>.json` (рядом с exe);
   - «Применить изменения» — merge (прежние строки + обновлённые поля + новые строки), авто-бэкап, PUT версии+1;
   - «Восстановить из бэкапа» — возврат прежних данных (PUT).
4. **Правила заполнения полей** применяются ТОЛЬКО к объектам со статусом «Используется в АИС» (SQL Table):
   - «Что переносить в PostgreSQL» (`to_postgres`) = `DDL/Данные`;
   - «УЖЕ ОПИСАНА РАНЕЕ» (`described_earlier`) = `YES`;
   - «Мастер система» (`master_system`) = `AIS` (БД golden) / `SYBASE` (БД mis).

## Установка доступа к wiki (однократно, вне git)

1. Создать файл секрета (пароль Confluence, без логина, одной строкой, без перевода строки в конце):
   - путь: `%USERPROFILE%\.ais-secrets\opencode\confluence_password.txt`
   - пример создания в PowerShell:
     `New-Item -ItemType Directory -Force -Path "$env:USERPROFILE\.ais-secrets\opencode" | Out-Null`
     `Set-Content -Path "$env:USERPROFILE\.ais-secrets\opencode\confluence_password.txt" -Value "ВАШ_ПАРОЛЬ" -NoNewline -Encoding Ascii`
   - или через сервис «ПАРОЛЬ» (Setup-Secrets.exe, вкладка «OpenCode / MCP (вне Git)»).
2. Указать логин API в файле `param.ini` (рядом с exe) в секции:

   ```
   [CONFLUENCE]
   Url=https://wiki.renins.com
   PageId=985143066
   User=ВАШ_ЛОГИН
   ```

   (секция уже присутствует в эталонном `param.ini`; значение `User` пустое — впишите логин).
3. Запустить ДО_NEXT, открыть вкладку «🛰 Wiki», нажать «Скачать с wiki».
   Все значения URL/PageId/User можно поменять прямо в полях вкладки перед нажатием.

## Примечания

- `param.ini` «ведёт» сама программа (место работы, дата версии) — НЕ заменяйте файл целиком при обновлении ПО: программа сама обновит дату; секцию `[CONFLUENCE]` достаточно добавить один раз.
- Бэкапы wiki лежат в папке `backups\` рядом с exe (JSON: id, version, title, bodyHtml) — не удалять без необходимости.
- Пароль/логин в Git не попадают: файл секрета вне репозитория, в `param.ini` секрет НЕ хранится.