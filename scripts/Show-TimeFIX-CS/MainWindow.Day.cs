using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using Microsoft.Exchange.WebServices.Data;

namespace Show_TimeFIX
{
    [Serializable]
    public class DragPayload
    {
        public string Kind { get; set; } = ""; // EV | KB | FX
        public object? Item { get; set; }
    }

    /// <summary>Строка панели «Мои задачи» во вкладке «День»: ключ + название задачи.</summary>
    public class FixedTaskRow
    {
        public string Key { get; set; } = "";
        public string Name { get; set; } = "";
    }

    public partial class MainWindow
    {
        private const int DayStartMin = 570;   // 09:30
        private const int DayEndMin = 1110;    // 18:30
        private const int SlotMin = 30;        // клетка шкалы, мин
        private const int StepMin = 15;        // шаг изменения блоков (кратность), мин — запрос 09.10.2026
        private const double SlotH = 34.0;
        private const double StepH = SlotH / 2.0;   // высота шага 15 минут
        private const int GutterW = 62;        // ширина жёлоба со шкалой времени (не перекрывается блоками)

        private bool _dayUiReady;
        private Point _dragStart;
        private TimeEntry? _moving;
        private DateTime _movePrevStart, _movePrevEnd;
        private bool _resizing;
        private bool _resizingTop;
        /// <summary>Режим точного изменения размера: удерживать CTRL и тащить захват снизу блока.</summary>
        private bool CtrlResize =>
            (Keyboard.Modifiers & ModifierKeys.Control) == ModifierKeys.Control;

        private bool _draggingDayBlock;

        private void InitDayUi()
        {
            _dayUiReady = true;
            dayScroll.SizeChanged += (s, e) => RefreshDayTimeline();
            // CTRL нажали уже при наведении — открытое окно-подсказку убираем сразу.
            PreviewKeyDown += (s, e) =>
            {
                if (e.Key == Key.LeftCtrl || e.Key == Key.RightCtrl) HideDayHover();
            };
            RefreshResourcePanels();
            RefreshDayTimeline();
        }

        private void UpdateDayViews()
        {
            RefreshDayTimeline();
            SetDaySummary((dpDay.SelectedDate ?? DateTime.Today).Date);
        }

        private void RefreshResourcePanels()
        {
            if (!_dayUiReady) return;
            var date = (dpDay.SelectedDate ?? DateTime.Today).Date;

            // Мероприятия: показываем не только тему встречи, но и ЗАДАЧУ, в которую пойдёт списание.
            var evs = GetDayEvents(date);
            foreach (var ev in evs)
            {
                ev.TargetTask = (_settings.ResolveTaskForSubject(ev.Subject) ?? _settings.DefaultMeetingTask ?? "").Trim();
                var n = TaskNameOf(ev.TargetTask);
                ev.TargetTaskLine = string.IsNullOrEmpty(ev.TargetTask)
                    ? ""
                    : "→ " + ev.TargetTask + (string.IsNullOrEmpty(n) ? "" : "  " + n);
            }
            lbEvents.ItemsSource = evs;

            lbKanban.ItemsSource = _kanban;
            lbFixed.ItemsSource = _settings.FixedTaskKeys
                .Select(k => new FixedTaskRow { Key = k, Name = TaskNameOf(k) }).ToList();
        }

        private void RefreshDayTimeline()
        {
            if (dayCanvas == null) return;
            HideDayHover();
            HideLiveBadge();
            dayCanvas.Children.Clear();
            if (dayGutter != null) dayGutter.Children.Clear();

            double avail = dayScroll != null && dayScroll.ActualWidth > 40 ? dayScroll.ActualWidth : 0;
            dayCanvas.Width = Math.Max(320, avail - 16 - GutterW);
            int slots30 = (DayEndMin - DayStartMin) / SlotMin;
            double height = slots30 * SlotH;
            dayCanvas.Height = height;
            if (dayGutter != null) { dayGutter.Width = GutterW; dayGutter.Height = height; }

            // Сетка рисуется с шагом 15 минут: каждые 30 мин — заметная линия, между ними — светлая.
            // Так видно, куда встанет блок при кратности 15 мин (запрос пользователя 09.10.2026).
            int steps15 = (DayEndMin - DayStartMin) / StepMin;
            for (int s = 0; s <= steps15; s++)
            {
                int m = DayStartMin + s * StepMin;
                double top = (m - DayStartMin) / (double)SlotMin * SlotH;
                bool onHalf = m % SlotMin == 0;      // :00 / :30
                bool onHour = m % 60 == 0;

                var sep = new Border
                {
                    Width = dayCanvas.Width, Height = 1,
                    Background = new SolidColorBrush(onHalf
                        ? Color.FromRgb(226, 226, 226)
                        : Color.FromRgb(240, 240, 240))
                };
                Canvas.SetTop(sep, top); dayCanvas.Children.Add(sep);

                // Шкала времени рисуется в ОТДЕЛЬНОМ жёлобе — блоки её не перекрывают.
                if (dayGutter == null || !onHalf) continue;
                var lbl = new TextBlock
                {
                    Text = $"{m / 60:00}:{m % 60:00}",
                    FontSize = onHour ? 11 : 10,
                    FontWeight = onHour ? FontWeights.Bold : FontWeights.Normal,
                    Foreground = onHour ? new SolidColorBrush(Color.FromRgb(70, 70, 70)) : Brushes.Gray,
                    Width = GutterW - 18, TextAlignment = TextAlignment.Right,
                    Margin = new Thickness(0, 2, 0, 0)
                };
                Canvas.SetLeft(lbl, 6); Canvas.SetTop(lbl, top);
                dayGutter.Children.Add(lbl);

                var gsep = new Border
                {
                    Width = 1, Height = SlotH,
                    Background = new SolidColorBrush(Color.FromRgb(216, 216, 216))
                };
                Canvas.SetLeft(gsep, GutterW - 1); Canvas.SetTop(gsep, top);
                dayGutter.Children.Add(gsep);
            }
            foreach (var e in _dayRows.OrderBy(x => x.Start)) AddBlockVisual(e);
            UpdateDayTotals();
        }

