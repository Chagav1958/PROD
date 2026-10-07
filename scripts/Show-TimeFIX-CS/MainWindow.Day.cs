using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;

namespace Show_TimeFIX
{
    [Serializable]
    public class DragPayload
    {
        public string Kind { get; set; } = ""; // EV | KB | FX
        public object? Item { get; set; }
    }

    public partial class MainWindow
    {
        private const int DayStartMin = 570;   // 09:30
        private const int DayEndMin = 1110;    // 18:30
        private const int SlotMin = 30;
        private const double SlotH = 26.0;

        private bool _dayUiReady;
        private Point _dragStart;
        private TimeEntry? _moving;
        private DateTime _movePrevStart, _movePrevEnd;
        private bool _resizing;

        private void InitDayUi()
        {
            _dayUiReady = true;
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
            lbEvents.ItemsSource = GetDayEvents(date);
            lbKanban.ItemsSource = _kanban;
            lbFixed.ItemsSource = _settings.FixedTaskKeys;
        }

        private void RefreshDayTimeline()
        {
            if (dayCanvas == null) return;
            dayCanvas.Children.Clear();
            int slots = (DayEndMin - DayStartMin) / SlotMin;
            dayCanvas.Height = slots * SlotH;
            for (int s = 0; s < slots; s++)
            {
                int m = DayStartMin + s * SlotMin;
                double top = s * SlotH;
                var line = new Border
                {
                    Width = dayCanvas.Width, Height = SlotH,
                    BorderBrush = new SolidColorBrush(Color.FromRgb(230, 230, 230)),
                    BorderThickness = new Thickness(0, 0, 0, 1), Background = Brushes.Transparent
                };
                Canvas.SetTop(line, top); dayCanvas.Children.Add(line);
                var lbl = new TextBlock { Text = $"{m / 60:00}:{m % 60:00}", FontSize = 9, Foreground = Brushes.Gray };
                Canvas.SetTop(lbl, top + 1); Canvas.SetLeft(lbl, 2); dayCanvas.Children.Add(lbl);
            }
            foreach (var e in _dayRows.OrderBy(x => x.Start)) AddBlockVisual(e);
            UpdateDayTotals();
        }

        private void AddBlockVisual(TimeEntry e)
        {
            int startMin = (int)(e.Start - e.Start.Date).TotalMinutes;
            int endMin = (int)(e.End - e.End.Date).TotalMinutes;
            if (endMin <= startMin) endMin = startMin + SlotMin;
            double top = (startMin - DayStartMin) / (double)SlotMin * SlotH;
            double h = Math.Max(SlotH, (endMin - startMin) / (double)SlotMin * SlotH);

            var block = new Border
            {
                Width = Math.Max(120, dayCanvas.Width - 8), CornerRadius = new CornerRadius(4),
                Background = new SolidColorBrush(e.IsExisting ? Color.FromRgb(200, 230, 201) : Color.FromRgb(227, 242, 253)),
                BorderBrush = new SolidColorBrush(e.IsExisting ? Color.FromRgb(76, 175, 80) : Color.FromRgb(33, 150, 243)),
                BorderThickness = new Thickness(1), Tag = e, Cursor = Cursors.SizeAll,
                Height = Math.Max(SlotH, h) - 2
            };
            Canvas.SetLeft(block, 4); Canvas.SetTop(block, top + 1);

            var sp = new StackPanel { Margin = new Thickness(4, 2, 4, 2) };
            var cands = new List<string>();
            if (!string.IsNullOrEmpty(e.TaskKey)) cands.Add(e.TaskKey);
            foreach (var k in _kanban.Select(x => x.Key)) if (!cands.Contains(k)) cands.Add(k);
            foreach (var k in _settings.FixedTaskKeys) if (!cands.Contains(k)) cands.Add(k);
            if (!string.IsNullOrEmpty(_settings.DefaultMeetingTask) && !cands.Contains(_settings.DefaultMeetingTask)) cands.Add(_settings.DefaultMeetingTask);
            var combo = new ComboBox { FontSize = 11, Height = 20, ItemsSource = cands, SelectedItem = e.TaskKey };
            combo.SelectionChanged += (s, a) => { if (combo.SelectedItem is string kk) { e.TaskKey = kk; UpdateDayTotals(); } };
            sp.Children.Add(combo);
            sp.Children.Add(new TextBlock { Text = $"{e.Start:HH:mm}-{e.End:HH:mm}", FontSize = 9, Foreground = Brushes.Gray });
            if (!string.IsNullOrEmpty(e.Comment))
                sp.Children.Add(new TextBlock { Text = e.Comment, FontSize = 10, TextWrapping = TextWrapping.Wrap });

            var grip = new Border
            {
                Height = 6, Cursor = Cursors.SizeNS,
                Background = new SolidColorBrush(Color.FromArgb(110, 0, 0, 0))
            };
            var dock = new DockPanel();
            DockPanel.SetDock(grip, Dock.Bottom);
            dock.Children.Add(grip);
            dock.Children.Add(sp);
            block.Child = dock;

            var cm = new ContextMenu();
            cm.Items.Add(MenuItemFor("Сдвинуть +30 мин", () => Shift(e, 30)));
            cm.Items.Add(MenuItemFor("Сдвинуть −30 мин", () => Shift(e, -30)));
            cm.Items.Add(MenuItemFor("×2 длительность", () => ResizeEntry(e, e.Minutes)));
            cm.Items.Add(MenuItemFor("÷2 длительность", () => ResizeEntry(e, -e.Minutes / 2)));
            cm.Items.Add(MenuItemFor("Поменять задачу с соседом", () => SwapTaskWithNext(e)));
            cm.Items.Add(MenuItemFor("Удалить", () => { _dayRows.Remove(e); UpdateDayViews(); }));
            block.ContextMenu = cm;

            block.MouseLeftButtonDown += (s, a) =>
            {
                if (IsInCombo(a.OriginalSource as DependencyObject)) return;
                _moving = e; _movePrevStart = e.Start; _movePrevEnd = e.End;
                block.CaptureMouse(); a.Handled = true;
            };
            block.MouseMove += (s, a) =>
            {
                if (_moving != e || a.LeftButton != MouseButtonState.Pressed) return;
                double newTop = SnapTop(a.GetPosition(dayCanvas).Y - 10);
                newTop = Math.Max(0, Math.Min(dayCanvas.Height - block.Height, newTop));
                Canvas.SetTop(block, newTop);
            };
            block.MouseLeftButtonUp += (s, a) =>
            {
                if (_moving != e) return;
                block.ReleaseMouseCapture();
                CommitMove(e, Canvas.GetTop(block));
                _moving = null; UpdateDayViews();
            };

            grip.MouseLeftButtonDown += (s, a) => { _resizing = true; grip.CaptureMouse(); a.Handled = true; };
            grip.MouseMove += (s, a) =>
            {
                if (!_resizing) return;
                double newH = SnapHeight(a.GetPosition(dayCanvas).Y - Canvas.GetTop(block));
                block.Height = Math.Max(SlotH, newH);
            };
            grip.MouseLeftButtonUp += (s, a) =>
            {
                if (!_resizing) return; _resizing = false; grip.ReleaseMouseCapture();
                CommitResize(e, Canvas.GetTop(block), block.Height); UpdateDayViews();
            };

            dayCanvas.Children.Add(block);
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
            int slot = (int)Math.Round(top / SlotH);
            return slot * SlotH;
        }
        private static double SnapHeight(double h)
        {
            int slots = (int)Math.Round(h / SlotH);
            if (slots < 1) slots = 1;
            return slots * SlotH;
        }

