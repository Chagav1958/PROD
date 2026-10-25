using System.Collections.Generic;
using System.Text;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Controls.Primitives;
using System.Windows.Data;
using System.Windows.Input;
using System.Windows.Media;

namespace Show_GovtPult
{
    /// <summary>GOVT-14: выделение и копирование ПОЛЕЙ (ячеек) в таблицах ДО GOVT.
    /// <para>Перенесён проверенный механизм из Katalog.App (GridCopy) — замечание id=14,
    /// пункт «в табах в таблицах разрешать выделять несколько полей в разных строках;
    /// выделенное — разрешить копировать».</para>
    /// <para>1) Текст ячейки (DataGridTextColumn) рендерится безрамочным TextBox
    /// IsReadOnly: мышью выделяется фрагмент текста, двойной клик — слово.</para>
    /// <para>2) Выделение ячейками и строками: SelectionUnit=CellOrRowHeader,
    /// SelectionMode=Extended (Ctrl+клик — добавить, Shift+клик — диапазон,
    /// клик по заголовку строки — вся строка).</para>
    /// <para>3) Ctrl+C копирует выделенные ячейки/строки (TSV, без заголовков);
    /// если мышью выделен фрагмент текста внутри ячейки — копируется фрагмент.</para>
    /// <para>4) Правый клик — контекстное меню: «Копировать фрагмент текста» /
    /// «Копировать ячейки (Ctrl+C)» / «Копировать выделенные строки».</para></summary>
    public static class GridCopy
    {
        public static readonly DependencyProperty EnabledProperty =
            DependencyProperty.RegisterAttached(
                "Enabled", typeof(bool), typeof(GridCopy),
                new PropertyMetadata(false, OnEnabledChanged));

        public static bool GetEnabled(DependencyObject d) => (bool)d.GetValue(EnabledProperty);
        public static void SetEnabled(DependencyObject d, bool value) => d.SetValue(EnabledProperty, value);

        private static Style? _cellStyle;

        // ---------------- Стиль ячейки (безрамочный выделяемый TextBox) ----------------

        private static Style CellStyle()
        {
            if (_cellStyle != null) return _cellStyle;
            var s = new Style(typeof(TextBox));
            s.Setters.Add(new Setter(TextBox.IsReadOnlyProperty, true));
            s.Setters.Add(new Setter(TextBox.IsReadOnlyCaretVisibleProperty, false));
            s.Setters.Add(new Setter(TextBox.BorderThicknessProperty, new Thickness(0)));
            s.Setters.Add(new Setter(TextBox.BackgroundProperty, Brushes.Transparent));
            s.Setters.Add(new Setter(TextBox.PaddingProperty, new Thickness(2, 2, 2, 2)));
            s.Setters.Add(new Setter(TextBox.MarginProperty, new Thickness(0)));
            // Клик по ячейке НЕ забирает фокус у таблицы: Ctrl+C доходит до DataGrid;
            // мышью текст выделяется и без фокуса TextBox'а.
            s.Setters.Add(new Setter(TextBox.FocusableProperty, false));
            s.Setters.Add(new Setter(TextBox.IsTabStopProperty, false));
            s.Setters.Add(new Setter(TextBox.TextWrappingProperty, TextWrapping.NoWrap));
            s.Setters.Add(new Setter(TextBox.VerticalContentAlignmentProperty, VerticalAlignment.Center));
            s.Setters.Add(new Setter(TextBox.HorizontalScrollBarVisibilityProperty, ScrollBarVisibility.Hidden));
            s.Setters.Add(new Setter(TextBox.VerticalScrollBarVisibilityProperty, ScrollBarVisibility.Hidden));
            s.Setters.Add(new Setter(ToolTipService.ShowDurationProperty, 60000));
            s.Setters.Add(new Setter(FrameworkElement.ContextMenuProperty, BuildMenu()));
            _cellStyle = s;
            return s;
        }

        // ---------------- Контекстное меню копирования ----------------

        private static ContextMenu BuildMenu()
        {
            var menu = new ContextMenu();
            var miFragment = new MenuItem { Header = "Копировать фрагмент текста" };
            miFragment.Click += (_, _) => { var g = FindGrid(menu.PlacementTarget); if (g != null) CopyFragment(g); };
            var miCells = new MenuItem { Header = "Копировать ячейки (Ctrl+C)" };
            miCells.Click += (_, _) => { var g = FindGrid(menu.PlacementTarget); if (g != null) CopyCells(g); };
            var miRows = new MenuItem { Header = "Копировать выделенные строки" };
            miRows.Click += (_, _) => { var g = FindGrid(menu.PlacementTarget); if (g != null) CopySelectedRows(g); };
            menu.Items.Add(miFragment);
            menu.Items.Add(new Separator());
            menu.Items.Add(miCells);
            menu.Items.Add(miRows);
            return menu;
        }