        private void AddBlockVisual(TimeEntry e)
        {
            int startMin = (int)(e.Start - e.Start.Date).TotalMinutes;
            int endMin = (int)(e.End - e.End.Date).TotalMinutes;
            if (endMin <= startMin) endMin = startMin + StepMin;
            double top = (startMin - DayStartMin) / (double)SlotMin * SlotH;
            double h = Math.Max(StepH, (endMin - startMin) / (double)SlotMin * SlotH);

            Color bg, brd;
            if (e.IsExisting) { bg = Color.FromRgb(200, 230, 201); brd = Color.FromRgb(76, 175, 80); }
            else if (e.Kind == "EV") { bg = Color.FromRgb(227, 242, 253); brd = Color.FromRgb(33, 150, 243); }
            else if (e.Kind == "KB") { bg = Color.FromRgb(232, 245, 233); brd = Color.FromRgb(76, 175, 80); }
            else { bg = Color.FromRgb(236, 239, 241); brd = Color.FromRgb(144, 164, 174); }

            var block = new Border
            {
                Width = Math.Max(120, dayCanvas.Width - 8), CornerRadius = new CornerRadius(4),
                Background = new SolidColorBrush(bg), BorderBrush = new SolidColorBrush(brd),
                BorderThickness = new Thickness(1), Tag = e, Cursor = Cursors.SizeAll,
                ClipToBounds = true,
                Height = Math.Max(StepH, h) - 2
            };
            Canvas.SetLeft(block, 4); Canvas.SetTop(block, top + 1);

            var sp = new StackPanel { Margin = new Thickness(4, 2, 22, 2) };
            var cands = new List<string>();
            if (!string.IsNullOrEmpty(e.TaskKey)) cands.Add(e.TaskKey);
            foreach (var k in _kanban.Select(x => x.Key)) if (!cands.Contains(k)) cands.Add(k);
            foreach (var k in _settings.FixedTaskKeys) if (!cands.Contains(k)) cands.Add(k);
            if (!string.IsNullOrEmpty(_settings.DefaultMeetingTask) && !cands.Contains(_settings.DefaultMeetingTask)) cands.Add(_settings.DefaultMeetingTask);
            var combo = new ComboBox { FontSize = 11, Height = 20, ItemsSource = cands, SelectedItem = e.TaskKey };
            combo.SelectionChanged += (s, a) =>
            {
                if (combo.SelectedItem is string kk)
                {
                    e.TaskKey = kk;
                    // Смена задачи у НЕ-мероприятия: пустой комментарий заполняем
                    // комментарием списания по умолчанию (вкладка «Соответствия»).
                    if (e.Kind != "EV" && !e.IsMeeting && string.IsNullOrWhiteSpace(e.Comment))
                        e.Comment = _settings.ResolveDefaultComment(kk);
                    UpdateDayViews();
                }
            };
            sp.Children.Add(combo);
            var timeText = new TextBlock
            {
                Text = $"{e.Start:HH:mm}-{e.End:HH:mm}   {e.TaskKey}",
                FontSize = 11, FontWeight = FontWeights.Bold, TextWrapping = TextWrapping.Wrap
            };
            sp.Children.Add(timeText);

            // Живой показ изменяемого времени прямо во время перетаскивания/изменения размера
            // (запрос пользователя 09.10.2026): и в самом блоке, и всплывающей плашкой с длительностью.
            void LiveShow(int sm, int en)
            {
                if (en <= sm) en = sm + StepMin;
                timeText.Text = $"{Hm(sm)}-{Hm(en)}   {e.TaskKey}";
                ShowLiveBadge(block, $"{Hm(sm)}-{Hm(en)}  ({MinutesText(en - sm)})");
            }
            // Название задачи — чтобы было понятно, что именно она закрывает/решает.
            var nameInBlock = TaskNameOf(e.TaskKey);
            if (!string.IsNullOrEmpty(nameInBlock))
                sp.Children.Add(new TextBlock
                {
                    Text = nameInBlock, FontSize = 10, TextWrapping = TextWrapping.Wrap,
                    Foreground = new SolidColorBrush(Color.FromRgb(26, 58, 96))
                });
            var restInBlock = RemainingText(e.TaskKey);
            if (!string.IsNullOrEmpty(restInBlock))
                sp.Children.Add(new TextBlock
                {
                    Text = restInBlock, FontSize = 10,
                    Foreground = Brushes.DarkSlateGray, TextWrapping = TextWrapping.Wrap
                });
            // Короткая подсказка под номером задачи (запрос пользователя 08.10.2026):
            // если есть мероприятие (комментарий) — показываем часть его, иначе название задачи без
            // префиксов «SYBASE./AIS./РАЗРАБОТКА.».
            var shortHint = "";
            if (!string.IsNullOrEmpty(e.Comment))
                shortHint = e.Comment.Length > 42 ? e.Comment.Substring(0, 42) + "…" : e.Comment;
            else if (!string.IsNullOrEmpty(e.TaskKey))
                shortHint = TaskText.ShortName(TaskNameOf(e.TaskKey));
            if (!string.IsNullOrEmpty(shortHint))
                sp.Children.Add(new TextBlock
                {
                    Text = shortHint, FontSize = 10, FontStyle = FontStyles.Italic,
                    Foreground = Brushes.DimGray, TextWrapping = TextWrapping.Wrap
                });
            if (!string.IsNullOrEmpty(e.Comment))
                sp.Children.Add(new TextBlock
                {
                    Text = (e.Kind == "EV" ? "мероприятие: " : "") + e.Comment,
                    FontSize = 11, TextWrapping = TextWrapping.Wrap, Foreground = Brushes.DimGray
                });

            var grip = new Border
            {
                Height = 6, Cursor = Cursors.SizeNS,
                Background = new SolidColorBrush(Color.FromArgb(110, 0, 0, 0)),
                ToolTip = "Потяните за полоску снизу блока — изменится длительность списания.\n" +
                          "Если поверх блока мешает увеличенная подсказка — нажмите CTRL, она исчезнет."
            };
            // Верхняя ручка — меняет НАЧАЛО списания (раньше верхняя граница не двигалась,
            // запрос пользователя 08.10.2026: «уменьшить верхнюю часть мероприятия не получалось»).
            var topGrip = new Border
            {
                Height = 6, Cursor = Cursors.SizeNS,
                Background = new SolidColorBrush(Color.FromArgb(150, 21, 101, 192)),
                ToolTip = "Потяните за полоску СВЕРХУ блока — изменится начало списания.\n" +
                          "Длительность при этом сохраняется: верх поднимается/опускается, низ на месте."
            };
            var dock = new DockPanel();
            DockPanel.SetDock(topGrip, Dock.Top);
            DockPanel.SetDock(grip, Dock.Bottom);
            dock.Children.Add(topGrip);
            dock.Children.Add(grip);
            dock.Children.Add(sp);

            // Кнопка удаления блока в правом верхнем углу (запрос пользователя 09.10.2026).
            // Удаляет блок только из ПЛАНА дня на экране — в Jira ничего не удаляется.
            var btnDel = new Button
            {
                Content = "✕", Width = 17, Height = 17, Padding = new Thickness(0),
                FontSize = 10, FontWeight = FontWeights.Bold,
                Background = Brushes.Transparent, BorderThickness = new Thickness(0),
                Foreground = Brushes.Firebrick, Cursor = Cursors.Hand,
                HorizontalAlignment = HorizontalAlignment.Right,
                VerticalAlignment = VerticalAlignment.Top,
                Margin = new Thickness(0, 4, 3, 0),
                ToolTip = "Удалить этот блок из плана дня.\nВ Jira ничего не удаляется — записи удаляются только кнопками «Откатить» или «Перезаписать день»."
            };
            // Кнопка удаления: при нажатии удаляет блок из _dayRows (план дня на экране).
            // Drag-source на кнопке не блокирует клик — перетаскивание блока захватывается
            // обработчиком block.MouseLeftButtonDown ниже.
            btnDel.Click += (s, a) => { HideDayHover(); _dayRows.Remove(e); UpdateDayViews(); };

            var rootGrid = new Grid();
            rootGrid.Children.Add(dock);
            rootGrid.Children.Add(btnDel);
            block.Child = rootGrid;

            var cm = new ContextMenu();
            cm.Items.Add(MenuItemFor("Сдвинуть +30 мин", () => Shift(e, 30)));
            cm.Items.Add(MenuItemFor("Сдвинуть −30 мин", () => Shift(e, -30)));
            cm.Items.Add(MenuItemFor("Сдвинуть +15 мин", () => Shift(e, 15)));
            cm.Items.Add(MenuItemFor("Сдвинуть −15 мин", () => Shift(e, -15)));
            cm.Items.Add(MenuItemFor("Начало +30 мин (низ на месте)", () => ShiftStart(e, 30)));
            cm.Items.Add(MenuItemFor("Начало −30 мин (низ на месте)", () => ShiftStart(e, -30)));
            cm.Items.Add(MenuItemFor("Начало +15 мин (низ на месте)", () => ShiftStart(e, 15)));
            cm.Items.Add(MenuItemFor("Начало −15 мин (низ на месте)", () => ShiftStart(e, -15)));
            cm.Items.Add(new Separator());
            cm.Items.Add(MenuItemFor("Длительность +15 мин", () => ResizeEntry(e, 15)));
            cm.Items.Add(MenuItemFor("Длительность −15 мин", () => ResizeEntry(e, -15)));
            cm.Items.Add(new Separator());
            cm.Items.Add(MenuItemFor("Изменить время…", () => EditTimeDialog(e)));
            cm.Items.Add(MenuItemFor("Выбрать задачу…", () =>
            {
                var t = AskTaskForEvent(e.Comment);
                if (!string.IsNullOrEmpty(t)) { e.TaskKey = t; UpdateDayViews(); }
            }));
            cm.Items.Add(MenuItemFor("×2 длительность", () => ResizeEntry(e, e.Minutes)));
            cm.Items.Add(MenuItemFor("÷2 длительность", () => ResizeEntry(e, -e.Minutes / 2)));
            cm.Items.Add(MenuItemFor("Поменять задачу с соседом", () => SwapTaskWithNext(e)));
            cm.Items.Add(MenuItemFor("Удалить", () => { _dayRows.Remove(e); UpdateDayViews(); }));
            block.ContextMenu = cm;

            block.MouseLeftButtonDown += (s, a) =>
            {
                if (IsInCombo(a.OriginalSource as DependencyObject)) return;
                _moving = e; _movePrevStart = e.Start; _movePrevEnd = e.End;
                _draggingDayBlock = false; // сбро флаг перед началом нового переноса
                HideDayHover();          // увеличенная подсказка не должна мешать переносу
                block.CaptureMouse(); a.Handled = true;
            };
            block.MouseMove += (s, a) =>
            {
                if (_moving != e || a.LeftButton != MouseButtonState.Pressed) return;
                double newTop = SnapTop(a.GetPosition(dayCanvas).Y - 10);
                newTop = Math.Max(0, Math.Min(dayCanvas.Height - block.Height, newTop));
                Canvas.SetTop(block, newTop);
                int sm = DayStartMin + (int)Math.Round(newTop / StepH) * StepMin;
                LiveShow(sm, sm + e.Minutes);
                // Если блок перетаскивается и курсор выходит за пределы canvas — запомнить флаг
                if (!_draggingDayBlock)
                {
                    var pos = a.GetPosition(dayCanvas);
                    if (pos.X < -10 || pos.X > dayCanvas.Width + 10 ||
                        pos.Y < -10 || pos.Y > dayCanvas.Height + 10)
                        _draggingDayBlock = true;
                }
            };
            block.MouseLeftButtonUp += (s, a) =>
            {
                if (_moving != e) return;
                block.ReleaseMouseCapture();
                if (_draggingDayBlock)
                {
                    // Пользователь перетаскивал блок заCanvas — удаляем его из плана дня
                    _dayRows.Remove(e);
                    UpdateDayViews();
                }
                else
                {
                    CommitMove(e, Canvas.GetTop(block));
                }
                _moving = null; HideLiveBadge(); UpdateDayViews();
            };

            grip.MouseLeftButtonDown += (s, a) => { _resizing = true; HideDayHover(); HideLiveBadge(); grip.CaptureMouse(); a.Handled = true; };
            grip.MouseMove += (s, a) =>
            {
                if (!_resizing) return;
                double newH = SnapHeight(a.GetPosition(dayCanvas).Y - Canvas.GetTop(block));
                block.Height = Math.Max(StepH, newH);
                int sm = Mins(e.Start);
                int em = sm + (int)Math.Round(block.Height / StepH) * StepMin;
                LiveShow(sm, em > sm ? em : sm + StepMin);
            };
            grip.MouseLeftButtonUp += (s, a) =>
            {
                if (!_resizing) return; _resizing = false; grip.ReleaseMouseCapture();
                CommitResize(e, Canvas.GetTop(block), block.Height); HideLiveBadge(); UpdateDayViews();
            };

            // --- Изменение НАЧАЛА верхней ручкой (низ блока остаётся на месте) ---
            topGrip.MouseLeftButtonDown += (s, a) =>
            {
                _resizingTop = true; _movePrevStart = e.Start; _movePrevEnd = e.End;
                HideDayHover(); HideLiveBadge(); topGrip.CaptureMouse(); a.Handled = true;
            };
            topGrip.MouseMove += (s, a) =>
            {
                if (!_resizingTop) return;
                double bottom = Canvas.GetTop(block) + block.Height;      // низ неподвижен
                double newTop = SnapTop(a.GetPosition(dayCanvas).Y - 3);
                newTop = Math.Max(0, Math.Min(bottom - StepH, newTop));
                Canvas.SetTop(block, newTop);
                block.Height = bottom - newTop;
                int sm = DayStartMin + (int)Math.Round(newTop / StepH) * StepMin;
                LiveShow(sm, Mins(e.End));
            };
            topGrip.MouseLeftButtonUp += (s, a) =>
            {
                if (!_resizingTop) return;
                _resizingTop = false; topGrip.ReleaseMouseCapture();
                CommitResizeTop(e, Canvas.GetTop(block), block.Height);
                HideLiveBadge(); UpdateDayViews();
            };

            block.MouseEnter += (s, a) => ShowDayHover(block, e);
            block.MouseLeave += (s, a) => HideDayHover();

            dayCanvas.Children.Add(block);
        }

