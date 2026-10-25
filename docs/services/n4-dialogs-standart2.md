# Все ДО NEXT4 — приведение к СТАНДАРТ2 (замечание GOVT id=19)

**Дата:** 25.10.2026
**Замечание:** `C:\AIS\data\govt-pult\tasks.json`, запись `Id=19` от 25.10.2026 16:54
**Статус:** выполнено, проверено машинными измерениями
**Стандарт:** `C:\AIS\AI\Service\Specs\STANDART2\service-spec.md` (версия 1.3)

---

## 1. Что просил пользователь (дословно)

> Все ДО NEXT4 (и главное `N4.Rudiment.exe` и вспомогательные — типа ДО ЦЕПОЧКА …) —
> привести в соответствие с СТАНДАРТ2 (особенно на кнопки — овальность, блеск, 3D,
> цветовой градиент. Овальное окно, Title — синего цвета …).

Из замечания следуют четыре обязательных требования:

| № | Требование | Раздел СТАНДАРТ2 |
|---|---|---|
| 1 | Овальное окно, без квадратных углов и без системной (акцентной, коричневой) рамки | §4.1, §4.2 |
| 2 | Шапка (Title) светло-синяя, заголовок тёмно-синий с 3D-тенью | §5, §5.1 |
| 3 | Кнопки овальные, с блеском, 3D и цветовым градиентом (синие, зелёные, красные) | §6 |
| 4 | Прогресс-бар и выделение строк таблиц — по стандарту | §7, §8.1 |

---

## 2. Причина прежнего вида (почему «не как в СТАНДАРТ2»)

В окнах NEXT4 не было ни одного из механизмов стандарта:

1. окно имело системную рамку и системную шапку — её цвет берётся из акцента рабочего
   места (на рабочем месте пользователя — коричневый), а углы остаются прямыми;
2. кнопки были «плоскими»: локальные стили `ToolBtn` / `ActionBtn` / `WarnBtn` / `NavBtn`
   задавали только сплошной цвет, без градиента, блика и скругления;
3. прогресс-бар был одноцветным (`StdProgress`: Height 16, Foreground `#2D7D2D`);
4. фоном шапки внутри содержимого служила тёмно-синяя полоса `#1A3A60` с белым текстом.

Отдельно: у безрамочного **непрозрачного** окна (`WindowStyle=None`, `AllowsTransparency=False`)
композитор DWM всё равно рисует прямоугольную non-client рамку и красит её системным
акцентом. Регион окна (`SetWindowRgn`) её не отсекает — поэтому одних `CornerRadius`
в разметке недостаточно (это же было причиной замечаний id=3 и id=16).

---

## 3. Что сделано

### 3.1. Общая тема NEXT4 (единый источник истины)

Создан канон `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Standard2\`:

| Файл | Назначение |
|---|---|
| `Std2Theme.xaml` | общая тема: глянцевые кнопки (синяя, зелёная, красная, светлая, нейтральная), глянцевый прогресс-бар, овальные поля, цвета выделения строк таблиц (§8.1), подсказки |
| `Std2Chrome.cs` | `Std2Chrome.Apply(окно)` — отключение рамки DWM (`DWMWA_NCRENDERING_POLICY`), физический регион окна (`CreateRoundRectRgn` + `SetWindowRgn`, радиус 18/14), ресайз `WM_NCHITTEST`; `Std2TitleBar` — шапка `#807080B0` с 3D-заголовком и кнопками `━ ☐ ✕` |
| `sync_theme.py` | копирование канона в проекты (`<Проект>\Theme\`), режим `--check` |
| `apply_std2.py` | приведение разметки окон: безрамочный режим, обёртка с овальной рамкой, шапка, перевод локальных стилей кнопок на глянцевые |
| `fix_std2_details.py` | тёмные полосы-«шапки» → светлые панели `#D8E2EC`; `StdProgress` → глянцевый `Std2ProgressBar` |
| `fix_dialog_buttons.py` | главные кнопки диалогов (OK/Отмена) → 120×44 Primary/Secondary |
| `inject_chrome_apply.py` | явный вызов `Std2Chrome.Apply(this)` в код-бихайнде каждого окна |
| `backup_<метка>\` | резервные копии исходной разметки до правки |

Тема копируется в каждый проект как `<Проект>\Theme\Std2Theme.xaml` и
`<Проект>\Theme\Std2Chrome.cs` (реальные файлы, не ссылки) — так машинная проверка
DoKit (`docheck`, правило «форма окна») находит признаки региона окна и отключения
рамки DWM в исходниках самого ДО.

### 3.2. Окна, приведённые к стандарту (17 окон в 4 ДО)

| ДО | Окна |
|---|---|
| `N4.Rudiment` (главное) | `MainWindow`, `ChainWindow` (ДО ЦЕПОЧКА), `EditObjectWindow`, `ExportOptionsWindow`, `ReconWindow`, `SelfTestWindow`, `SourcesWindow` |
| `N4.Rudiment.Team` | `MainWindow`, `ChainWindow`, `ConflictsWindow`, `EditObjectWindow`, `ExportOptionsWindow`, `JournalWindow`, `SourcesWindow`, `UpdateWindow` |
| `N4.GUI` | `MainWindow` |
| `N4.JFR.Flusher.Gui` | `MainWindow` |

В каждом окне:

1. `WindowStyle="None"`, `AllowsTransparency="False"`, `Topmost="False"`, `ShowInTaskbar="True"`;
2. корневой `Border CornerRadius="18" BorderBrush="#1A3A60"` и сетка `40 / *`;
3. первая строка — `std2:Std2TitleBar` (шапка `#807080B0`, 3D-заголовок, подзаголовок,
   кнопки `━ ☐ ✕` 40×36, перетаскивание и двойной щелчок для разворота);
