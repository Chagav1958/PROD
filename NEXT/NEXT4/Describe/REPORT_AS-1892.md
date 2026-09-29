# Отчёт по задаче AS-1892: Коллективная версия ДО DescribeAIS (N4.Rudiment.Team)

**Дата:** 29.09.2026  
**Ведущий:** Чага Владимир  
**Статус:** Готово к приёмке аналитика  
**Сборка:** 12:52:43, exe 154.9 MB, дистрибутивы: `\\servdev\Software\AI\AS-1892\` и `C:\AIS\Tools\N4.Rudiment.Team\`

---

## Выполненные пункты (4/4)

| № | Пункт | Статус | Детали |
|---|-------|--------|--------|
| 1 | **Журнал изменений** | ✅ Работает | `BtnJournal` → `JournalWindow`: читает `AS_1892_DescribeAIS_ChangeLog` (TOP 3000), фильтры по пользователю/объекту/датам, копирование строк, экспорт CSV. Пользователь подтвердил. |
| 2 | **Защита ручных правок при обновлении данных** | ✅ Работает | - `SavePending`: итоговые значения из `PendingChange.NewApproved/NewStatus` (устойчиво к перезагрузке)<br>- `ApplyPendingToState()`: восстановление `_approvedSet`/`_manualStatus` после `LoadDictionary`<br>- UIA-тест: правка CheckBox → повторный `BtnTestConn` → `ToggleState=1` (правка сохранилась) + статус «Несохранённых изменений: N»<br>- Закрытие: `MessageBox YesNoCancel` (Да/Нет/Отмена) |
| 3 | **Выявление противоречий «Согласовано» + «Используется в АИС»** | ✅ Работает | - Индикатор `ConflictText` (красный): «⚠ Согласовано + Используется в АИС: N»<br>- Кнопка `BtnConflicts` → `ConflictsWindow`: список объектов, причина (`_confirmReason`), кто/когда согласовал (последний `cl_action='set'` из `ChangeLog`), экспорт CSV/копирование<br>- Предупреждение в `DoApproveRows` (ПКМ) и `SavePending` при согласовании used-объектов<br>- Пользователь открыл окно — работает |
| 4 | **Массовое «Согласовано» для перечня** | ✅ Уже есть | ПКМ по выделенным (`Ctrl`/`Shift`) → «✅ Согласовано: установить выделенным» / «❎ Снять выделенным». Пользователь подтвердил, что это покрывает задачу. |

---

## Дополнительные улучшения

- Убрано очевидное `MessageBox` «Подключение установлено, данные загружены…»
- Переход на вкладку «Возможно рудименты» → SQL → По типам → Table — **только при первом подключении** (`_isFirstConnect`)
- Прогресс-бар (`ShowProgress`) для длительных операций
- Напоминание о несохранённых правках в `StatusDetails` после загрузки
- Pre-commit исключения для UI-тултипов (`pre-commit.allow.txt`)

---

## Изменённые файлы (commit)

```
NEXT/NEXT4/Script/N4.Rudiment.Team/MainWindow.xaml.cs
NEXT/NEXT4/Script/N4.Rudiment.Team/MainWindow.xaml
NEXT/NEXT4/Script/N4.Rudiment.Team/ConflictsWindow.xaml
NEXT/NEXT4/Script/N4.Rudiment.Team/ConflictsWindow.xaml.cs
NEXT/NEXT4/Describe/INSTRUCTION_DEPLOY_TEAM.md        (v2.1: разделы 6.2.1, 6.2.2)
pre-commit.allow.txt
```

---

## Очистка БД

- Удалены 2 артефакта `ChangeLog` 12:01PM (`aissync_start_sync_change`: `approved` set 1→1 / clear 0→0 — значение не менялось, старая версия exe)
- Журнал чистый, `ObjManual`: 1 запись (`om_approved=0`)

---

## Безопасность (подтверждено)

| Местоположение | Пароль |
|----------------|--------|
| `\\servdev\Software\AI\AS-1892\appsettings.json` | **НЕТ** (шаблон, пустые DefaultServer/Login) |
| `C:\AIS\Tools\N4.Rudiment.Team\appsettings.json` | **НЕТ** (копия шаблона) |
| `%LOCALAPPDATA%\N4.Rudiment.Team\settings.json` | **Только здесь** — DPAPI-зашифрованный (`EncryptedPassword`), если поставлена галочка «Запомнить пароль» + успешное подключение. Текущий файл: `EncryptedPassword` пустой (галочка не ставилась). |

---

## Дистрибутив

```
\\servdev\Software\AI\AS-1892\
├── N4.Rudiment.Team.exe      # 154 933 775 байт, 29.09.2026 12:52:43
├── N4.Rudiment.Team.pdb
├── appsettings.json
├── README.md                 # = INSTRUCTION_DEPLOY_TEAM.md v2.1
├── CHECKLIST.md
├── conn_example.txt
├── ddl_ais1892.sql
└── seed_statuslist.sql
```
То же в `C:\AIS\Tools\N4.Rudiment.Team\`

---

## Инструкция

**Мастер-копия:** `C:\AIS\AI\Prod\NEXT\NEXT4\Describe\INSTRUCTION_DEPLOY_TEAM.md` (v2.1)  
**В дистрибутиве:** `\\servdev\Software\AI\AS-1892\README.md`

Добавлены разделы:
- **6.2.1** Защита ручных правок при обновлении данных
- **6.2.2** Выявление противоречий: «Согласовано» + «Используется в АИС»

---

## Следующие шаги (ожидают команды)

1. **Приёмка аналитика** (Сердюков): открыть `\\servdev\Software\AI\AS-1892\N4.Rudiment.Team.exe`, внести правки (Согласовано/СТАТУС), нажать **«💾 Сохранить изменения»** → фактическая запись в `ObjManual` + `ChangeLog`.
2. **GitHub push — задача СНЯТА** (30.09.2026, по решению пользователя): коммиты только локально, отправка в GitHub не планируется.

---

## Знания (MCP)

- `ais-catalog` id=211: полная точка возобновления с описанием всех 4 пунктов
- `ais-catalog` id=210: предыдущая точка возобновления (до добавления противоречий)

---

**Готово к приёмке.**