        private Border? _dayHover;

        private void ShowDayHover(Border source, TimeEntry e)
        {
            // Точный режим (удерживается CTRL): окно НЕ увеличивается, чтобы не мешать
            // изменению размера мышью (запрос пользователя 08.10.2026).
            if (CtrlResize) { HideDayHover(); return; }
            if (dayOverlay == null) return;
            HideDayHover();
            double w = Math.Max(source.ActualWidth, 460);
            var pos = source.TranslatePoint(new Point(0, 0), dayOverlay);
            if (pos.X + w > dayOverlay.ActualWidth) w = Math.Max(source.ActualWidth, dayOverlay.ActualWidth - pos.X - 6);
            var card = new Border
            {
                Width = w, CornerRadius = new CornerRadius(6), Padding = new Thickness(8, 6, 8, 6),
                Background = new SolidColorBrush(Color.FromRgb(245, 250, 255)),
                BorderBrush = new SolidColorBrush(Color.FromRgb(33, 150, 243)),
                BorderThickness = new Thickness(2), IsHitTestVisible = false,
                Effect = new System.Windows.Media.Effects.DropShadowEffect
                { Color = Colors.Black, BlurRadius = 12, ShadowDepth = 2, Opacity = 0.45 }
            };
            var sp = new StackPanel();
            sp.Children.Add(new TextBlock
            {
                Text = $"{e.Start:HH:mm}-{e.End:HH:mm}   {e.TaskKey}",
                FontSize = 13, FontWeight = FontWeights.Bold
            });
            if (!string.IsNullOrEmpty(e.Comment))
                sp.Children.Add(new TextBlock
                {
                    Text = (e.Kind == "EV" ? "Мероприятие: " : "") + e.Comment,
                    FontSize = 12, TextWrapping = TextWrapping.Wrap, Margin = new Thickness(0, 2, 0, 0)
                });
            var nameInCard = TaskNameOf(e.TaskKey);
            if (!string.IsNullOrEmpty(nameInCard))
                sp.Children.Add(new TextBlock
                {
                    Text = nameInCard, FontSize = 11, FontWeight = FontWeights.Bold,
                    Foreground = new SolidColorBrush(Color.FromRgb(26, 58, 96)),
                    TextWrapping = TextWrapping.Wrap, Margin = new Thickness(0, 4, 0, 0)
                });
            sp.Children.Add(new TextBlock
            {
                Text = e.IsExisting ? "Уже в Jira" : "Будет записано",
                FontSize = 10, Foreground = Brushes.Gray, Margin = new Thickness(0, 3, 0, 0)
            });
            var restInCard = RemainingText(e.TaskKey);
            if (!string.IsNullOrEmpty(restInCard))
                sp.Children.Add(new TextBlock
                {
                    Text = restInCard, FontSize = 11, Foreground = Brushes.DarkSlateGray,
                    Margin = new Thickness(0, 3, 0, 0)
                });
            card.Child = sp;
            Canvas.SetLeft(card, pos.X); Canvas.SetTop(card, pos.Y);
            dayOverlay.Children.Add(card);
            _dayHover = card;
        }