4. локальные стили кнопок переведены на общие глянцевые: `ToolBtn` → синяя,
   `ActionBtn` → зелёная, `WarnBtn` → красная, `NavBtn` → светлая;
   `PrimaryButton`/`DangerButton`/`DisabledButton` ДО JFR — так же;
5. главные кнопки диалогов («OK — применить», «Экспорт», «Отмена») — 120×44
   Primary/Secondary по §6;
6. тёмно-синие полосы внутри содержимого заменены светлыми панелями `#D8E2EC`
   с текстом `#1A3A60` (шапку теперь рисует только `Std2TitleBar`);
7. прогресс-бар — глянцевый `Std2ProgressBar` (§7: трек `#E2E8F0 → #CBD5E0`,
   индикатор `#2A5080 → #87CEEB`, блик сверху).

### 3.3. Попутно исправленные дефекты (без них окна не открывались)

| Дефект | Причина | Исправление |
|---|---|---|
| `N4.GUI` падал при запуске (`NullReferenceException`) | фильтр `ApplyPbFilter` / `ApplySqlFilter` / `LinkFilter` выполнялся до загрузки данных: `CollectionViewSource.GetDefaultView(null)` возвращает `null` | добавлена защита `if (Grid?.ItemsSource == null) return;` и проверка `view == null` |
| `N4.JFR.Flusher.Gui` — окно не появлялось, в журнале `InvalidOperationException` | `TextBox.Text` привязан `Mode=TwoWay` к свойствам только для чтения (`WarnAfterSec`, `DeadAfterSec`) | привязки переведены в `Mode=OneWay` (3 шт.), новых ошибок в журнале нет |

---

## 4. Проверка (цифры, а не обещания)

### 4.1. Сборка

| Проект | Ошибок | Предупреждений |
|---|---|---|
| `N4.Rudiment` | 0 | 428 (прежние, `CS8618`/`CS0067`) |
| `N4.Rudiment.Team` | 0 | 130 |
| `N4.GUI` | 0 | 72 |
| `N4.JFR.Flusher.Gui` | 0 | 0 |

Перед каждой сборкой запущенные экземпляры закрывались (иначе MSB3027 — занятый `exe`).

### 4.2. Форма окна (внешний замер `win_shape_probe.py`)

| ДО | Кадр DWM = окно (рамки нет) | Регион окна | Угол (2,2) | Кромка (ш/2, 2) | `WS_THICKFRAME` |
|---|---|---|---|---|---|
| `N4.Rudiment` | да | тип 3 (COMPLEX), есть | вне региона (срезан) | внутри | есть |
| `N4.Rudiment.Team` | да | есть | вне региона | внутри | есть (профиль угла: x=18 → y=0) |
| `N4.GUI` | да | тип 3, есть | вне региона | внутри | есть |
| `N4.JFR.Flusher.Gui` | да | тип 3, 1100×750 | вне региона | внутри | есть (итог: «СООТВЕТСТВУЕТ СТАНДАРТ2») |

### 4.3. Шапка и содержимое (снимок окна `N4.Rudiment`, пиксели)

