using System;
using System.Collections.Generic;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;

namespace N4.Rudiment.Team
{
    public partial class ChainWindow : Window
    {
        HashSet<string> _confirmedSetRef;
        string _objName = "";
        List<SourcesWindow.SourceItem> _incoming;
        List<SourcesWindow.SourceItem> _composition;
        Action<string> _openChain;
        Action<string> _editObject;

        public ChainWindow(string objName, List<string> chain, string status, string reason, string sources, string used,
                           HashSet<string> confirmedSet = null,
                           List<SourcesWindow.SourceItem> incoming = null,
                           List<SourcesWindow.SourceItem> composition = null,
                           Action<string> openChain = null,
                           Action<string> editObject = null)
        {
            InitializeComponent();
            _confirmedSetRef = confirmedSet;
            _objName = objName;
            _incoming = incoming ?? new List<SourcesWindow.SourceItem>();
            _composition = composition ?? new List<SourcesWindow.SourceItem>();
            _openChain = openChain;
            _editObject = editObject;
            EditBtn.Visibility = _editObject != null ? Visibility.Visible : Visibility.Collapsed;
            HeaderText.Text = $"Цепочка от первоисточника до {objName}  —  {status}";
            // Вкладки «Источник» и «Состав»: перечень объектов построчно (двойной клик — цепочка для объекта).
            SrcTab.Header = $"📥 Источник ({_incoming.Count})";
            int sqlIn = 0, pbIn = 0;
            foreach (var it in _incoming)
                if (string.Equals(it.Kind, "SQL", StringComparison.OrdinalIgnoreCase)) sqlIn++; else pbIn++;
            SrcHint.Text = _incoming.Count == 0
                ? $"Источников нет: в каталоге нет входящих связей на {objName}."
                : $"Объектов-источников: {_incoming.Count} (SQL: {sqlIn}, PB: {pbIn}). Двойной клик по строке — цепочка от первоисточника для этого объекта.";
            CompTab.Header = $"🧩 Состав ({_composition.Count})";
            int sqlComp = 0, pbComp = 0;
            foreach (var it in _composition)
                if (string.Equals(it.Kind, "SQL", StringComparison.OrdinalIgnoreCase)) sqlComp++; else pbComp++;
            CompHint.Text = _composition.Count == 0
                ? $"Состав не найден: {objName} не вызывает другие объекты каталога."
                : $"Объектов в составе: {_composition.Count} (SQL: {sqlComp}, PB: {pbComp}). Двойной клик по строке — цепочка от первоисточника для этого объекта.";
            SrcGrid.ItemsSource = _incoming;
            CompGrid.ItemsSource = _composition;
            BuildChain(chain, status, reason, sources, used, objName);
        }

        void EditObject_Click(object sender, RoutedEventArgs e)
        {
            try { _editObject?.Invoke(_objName); }
            catch (Exception ex) { MessageBox.Show($"Ошибка редактирования:\n{ex.Message}", "Цепочка", MessageBoxButton.OK, MessageBoxImage.Error); }
        }

        // Двойной клик по строке вкладки «Источник» или «Состав» — цепочка для указанного объекта.
        // Окно цепочки немодальное (Show): новое ДО_ЦЕП открывается поверх текущего (замечание 30.09.2026).
        void LinkGrid_DoubleClick(object sender, MouseButtonEventArgs e)
        {
            var grid = sender as DataGrid;
            if (grid == null || grid.SelectedItem is not SourcesWindow.SourceItem item) return;
            if (_openChain != null) _openChain(item.Name);
        }