        private void HideDayHover()
        {
            if (_dayHover != null && dayOverlay != null) dayOverlay.Children.Remove(_dayHover);
            _dayHover = null;
        }

        private Border? _liveBadge;

        private static string Hm(int minutes) => $"{minutes / 60:00}:{minutes % 60:00}";

        /// <summary>Длительность словами: «1 ч 30 мин», «15 мин».</summary>
        private static string MinutesText(int minutes)
            => minutes >= 60
                ? (minutes % 60 == 0 ? $"{minutes / 60} ч" : $"{minutes / 60} ч {minutes % 60} мин")
                : $"{minutes} мин";

        /// <summary>
        /// Плашка с изменяемым временем НАД блоком — показывается прямо во время перетаскивания
        /// и изменения размера, ДО сохранения (запрос пользователя 09.10.2026).
        /// </summary>
        private void ShowLiveBadge(Border block, string text)
        {
            if (dayOverlay == null) return;
            if (_liveBadge == null)
            {
                _liveBadge = new Border
                {
                    CornerRadius = new CornerRadius(4), Padding = new Thickness(8, 3, 8, 3),
                    Background = new SolidColorBrush(Color.FromArgb(235, 33, 33, 33)),
                    IsHitTestVisible = false,
                    Child = new TextBlock
                    {
                        Foreground = Brushes.White, FontSize = 12,
                        FontWeight = FontWeights.Bold, Text = text
                    }
                };
                dayOverlay.Children.Add(_liveBadge);
            }
            else if (_liveBadge.Child is TextBlock tb) tb.Text = text;

            var pos = block.TranslatePoint(new Point(0, 0), dayOverlay);
            double left = Math.Max(4, Math.Min(Math.Max(4, dayOverlay.ActualWidth - 180), pos.X + 10));
            Canvas.SetLeft(_liveBadge, left);
            Canvas.SetTop(_liveBadge, Math.Max(2, pos.Y - 26));
        }