        private void CommitMove(TimeEntry e, double top)
        {
            int slot = (int)Math.Round(top / SlotH);
            int startMin = DayStartMin + slot * SlotMin;
            int dur = e.Minutes;
            var ns = e.Start.Date.AddMinutes(startMin);
            var ne = ns.AddMinutes(dur);
            if (startMin < DayStartMin || ne > e.Start.Date.AddMinutes(DayEndMin) || OverlapsAny(e, ns, ne))
            { e.Start = _movePrevStart; e.End = _movePrevEnd; return; }
            e.Start = ns; e.End = ne;
        }

        private void CommitResize(TimeEntry e, double top, double height)
        {
            int slots = (int)Math.Round(height / SlotH);
            if (slots < 1) slots = 1;
            var ne = e.Start.AddMinutes(slots * SlotMin);
            if (ne > e.Start.Date.AddMinutes(DayEndMin) || OverlapsAny(e, e.Start, ne)) return;
            e.End = ne;
        }

        private bool OverlapsAny(TimeEntry self, DateTime s, DateTime en)
            => _dayRows.Any(o => !ReferenceEquals(o, self) && o.Start < en && o.End > s);

        private void Shift(TimeEntry e, int deltaMin)
        {
            var ns = e.Start.AddMinutes(deltaMin); var ne = e.End.AddMinutes(deltaMin);
            if (ns < e.Start.Date.AddMinutes(DayStartMin) || ne > e.Start.Date.AddMinutes(DayEndMin)) return;
            if (OverlapsAny(e, ns, ne)) return;
            e.Start = ns; e.End = ne; UpdateDayViews();
        }

        private void ResizeEntry(TimeEntry e, int deltaMin)
        {
            var ne = e.End.AddMinutes(deltaMin);
            if (ne <= e.Start) return;
            if (ne > e.Start.Date.AddMinutes(DayEndMin) || OverlapsAny(e, e.Start, ne)) return;
            e.End = ne; UpdateDayViews();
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
            lblDayTotals.Text = $"Итог: {total} мин ({total / 60.0:F1} ч) из 480\n" + string.Join("\n", byTask);
            var issues = DayValidation.Validate(_dayRows.Select(x => (x.Start, x.End)).ToList());
            lblDayIssues.Text = issues.Count == 0 ? "Проверка: ок" : "Замечания:\n" + string.Join("\n", issues);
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
            var start = date.AddMinutes(DayStartMin + slot * SlotMin);

            string task = "", comment = "";
            switch (p.Kind)
            {
                case "EV":
                    if (p.Item is CalendarEntryEx ev)
                    { comment = ev.Subject; task = _settings.ResolveTaskForSubject(ev.Subject) ?? _settings.DefaultMeetingTask; }
                    break;
                case "KB":
                    if (p.Item is JiraIssue k) { task = k.Key; comment = k.Summary; }
                    break;
                default:
                    task = p.Item?.ToString() ?? "";
                    break;
            }

            var entry = new TimeEntry { Start = start, End = start.AddMinutes(SlotMin), TaskKey = task, Comment = comment };
            while (OverlapsAny(entry, entry.Start, entry.End) && entry.End <= date.AddMinutes(DayEndMin))
            { entry.Start = entry.Start.AddMinutes(SlotMin); entry.End = entry.End.AddMinutes(SlotMin); }
            if (OverlapsAny(entry, entry.Start, entry.End)) { MessageBox.Show("Нет свободного слота для этого ресурса."); return; }
            _dayRows.Add(entry);
            UpdateDayViews();
        }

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
    }
}