        private static DataGrid? FindGrid(DependencyObject? from)
        {
            while (from != null)
            {
                if (from is DataGrid g) return g;
                from = VisualTreeHelper.GetParent(from);
            }
            return null;
        }

        // ---------------- Включение на таблице ----------------

        private static void OnEnabledChanged(DependencyObject d, DependencyPropertyChangedEventArgs e)
        {
            if (d is not DataGrid grid || e.NewValue is not true) return;
            // Выделение ячейками и строками; локальные значения в разметке перекрывают
            // стиль — принудительно выставляем после загрузки разметки.
            grid.SelectionUnit = DataGridSelectionUnit.CellOrRowHeader;
            grid.SelectionMode = DataGridSelectionMode.Extended;
            grid.ClipboardCopyMode = DataGridClipboardCopyMode.ExcludeHeader;
            if (grid.ContextMenu == null) grid.ContextMenu = BuildMenu();
            grid.PreviewMouseLeftButtonDown += OnPreviewMouseLeftButtonDown;
            grid.PreviewKeyDown += OnPreviewKeyDown;
            grid.Loaded += (_, _) => ApplyToColumns(grid);
        }

        // ---------------- Выделение ячейки кликом ----------------

        private static void OnPreviewMouseLeftButtonDown(object sender, MouseButtonEventArgs e)
        {
            if (sender is not DataGrid grid || e.ChangedButton != MouseButton.Left) return;
            var cellEl = FindAncestor<DataGridCell>(e.OriginalSource as DependencyObject);
            if (cellEl == null) return;   // клик по заголовку/пустому месту — штатная логика

            var info = new DataGridCellInfo(cellEl);
            grid.CurrentCell = info;
            grid.Focus();   // иначе Ctrl+C не дойдёт до таблицы

            if (Keyboard.Modifiers == ModifierKeys.Shift)
            {
                ApplyShiftRange(grid, info);
            }
            else if (Keyboard.Modifiers == ModifierKeys.Control)
            {
                cellEl.IsSelected = !cellEl.IsSelected;   // добавить/снять ячейку
            }
            else
            {
                grid.UnselectAll();
                cellEl.IsSelected = true;
            }
            // e.Handled НЕ помечаем: TextBox выполнит свою логику выделения текста.
        }

        /// <summary>Диапазон Shift+клик: прямоугольник от якорной ячейки до текущей.</summary>
        private static void ApplyShiftRange(DataGrid grid, DataGridCellInfo target)
        {
            if (grid.SelectedCells.Count == 0 || target.Item == null)
            {
                SelectOne(grid, target);
                return;
            }
            var anchor = grid.SelectedCells[0];
            if (anchor.Item == null || anchor.Column == null || target.Column == null)
            {
                SelectOne(grid, target);
                return;
            }
            var i1 = grid.Items.IndexOf(anchor.Item);
            var i2 = grid.Items.IndexOf(target.Item);
            if (i1 < 0 || i2 < 0)
            {
                SelectOne(grid, target);
                return;
            }
            var minRow = System.Math.Min(i1, i2);
            var maxRow = System.Math.Max(i1, i2);
            var minCol = System.Math.Min(anchor.Column.DisplayIndex, target.Column.DisplayIndex);
            var maxCol = System.Math.Max(anchor.Column.DisplayIndex, target.Column.DisplayIndex);

            grid.UnselectAll();
            for (var i = minRow; i <= maxRow; i++)
            {
                if (grid.ItemContainerGenerator.ContainerFromIndex(i) is not DataGridRow row) continue;
                foreach (var col in grid.Columns)
                {
                    if (col.Visibility != Visibility.Visible) continue;
                    if (col.DisplayIndex < minCol || col.DisplayIndex > maxCol) continue;
                    var cell = FindCell(row, col);
                    if (cell != null) cell.IsSelected = true;
                }
            }
            grid.CurrentCell = target;
        }

        private static void SelectOne(DataGrid grid, DataGridCellInfo info)
        {
            grid.UnselectAll();
            grid.CurrentCell = info;
            if (info.Item != null && info.Column != null
                && grid.ItemContainerGenerator.ContainerFromIndex(grid.Items.IndexOf(info.Item)) is DataGridRow row)
            {
                var cell = FindCell(row, info.Column);
                if (cell != null) cell.IsSelected = true;
            }
        }