        private void HideLiveBadge()
        {
            if (_liveBadge != null && dayOverlay != null) dayOverlay.Children.Remove(_liveBadge);
            _liveBadge = null;
        }

        private static MenuItem MenuItemFor(string header, Action act)
        {
            var mi = new MenuItem { Header = header };
            mi.Click += (s, a) => act();
            return mi;
        }

        private static bool IsInCombo(DependencyObject? d)
        {
            while (d != null) { if (d is ComboBox) return true; d = VisualTreeHelper.GetParent(d); }
            return false;
        }

        private static double SnapTop(double top)
        {
            int step = (int)Math.Round(top / StepH);
            return step * StepH;
        }
        private static double SnapHeight(double h)
        {
            int steps = (int)Math.Round(h / StepH);
            if (steps < 1) steps = 1;
            return steps * StepH;
        }

        /// <summary>
        /// Поставить строку e на [newStartMin,newEndMin) (минуты от полуночи) и подрезать накрытых
        /// соседей так, чтобы между ними не осталось зазоров (DayLayout.ResolveOverlap).
        /// false — так нельзя: сосед стал бы короче слота или всё вылезло за границы дня.
        /// </summary>
        private bool TryPlace(TimeEntry e, int newStartMin, int newEndMin)
        {
            var all = _dayRows.OrderBy(x => x.Start).ToList();
            int selfIdx = all.FindIndex(x => ReferenceEquals(x, e));
            if (selfIdx < 0) return false;
            var mins = all.Select(x => ((int)(x.Start - x.Start.Date).TotalMinutes,
                                        (int)(x.End - x.End.Date).TotalMinutes)).ToList();
            if (!DayLayout.ResolveOverlap(mins, selfIdx, newStartMin, newEndMin,
                                          StepMin, DayStartMin, DayEndMin, out var res)) return false;
            for (int i = 0; i < all.Count; i++)
            {
                all[i].Start = all[i].Start.Date.AddMinutes(res[i].Start);
                all[i].End = all[i].Start.Date.AddMinutes(res[i].End);
            }
            return true;
        }

        /// <summary>Поставить строку по интервалу даты (TryPlace) с откатом при невозможности.</summary>
        private bool TryPlaceTime(TimeEntry e, DateTime ns, DateTime ne)
        {
            int a = (int)(ns - e.Start.Date).TotalMinutes;
            int b = (int)(ne - e.Start.Date).TotalMinutes;
            if (a < DayStartMin || b > DayEndMin || b - a < StepMin) return false;
            return TryPlace(e, a, b);
        }

        private void CommitMove(TimeEntry e, double top)
        {
            int step = (int)Math.Round(top / StepH);
            int startMin = DayStartMin + step * StepMin;
            int dur = e.Minutes;
            var ns = e.Start.Date.AddMinutes(startMin);
            var ne = ns.AddMinutes(dur);
            if (startMin < DayStartMin || ne > e.Start.Date.AddMinutes(DayEndMin))
            { e.Start = _movePrevStart; e.End = _movePrevEnd; return; }

            if (!TryPlaceTime(e, ns, ne))
            {
                if (OverlapsAny(e, ns, ne)) { e.Start = _movePrevStart; e.End = _movePrevEnd; return; }
                e.Start = ns; e.End = ne;
            }
        }

        /// <summary>
        /// Изменение НАЧАЛА верхней ручкой: низ блока остаётся на месте, верхняя граница
        /// пересчитывается по сетке 30 мин. Соседи при наезде ужимаются (TryPlaceTime),
        /// если это невозможно — блок возвращается к прежнему виду (UpdateDayViews).
        /// </summary>
        private void CommitResizeTop(TimeEntry e, double top, double height)
        {
            int steps = (int)Math.Round(height / StepH);
            if (steps < 1) steps = 1;
            int startMin = DayStartMin + (int)Math.Round(top / StepH) * StepMin;
            int endMin = startMin + steps * StepMin;
            var ns = e.Start.Date.AddMinutes(startMin);
            var ne = e.Start.Date.AddMinutes(endMin);
            if (startMin < DayStartMin || endMin > DayEndMin) { e.Start = _movePrevStart; e.End = _movePrevEnd; return; }
            if (!TryPlaceTime(e, ns, ne)) { e.Start = _movePrevStart; e.End = _movePrevEnd; }
        }

        private void CommitResize(TimeEntry e, double top, double height)
        {
            int steps = (int)Math.Round(height / StepH);
            if (steps < 1) steps = 1;
            var ne = e.Start.AddMinutes(steps * StepMin);
            if (ne > e.Start.Date.AddMinutes(DayEndMin)) return;
            if (!TryPlaceTime(e, e.Start, ne))
            {
                if (OverlapsAny(e, e.Start, ne)) return;
                e.End = ne;
            }
        }

        private bool OverlapsAny(TimeEntry self, DateTime s, DateTime en)
            => _dayRows.Any(o => !ReferenceEquals(o, self) && o.Start < en && o.End > s);

        private void Shift(TimeEntry e, int deltaMin)
        {
            var ns = e.Start.AddMinutes(deltaMin); var ne = e.End.AddMinutes(deltaMin);
            if (ns < e.Start.Date.AddMinutes(DayStartMin) || ne > e.Start.Date.AddMinutes(DayEndMin)) return;
            if (!TryPlaceTime(e, ns, ne)) return;   // соседи накрытые ужимаются сами
            UpdateDayViews();
        }