| Точка | Цвет | Что это |
|---|---|---|
| y=10–20 | `172,182,208` | шапка `#807080B0` поверх фона (светло-синяя) |
| y=30 | `26,58,96` (`#1A3A60`) | 3D-заголовок шапки |
| y=60 | `216,226,236` (`#D8E2EC`) | светлая панель под шапкой (бывшая тёмная полоса) |

### 4.4. Самопроверка и машинный контроль

| Проверка | Результат |
|---|---|
| `N4.Rudiment.exe --selftest` | 9/11 проверок OK, пропущено 2 (данные), провалов **0**, код 0 |
| `docheck` правило 13 «форма окна» | OK: `N4.Rudiment` — 7 окон, `N4.Rudiment.Team` — 8, `N4.GUI` — 1, `N4.JFR.Flusher.Gui` — 1 |

### 4.5. Сборка, которую запускает ярлык

Проверено, что ярлыки пользователя ведут именно на обновлённые сборки:

| Ярлык | Цель | Состояние |
|---|---|---|
| `C:\Users\vchaga\Desktop\AI\N4.Rudiment.lnk`, `N4. Разработка.lnk`, `N4. Ведущий.lnk` | `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Rudiment\bin\Release\net6.0-windows\N4.Rudiment.exe` | пересобрана 25.10.2026 |
| `C:\Users\vchaga\Desktop\AI\N4.Team.lnk` | `C:\AIS\Tools\N4.Rudiment.Team\N4.Rudiment.Team.exe` | перепубликована (self-contained, win-x64) и разложена; прежняя копия сохранена как `N4.Rudiment.Team.exe.bak_20261025`; замер: «СООТВЕТСТВУЕТ СТАНДАРТ2» |
| `C:\Users\vchaga\Desktop\AI\N4.GUI.exe.lnk`, `N4.JFR.Flusher.Gui.exe.lnk`, `N4.Rudiment.Team.exe.lnk` | `...\bin\Release\net6.0-windows\...` | пересобраны 25.10.2026 |

### 4.6. Что осталось по `docheck` (не относится к замечанию id=19)

У ДО NEXT4 изначально нет частей контракта СТАНДАРТ3: `--version/--help`,
сценарий `.autotest`, карточка документации в `Prod\docs\services`, короткое имя
в `do-file-mapping.md`, файл отчёта тестов. Это отдельная задача (перевод NEXT4 ДО
на СТАНДАРТ3), на внешний вид окон не влияет.

---

## 5. Как поддерживать

1. Править тему **только** в каноне `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Standard2\`.
2. Разложить по проектам: `python "C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Standard2\sync_theme.py"`
   (проверка расхождений: `--check`, код 2 — есть расхождения).
3. Новое окно NEXT4: обернуть содержимое в `Border CornerRadius="18"` + сетку `40 / *`,
   первой строкой поставить `<std2:Std2TitleBar .../>`, подключить
   `xmlns:std2="clr-namespace:N4.Standard2"`, в конструкторе вызвать
   `N4.Standard2.Std2Chrome.Apply(this)`.
4. Кнопки — только общие стили (`Std2PrimaryButton`, `Std2SecondaryButton`,
   `Std2ToolButton` и цветные варианты); «плоских» локальных заливок не добавлять.
5. Перед сборкой закрывать запущенный экземпляр ДО; после сборки измерять окно
   (`win_shape_probe.py`) и прогонять `--selftest` и `docheck`.

---

## 6. Файлы

- Канон темы: `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Standard2\`
- Разметка окон: `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Rudiment\*.xaml`,
  `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.Rudiment.Team\*.xaml`,
  `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.GUI\MainWindow.xaml`,
  `C:\AIS\AI\Prod\NEXT\NEXT4\Script\N4.JFR.Flusher.Gui\MainWindow.xaml`
- Сборки: `...\N4.Rudiment\bin\Release\net6.0-windows\N4.Rudiment.exe`,
  `...\N4.Rudiment.Team\bin\Release\net6.0-windows\N4.Rudiment.Team.exe`,
  `...\N4.GUI\bin\Release\net6.0-windows\N4.GUI.exe`,
  `...\N4.JFR.Flusher.Gui\bin\Release\net6.0-windows\N4.JFR.Flusher.Gui.exe`
- Снимки и журналы: `C:\AIS\AI\Prod\logs\do\N4.Rudiment\`,
  `C:\AIS\AI\Prod\logs\do\N4.GUI\`, `C:\AIS\AI\Prod\logs\do\N4.JFR.Flusher\`