        private static DataGridCell? FindCell(DataGridRow row, DataGridColumn col)
        {
            var n = VisualTreeHelper.GetChildrenCount(row);
            for (var i = 0; i < n; i++)
            {
                var child = VisualTreeHelper.GetChild(row, i);
                if (child is DataGridCell c && ReferenceEquals(c.Column, col)) return c;
                var deep = FindCellIn(child, col);
                if (deep != null) return deep;
            }
            return null;
        }

        private static DataGridCell? FindCellIn(DependencyObject root, DataGridColumn col)
        {
            var n = VisualTreeHelper.GetChildrenCount(root);
            for (var i = 0; i < n; i++)
            {
                var child = VisualTreeHelper.GetChild(root, i);
                if (child is DataGridCell c && ReferenceEquals(c.Column, col)) return c;
                var deep = FindCellIn(child, col);
                if (deep != null) return deep;
            }
            return null;
        }

        private static T? FindAncestor<T>(DependencyObject? from) where T : DependencyObject
        {
            while (from != null)
            {
                if (from is T t) return t;
                from = VisualTreeHelper.GetParent(from);
            }
            return null;
        }

        // ---------------- Копирование ----------------

        private static void OnPreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (sender is not DataGrid grid) return;
            if (e.Key != Key.C || Keyboard.Modifiers != ModifierKeys.Control) return;
            var tb = FindSelectedTextBox(grid);
            if (tb == null) return;   // фрагмента нет — DataGrid скопирует ячейки
            var text = tb.SelectedText;
            if (string.IsNullOrEmpty(text)) return;
            try { Clipboard.SetText(text); e.Handled = true; }
            catch { /* буфер обмена занят — оставляем штатное копирование */ }
        }

        private static void CopyCells(DataGrid grid)
            => ApplicationCommands.Copy.Execute(null, grid);

        private static void CopyFragment(DataGrid grid)
        {
            var tb = FindSelectedTextBox(grid);
            var text = tb?.SelectedText;
            if (!string.IsNullOrEmpty(text))
            {
                try { Clipboard.SetText(text); } catch { }
            }
        }

        private static void CopySelectedRows(DataGrid grid)
        {
            var items = new List<object>();
            foreach (var cell in grid.SelectedCells)
                if (cell.Item != null && !items.Contains(cell.Item)) items.Add(cell.Item);
            foreach (var item in grid.SelectedItems)
                if (item != null && !items.Contains(item)) items.Add(item);
            if (items.Count == 0) return;

            var cols = new List<DataGridColumn>();
            foreach (var c in grid.Columns)
                if (c.Visibility == Visibility.Visible) cols.Add(c);
            cols.Sort((a, b) => a.DisplayIndex.CompareTo(b.DisplayIndex));

            var sb = new StringBuilder();
            foreach (var item in items)
            {
                for (var i = 0; i < cols.Count; i++)
                {
                    if (i > 0) sb.Append('\t');
                    sb.Append(CellText(cols[i], item));
                }
                sb.AppendLine();
            }
            var t = sb.ToString().TrimEnd('\r', '\n');
            if (t.Length == 0) return;
            try { Clipboard.SetText(t); } catch { }
        }

        private static string CellText(DataGridColumn col, object item)
        {
            if (col is DataGridTextColumn tc && tc.Binding is Binding binding
                && !string.IsNullOrEmpty(binding.Path?.Path))
            {
                var pi = item.GetType().GetProperty(binding.Path.Path);
                return pi?.GetValue(item)?.ToString() ?? "";
            }
            return "";
        }

        private static TextBox? FindSelectedTextBox(DependencyObject root)
        {
            var queue = new Queue<DependencyObject>();
            queue.Enqueue(root);
            while (queue.Count > 0)
            {
                var node = queue.Dequeue();
                if (node is TextBox tb && tb.SelectionLength > 0) return tb;
                var n = VisualTreeHelper.GetChildrenCount(node);
                for (var i = 0; i < n; i++) queue.Enqueue(VisualTreeHelper.GetChild(node, i));
            }
            return null;
        }

        /// <summary>Проставляет ElementStyle безрамочного TextBox'а каждой текстовой
        /// колонке и закрепляет режим выделения (идемпотентно).</summary>
        public static void ApplyToColumns(DataGrid grid)
        {
            grid.SelectionUnit = DataGridSelectionUnit.CellOrRowHeader;
            grid.SelectionMode = DataGridSelectionMode.Extended;
            grid.ClipboardCopyMode = DataGridClipboardCopyMode.ExcludeHeader;
            if (grid.ContextMenu == null) grid.ContextMenu = BuildMenu();
            foreach (var col in grid.Columns)
                if (col is DataGridTextColumn tc && tc.ElementStyle == null)
                    tc.ElementStyle = CellStyle();
        }
    }
}