        /// <summary>Сдвинуть только НАЧАЛО строки (низ остаётся на месте) — так же, как верхняя ручка.</summary>
        private void ShiftStart(TimeEntry e, int deltaMin)
        {
            var ns = e.Start.AddMinutes(deltaMin);
            if (ns < e.Start.Date.AddMinutes(DayStartMin) || ns >= e.End) return;
            if (!TryPlaceTime(e, ns, e.End)) return;   // невозможно — оставляем как было
            UpdateDayViews();
        }

        private void ResizeEntry(TimeEntry e, int deltaMin)
        {
            var ne = e.End.AddMinutes(deltaMin);
            if (ne <= e.Start) return;
            if (ne > e.Start.Date.AddMinutes(DayEndMin)) return;
            if (!TryPlaceTime(e, e.Start, ne)) return;
            UpdateDayViews();
        }

        private void SwapTaskWithNext(TimeEntry e)
        {
            var next = _dayRows.Where(o => o.Start > e.Start).OrderBy(o => o.Start).FirstOrDefault();
            if (next == null) return;
            (e.TaskKey, next.TaskKey) = (next.TaskKey, e.TaskKey);
            UpdateDayViews();
        }

        private void UpdateDayTotals()
        {
            if (lblDayTotals == null) return;
            int total = _dayRows.Sum(x => x.Minutes);
            var byTask = _dayRows.GroupBy(x => string.IsNullOrEmpty(x.TaskKey) ? "(без задачи)" : x.TaskKey)
                .Select(g => $"{g.Key}: {g.Sum(x => x.Minutes) / 60.0:F1} ч");
            var sb = new System.Text.StringBuilder();
            sb.Append($"Итог: {total} мин ({total / 60.0:F1} ч) из 480\n");
            sb.Append(string.Join("\n", byTask));
            var rest = BuildRemainingLines();
            if (rest.Count > 0)
                sb.Append("\n\nОстатки (Jira, с учётом плана):\n").Append(string.Join("\n", rest));
            lblDayTotals.Text = sb.ToString();
            var issues = DayValidation.Validate(_dayRows.Select(x => (x.Start, x.End)).ToList());
            // Контроль блоков-встреч по календарю: начало обязано совпадать (09.10.2026).
            issues.AddRange(MeetingValidation.Validate(_dayRows));
            lblDayIssues.Text = issues.Count == 0 ? "Проверка: ок" : "Замечания:\n" + string.Join("\n", issues);
        }

        /// <summary>
        /// Сколько остаётся в задаче, если принять текущий вариант списания на доске.
        /// Учитываются только строки, ещё НЕ записанные в Jira (записанные уже уменьшили остаток).
        /// </summary>
        private string RemainingText(string taskKey)
        {
            var iss = string.IsNullOrEmpty(taskKey) ? null : _kanban.FirstOrDefault(x => x.Key == taskKey);
            if (iss == null || iss.RemainingSeconds <= 0) return "";
            long remain = iss.RemainingSeconds;
            long planned = (long)_dayRows.Where(x => x.TaskKey == taskKey && !x.IsExisting).Sum(x => x.Minutes) * 60;
            string head = $"остаток {HoursOf(remain)}";
            if (planned <= 0) return head;
            return $"{head} − сегодня {HoursOf(planned)} → {HoursOf(remain - planned)}";
        }

        private static string HoursOf(long seconds) => TimeFormat.Hours((int)(seconds / 60));

        /// <summary>Строки «остаток → станет» по всем задачам доски (для правой панели итогов).</summary>
        private List<string> BuildRemainingLines()
        {
            var res = new List<string>();
            foreach (var g in _dayRows.Where(x => !string.IsNullOrEmpty(x.TaskKey)).GroupBy(x => x.TaskKey))
            {
                var iss = _kanban.FirstOrDefault(x => x.Key == g.Key);
                if (iss == null || iss.RemainingSeconds <= 0) continue;
                long planned = (long)g.Where(x => !x.IsExisting).Sum(x => x.Minutes) * 60;
                res.Add(planned > 0
                    ? $"{g.Key}: {HoursOf(iss.RemainingSeconds)} − {HoursOf(planned)} → {HoursOf(iss.RemainingSeconds - planned)}"
                    : $"{g.Key}: {HoursOf(iss.RemainingSeconds)}");
            }
            return res;
        }

        // ---------- drag&drop из панели ресурсов ----------
        private void Resource_PreviewMouseLeftButtonDown(object sender, MouseButtonEventArgs e)
            => _dragStart = e.GetPosition(null);

        private void Resource_MouseMove(object sender, MouseEventArgs e)
        {
            if (e.LeftButton != MouseButtonState.Pressed) return;
            var pos = e.GetPosition(null);
            if (Math.Abs(pos.X - _dragStart.X) < 6 && Math.Abs(pos.Y - _dragStart.Y) < 6) return;
            if (sender is not ListBox lb || lb.SelectedItem == null) return;
            string kind = lb == lbEvents ? "EV" : lb == lbKanban ? "KB" : "FX";
            var payload = new DragPayload { Kind = kind, Item = lb.SelectedItem };
            DragDrop.DoDragDrop(lb, new DataObject(typeof(DragPayload), payload), DragDropEffects.Copy);
        }

        private void DayCanvas_DragOver(object sender, DragEventArgs e)
        {
            e.Effects = e.Data.GetDataPresent(typeof(DragPayload)) ? DragDropEffects.Copy : DragDropEffects.None;
            e.Handled = true;
        }