        string _chainText = "";
        void BuildChain(List<string> chain, string status, string reason, string sources, string used, string target)
        {
            ChainPanel.Children.Clear();
            if (chain == null || chain.Count == 0)
            {
                var tb = new TextBlock { Text = "Цепочка не найдена (объект не достижим от первоисточников).", Foreground = Brushes.Black, FontSize = 13, Margin = new Thickness(4), TextWrapping = TextWrapping.Wrap, FontFamily = new FontFamily("Segoe UI") };
                ChainPanel.Children.Add(tb);
                if (!string.IsNullOrEmpty(sources))
                {
                    var src = new TextBlock { Text = $"Источник (кто использовал): {sources}", Margin = new Thickness(4,8,4,4), Foreground = Brushes.Black, FontSize = 13, TextWrapping = TextWrapping.Wrap, FontFamily = new FontFamily("Segoe UI") };
                    ChainPanel.Children.Add(src);
                }
                if (!string.IsNullOrEmpty(reason))
                {
                    var rs = new TextBlock { Text = $"Причина: {reason}", Margin = new Thickness(4), Foreground = Brushes.Black, FontSize = 13, TextWrapping = TextWrapping.Wrap, FontFamily = new FontFamily("Segoe UI") };
                    ChainPanel.Children.Add(rs);
                }
                _chainText = tb.Text;
                return;
            }

            var border = new Border
            {
                Background = Brushes.White,
                BorderBrush = new SolidColorBrush(Color.FromRgb(0xD0,0xD8,0xE0)),
                BorderThickness = new Thickness(1),
                CornerRadius = new CornerRadius(4),
                Padding = new Thickness(12,10,12,10),
                Margin = new Thickness(4)
            };
            var rtb = new RichTextBox { IsReadOnly = true, BorderThickness = new Thickness(0), Background = Brushes.Transparent, FontSize = 14, FontFamily = new FontFamily("Segoe UI"), Margin = new Thickness(0) };
            rtb.Document.Blocks.Clear();
            var para = new System.Windows.Documents.Paragraph { LineHeight = 22, Margin = new Thickness(0) };
            _chainText = string.Join(" -> ", chain);
            bool targetIsBado = _confirmedSetRef == null || !_confirmedSetRef.Contains(target);
            // Single-element chain: treat as target (black bold), not red
            if (chain.Count == 1 && chain[0] == target)
            {
                var runSingle = new System.Windows.Documents.Run(target);
                runSingle.Foreground = Brushes.Black;
                runSingle.FontWeight = FontWeights.Bold;
                var tbSingle = new TextBlock { TextWrapping = TextWrapping.Wrap, FontSize = 14, FontFamily = new FontFamily("Segoe UI"), LineHeight = 22 };
                tbSingle.Inlines.Add(runSingle);
                var borderSingle = new Border { Background = Brushes.White, BorderBrush = new SolidColorBrush(Color.FromRgb(0xD0,0xD8,0xE0)), BorderThickness = new Thickness(1), CornerRadius = new CornerRadius(4), Padding = new Thickness(12,10,12,10), Margin = new Thickness(4) };
                borderSingle.Child = tbSingle;
                ChainPanel.Children.Add(borderSingle);
                _chainText = target;
                var hintSingle = new TextBlock { Text = "Объект не имеет цепочки от первоисточника (изолирован).", Margin = new Thickness(4,6,4,4), Foreground = Brushes.Black, FontSize = 11, FontStyle = FontStyles.Italic, TextWrapping = TextWrapping.Wrap, FontFamily = new FontFamily("Segoe UI") };
                ChainPanel.Children.Add(hintSingle);
                return;
            }
            for (int i = 0; i < chain.Count; i++)
            {
                var name = chain[i];
                var run = new System.Windows.Documents.Run(name);
                bool isGooodoInBado = targetIsBado && _confirmedSetRef != null && _confirmedSetRef.Contains(name);
                if (i == 0)
                {
                    run.Foreground = Brushes.Red;
                    run.FontWeight = FontWeights.Bold;
                }
                else if (name == target)
                {
                    run.Foreground = Brushes.Black;
                    run.FontWeight = FontWeights.Bold;
                }
                else if (isGooodoInBado)
                {
                    run.Foreground = new SolidColorBrush(Color.FromRgb(0x80,0x00,0x80)); // фиолетовый
                    run.FontWeight = FontWeights.Bold;
                }
                else
                {
                    run.Foreground = Brushes.Black;
                    run.FontWeight = FontWeights.Normal;
                }
                para.Inlines.Add(run);
                if (i < chain.Count - 1)
                {
                    var arrow = new System.Windows.Documents.Run(" -> ");
                    arrow.Foreground = Brushes.Black;
                    arrow.FontWeight = FontWeights.Normal;
                    para.Inlines.Add(arrow);
                }
            }
            rtb.Document.Blocks.Add(para);
            border.Child = rtb;
            ChainPanel.Children.Add(border);

            // Пояснение кто кого вызывает
            var hint = new TextBlock { Text = "Читается слева направо: кто вызывает → кого вызывает. Красный — первоисточник, жирный черный — выбранный объект.", Margin = new Thickness(4,6,4,4), Foreground = Brushes.Black, FontSize = 11, FontStyle = FontStyles.Italic, TextWrapping = TextWrapping.Wrap, FontFamily = new FontFamily("Segoe UI") };
            ChainPanel.Children.Add(hint);
        }

        void CopyChain_Click(object sender, RoutedEventArgs e)
        {
            var txt = !string.IsNullOrEmpty(_chainText) ? _chainText : HeaderText.Text;
            Clipboard.SetText(txt);
            MessageBox.Show($"Скопировано:\n{txt}", "Цепочка", MessageBoxButton.OK, MessageBoxImage.Information);
        }

        void Close_Click(object sender, RoutedEventArgs e) => Close();
    }
}