        private void DayCanvas_Drop(object sender, DragEventArgs e)
        {
            if (e.Data.GetData(typeof(DragPayload)) is not DragPayload p) return;
            var date = (dpDay.SelectedDate ?? DateTime.Today).Date;
            int slot = (int)Math.Round(e.GetPosition(dayCanvas).Y / SlotH);
            slot = Math.Max(0, Math.Min((DayEndMin - DayStartMin) / SlotMin - 1, slot));
            int pos = DayStartMin + slot * SlotMin;

            string task = "", comment = "";
            int evMin = -1;                    // реальная длительность мероприятия календаря (мин)
            switch (p.Kind)
            {
                case "EV":
                    if (p.Item is CalendarEntryEx ev)
                    {
                        comment = ev.Subject;
                        task = _settings.ResolveTaskForSubject(ev.Subject) ?? _settings.DefaultMeetingTask;
                        evMin = (int)(TimeUtil.RoundUp(ev.End) - TimeUtil.RoundDown(ev.Start)).TotalMinutes;
                        if (evMin < SlotMin) evMin = SlotMin;
                    }
                    break;
                case "KB":
                    if (p.Item is JiraIssue k)
                    {
                        task = k.Key;
                        // Комментарий списания по умолчанию (вкладка «Соответствия»);
                        // если не задан — название задачи из Kanban.
                        var dc = _settings.ResolveDefaultComment(task);
                        comment = string.IsNullOrWhiteSpace(dc) ? (k.Summary ?? "") : dc;
                    }
                    break;
                default:
                    // Панель «Мои задачи» отдаёт объект FixedTaskRow; раньше это была голая строка.
                    task = (p.Item as FixedTaskRow)?.Key ?? p.Item?.ToString() ?? "";
                    comment = _settings.ResolveDefaultComment(task);
                    break;
            }

            if (!TryPlaceOnDrop(date, pos, evMin, out var startMin, out var endMin))
            {
                MessageBox.Show("Нет свободного места для этого ресурса.");
                return;
            }
            _dayRows.Add(new TimeEntry
            {
                Start = date.AddMinutes(startMin), End = date.AddMinutes(endMin),
                TaskKey = task, Comment = comment, Kind = p.Kind
            });
            UpdateDayViews();
            Log("DAY", $"drop {date:yyyy-MM-dd} {startMin / 60:00}:{startMin % 60:00}-{endMin / 60:00}:{endMin % 60:00} kind={p.Kind}");
        }

        /// <summary>
        /// Размещение при броске на доску (правила из ТЗ):
        ///  • задача без ограничения на пустом месте — занимает весь свободный интервал до соседей,
        ///    но не длиннее дневной квоты (480 мин минус уже занятое);
        ///  • бросок на мероприятие/задачу — делят место пополам (у существующего блока первая половина);
        ///  • мероприятие календаря (evMin &gt; 0) — занимает свою реальную длительность в интервале.
        /// </summary>
        private bool TryPlaceOnDrop(DateTime date, int pos, int evMin, out int startMin, out int endMin)
        {
            startMin = 0; endMin = 0;
            var blocks = _dayRows.Select(x => (Start: Mins(x.Start), End: Mins(x.End))).ToList();

            var hit = DayLayout.FindHit(blocks, pos);
            if (hit != null)
            {
                var split = DayLayout.Split(hit.Value.Start, hit.Value.End, SlotMin);
                if (split.Ok)
                {
                    var host = _dayRows.FirstOrDefault(x => Mins(x.Start) == hit.Value.Start && Mins(x.End) == hit.Value.End);
                    if (host != null) host.End = date.AddMinutes(split.OldEnd);
                    startMin = split.NewStart; endMin = hit.Value.End;
                    return true;
                }
                pos = hit.Value.End;   // блок 30 мин — делить не на чем: ищем место сразу за ним
            }

            var gap = DayLayout.FindGap(blocks, pos, DayStartMin, DayEndMin);
            if (gap.Hi - gap.Lo < SlotMin) return false;

            if (evMin > 0)
            {
                if (gap.Hi - gap.Lo < evMin) return false;
                startMin = Math.Max(gap.Lo, Math.Min(pos, gap.Hi - evMin));
                endMin = startMin + evMin;
                return endMin <= gap.Hi;
            }

            var cap = DayLayout.CapByQuota(gap.Lo, gap.Hi, _dayRows.Sum(x => x.Minutes), FillEngine.FullDay, SlotMin);
            if (cap.Hi - cap.Lo >= SlotMin && cap.Hi > pos)
            {
                startMin = cap.Lo; endMin = cap.Hi;          // занимаем весь свободный интервал
                return endMin <= DayEndMin;
            }
            if (pos + SlotMin <= gap.Hi)                     // квота исчерпана — одно место по указателю
            {
                startMin = pos; endMin = pos + SlotMin;
                return true;
            }
            return false;
        }

        private static int Mins(DateTime t) => (int)(t - t.Date).TotalMinutes;

        private void BtnCheck_Click(object sender, RoutedEventArgs e)
        {
            UpdateDayViews();
            int total = _dayRows.Sum(x => x.Minutes);
            var issues = DayValidation.Validate(_dayRows.Select(x => (x.Start, x.End)).ToList());
            MessageBox.Show($"Итог: {total} мин ({total / 60.0:F1} ч)\n" +
                (issues.Count == 0 ? "Замечаний нет — день корректен." : "Замечания:\n" + string.Join("\n", issues)),
                "Проверка дня", MessageBoxButton.OK,
                issues.Count == 0 ? MessageBoxImage.Information : MessageBoxImage.Warning);
        }

        // ================= Авто-предложение при открытии вкладки «День» =================
        private bool _dayNamesFetched;

        private void OnDayTabOpened()
        {
            if (_kanban.Count == 0) RefreshKanban();   // нужны остатки И названия задач для панелей

            // Один раз за сессию дотянем названия задач из Jira (иначе в панелях будут голые ключи).
            if (!_dayNamesFetched)
            {
                var day = (dpDay.SelectedDate ?? DateTime.Today).Date;
                var need = new List<string>(_settings.FixedTaskKeys);
                foreach (var ev in GetDayEvents(day))
                {
                    var t = _settings.ResolveTaskForSubject(ev.Subject) ?? _settings.DefaultMeetingTask;
                    if (!string.IsNullOrWhiteSpace(t)) need.Add(t.Trim());
                }
                EnsureTaskNames(need);
                _dayNamesFetched = true;
            }

            RefreshResourcePanels();
            if (_dayRows.Count == 0) AutoProposeDay((dpDay.SelectedDate ?? DateTime.Today).Date);
            else
            {
                SetDayMode(_dayRows.All(x => x.IsExisting) ? "Текущее (Jira)" : "Предлагаемое");
                UpdateDayViews();
            }
        }

        private void AutoProposeDay(DateTime date)
        {
            _dayRows.Clear();
            SetDayMode("Предлагаемое");
            if (!_settings.IsWorkingDay(date)) { UpdateDayViews(); return; }
            if (_kanban.Count == 0) RefreshKanban();

            // Дейли 09:30–10:00
            var dStart = date.AddMinutes(DayStartMin);
            if (!string.IsNullOrEmpty(_settings.DailyTaskKey))
                _dayRows.Add(new TimeEntry
                {
                    Start = dStart, End = dStart.AddMinutes(30),
                    TaskKey = _settings.DailyTaskKey, Comment = _settings.DailySubject, Kind = "KB"
                });

            // Подтверждённые мероприятия
            foreach (var e in GetDayEvents(date)
                        .Where(x => x.ResponseType == MeetingResponseType.Accept)
                        .OrderBy(x => x.Start))
            {
                var st = TimeUtil.RoundDown(e.Start, 30);
                var en = TimeUtil.RoundUp(e.End, 30);
                if (en <= st) continue;
                if (_dayRows.Any(x => x.Start < en && x.End > st)) continue;
                var task = _settings.ResolveTaskForSubject(e.Subject) ?? _settings.DefaultMeetingTask;
                if (string.IsNullOrEmpty(task)) continue;
                _dayRows.Add(new TimeEntry { Start = st, End = en, TaskKey = task, Comment = e.Subject, Kind = "EV" });
            }
            UpdateDayViews();
            Log("DAY", $"auto-propose {date:yyyy-MM-dd}: rows={_dayRows.Count}");
        }

        private string? AskTaskForEvent(string subject)
        {
            var cands = new List<string>();
            foreach (var k in _kanban.Select(x => x.Key)) if (!cands.Contains(k)) cands.Add(k);
            foreach (var k in _settings.FixedTaskKeys) if (!cands.Contains(k)) cands.Add(k);
            if (!string.IsNullOrEmpty(_settings.DefaultMeetingTask) && !cands.Contains(_settings.DefaultMeetingTask)) cands.Add(_settings.DefaultMeetingTask);
            string? result = null;

            var panel = new StackPanel { Margin = new Thickness(10) };
            panel.Children.Add(new TextBlock { Text = "Мероприятие: " + subject, TextWrapping = TextWrapping.Wrap, FontWeight = FontWeights.Bold });
            panel.Children.Add(new TextBlock { Text = "Выберите задачу (или введите свою):", Margin = new Thickness(0, 8, 0, 2) });
            var lb = new ListBox { Height = 150, ItemsSource = cands };
            panel.Children.Add(lb);
            var tb = new TextBox { Margin = new Thickness(0, 8, 0, 8) };
            panel.Children.Add(tb);
            var btns = new StackPanel { Orientation = Orientation.Horizontal, HorizontalAlignment = HorizontalAlignment.Right };
            var ok = new Button { Content = "OK", Width = 90, Height = 26, IsDefault = true };
            var cancel = new Button { Content = "Отмена", Width = 90, Height = 26, Margin = new Thickness(6, 0, 0, 0), IsCancel = true };
            btns.Children.Add(ok); btns.Children.Add(cancel);
            panel.Children.Add(btns);
            var win = new Window
            {
                Title = "Задача для мероприятия", Width = 470, Height = 360,
                WindowStartupLocation = WindowStartupLocation.CenterOwner, Owner = this, Content = panel
            };
            lb.MouseDoubleClick += (s, a) => { result = lb.SelectedItem as string; win.DialogResult = true; };
            ok.Click += (s, a) =>
            {
                result = !string.IsNullOrWhiteSpace(tb.Text) ? tb.Text.Trim() : lb.SelectedItem as string;
                if (string.IsNullOrEmpty(result)) { MessageBox.Show("Выберите задачу из списка или введите ключ."); return; }
                win.DialogResult = true;
            };
            cancel.Click += (s, a) => win.DialogResult = false;
            win.ShowDialog();
            return result;
        }

        private void EditTimeDialog(TimeEntry e)
        {
            var panel = new StackPanel { Margin = new Thickness(12) };
            panel.Children.Add(new TextBlock { Text = "Начало (ЧЧ:ММ):" });
            var tbStart = new TextBox { Text = e.Start.ToString("HH:mm"), Margin = new Thickness(0, 2, 0, 8) };
            panel.Children.Add(tbStart);
            panel.Children.Add(new TextBlock { Text = "Конец (ЧЧ:ММ):" });
            var tbEnd = new TextBox { Text = e.End.ToString("HH:mm"), Margin = new Thickness(0, 2, 0, 10) };
            panel.Children.Add(tbEnd);
            var btns = new StackPanel { Orientation = Orientation.Horizontal, HorizontalAlignment = HorizontalAlignment.Right };
            var ok = new Button { Content = "OK", Width = 90, Height = 26, IsDefault = true };
            var cancel = new Button { Content = "Отмена", Width = 90, Height = 26, Margin = new Thickness(6, 0, 0, 0), IsCancel = true };
            btns.Children.Add(ok); btns.Children.Add(cancel);
            panel.Children.Add(btns);
            var win = new Window
            {
                Title = "Изменить время", Width = 320, Height = 220,
                WindowStartupLocation = WindowStartupLocation.CenterOwner, Owner = this, Content = panel
            };
            ok.Click += (s, a) =>
            {
                if (!TryParseHm(tbStart.Text, out var s1) || !TryParseHm(tbEnd.Text, out var e1))
                { MessageBox.Show("Неверный формат времени (ЧЧ:ММ)."); return; }
                var ns = e.Start.Date + s1; var ne = e.Start.Date + e1;
                if (ne <= ns) { MessageBox.Show("Конец должен быть позже начала."); return; }
                if (OverlapsAny(e, ns, ne)) { MessageBox.Show("Пересечение с другим блоком."); return; }
                e.Start = ns; e.End = ne;
                win.DialogResult = true;
            };
            cancel.Click += (s, a) => win.DialogResult = false;
            if (win.ShowDialog() == true) UpdateDayViews();
        }

        private static bool TryParseHm(string? s, out TimeSpan ts)
        {
            ts = TimeSpan.Zero;
            if (string.IsNullOrWhiteSpace(s)) return false;
            var p = s.Trim().Split(':');
            if (p.Length == 2 && int.TryParse(p[0], out var h) && int.TryParse(p[1], out var m) && h >= 0 && h < 24 && m >= 0 && m < 60)
            { ts = new TimeSpan(h, m, 0); return true; }
            return false;
        }
    }
}
