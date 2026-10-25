// ConflictsWindow — разбор противоречий Согласовано/Используется в АИС.
// Показывает объекты со статусом «Согласовано» (рудимент), которые при этом
// алгоритм считает используемыми в АИС: причина использования + кто/когда согласовал.

using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Text;
using System.Windows;
using System.Windows.Data;
using System.Windows.Controls;
using System.Windows.Input;
using Microsoft.Win32;

namespace N4.Rudiment.Team
{
    public partial class ConflictsWindow : Window
    {
        public class ConflictItem
        {
            public string Name { get; set; } = "";
            public string Kind { get; set; } = "";
            public string ObjType { get; set; } = "";
            public string Lib { get; set; } = "";
            public string Reason { get; set; } = "";      // почему «Используется в АИС» (первоисточник/предок/обработчик)
            public string UsedBy { get; set; } = "";      // кто использовал (входящие связи)
            public string ApprovedAt { get; set; } = "";  // кто/когда согласовал (последний set из журнала)
        }

        readonly ObservableCollection<ConflictItem> _rows = new();
        ICollectionView _view;
        readonly Action<string> _openObject;   // открыть дополнительное окно объекта (имя)

        public ConflictsWindow(IReadOnlyList<ConflictItem> items, Action<string> openObject = null)
        {
            InitializeComponent();
            // СТАНДАРТ2 §4.1: овальные края безрамочного НЕпрозрачного окна —
            // CreateRoundRectRgn + SetWindowRgn (регион окна) и отключение рамки DWM
            // (DWMWA_NCRENDERING_POLICY = DWMNCRP_DISABLED). Повторный вызов безопасен.
            N4.Standard2.Std2Chrome.Apply(this);

            _openObject = openObject;
            foreach (var it in items) _rows.Add(it);
            Grid.ItemsSource = _rows;
            Grid.EnableRowVirtualization = false;
            _view = CollectionViewSource.GetDefaultView(Grid.ItemsSource);
            TitleText.Text = $"Противоречия «Согласовано + Используется в АИС»: {_rows.Count}";
            InfoText.Text = _rows.Count == 0
                ? "Противоречий нет — все согласованные объекты не используются в АИС."
                : "Разбор причины: «Причина использования» — почему алгоритм считает объект используемым (первоисточник, предок по наследованию, обработчик из цепочки). Если объект реально рудимент — проверьте связи (Lnk) или ошибочное согласование участника.";
            ApplyFilter();
        }

        // Замечание 05.10.2026: двойной клик по строке — дополнительное окно объекта
        // (ДО_ЦЕП с вкладками «Цепочка/Источник/Состав» + кнопка «✏ Редактировать…»).
        void Grid_DoubleClick(object sender, MouseButtonEventArgs e)
        {
            if (_openObject == null) return;
            if (Grid.SelectedItem is not ConflictItem it || string.IsNullOrEmpty(it.Name)) return;
            try { _openObject(it.Name); }
            catch (Exception ex) { MessageBox.Show($"Ошибка открытия объекта:\n{ex.Message}", "Противоречия", MessageBoxButton.OK, MessageBoxImage.Error); }
        }

        void ApplyFilter()
        {
            var f = FilterBox.Text?.Trim() ?? "";
            _view.Filter = item =>
            {
                if (item is not ConflictItem r) return false;
                if (f.Length == 0) return true;
                return r.Name.Contains(f, StringComparison.OrdinalIgnoreCase);
            };
            try { InfoText.Text = $"Показано: {_view.Cast<object>().Count()} из {_rows.Count}"; }
            catch { InfoText.Text = $"Всего: {_rows.Count}"; }
        }

        void FilterBox_TextChanged(object sender, TextChangedEventArgs e) => ApplyFilter();

        void Close_Click(object sender, RoutedEventArgs e) => Close();

        void CopyRows_Click(object sender, RoutedEventArgs e)
        {
            if (Grid.SelectedItems.Count == 0) { InfoText.Text = "Нет выделенных строк"; return; }
            var sb = new StringBuilder();
            foreach (var it in Grid.SelectedItems.OfType<ConflictItem>())
                sb.AppendLine($"{it.Name}\t{it.Kind}\t{it.ObjType}\t{it.Lib}\t{it.Reason}\t{it.ApprovedAt}");
            for (int i = 0; i < 3; i++)
            {
                try { Clipboard.SetText(sb.ToString()); InfoText.Text = $"Скопировано строк: {Grid.SelectedItems.Count}"; return; }
                catch { System.Threading.Thread.Sleep(60); }
            }
            InfoText.Text = "Ошибка копирования: буфер обмена занят";
        }

        void ExportCsv_Click(object sender, RoutedEventArgs e)
        {
            var items = _view?.Cast<object>().OfType<ConflictItem>().ToList() ?? _rows.ToList();
            if (items.Count == 0) { InfoText.Text = "Нет данных для экспорта"; return; }
            var dlg = new SaveFileDialog { Filter = "CSV|*.csv", FileName = $"conflicts_{DateTime.Now:yyyyMMdd_HHmm}.csv" };
            if (dlg.ShowDialog() != true) return;
            string Escape(string s) => "\"" + (s ?? "").Replace("\"", "\"\"") + "\"";
            var sb = new StringBuilder();
            sb.AppendLine("Объект,Вид,Тип,Библиотека,Причина_Используется_в_АИС,Кто_когда_согласовал");
            foreach (var r in items)
                sb.AppendLine($"{Escape(r.Name)},{Escape(r.Kind)},{Escape(r.ObjType)},{Escape(r.Lib)},{Escape(r.Reason)},{Escape(r.ApprovedAt)}");
            System.IO.File.WriteAllText(dlg.FileName, sb.ToString(), Encoding.UTF8);
            InfoText.Text = $"Экспортировано строк: {items.Count} -> {dlg.FileName}";
        }
    }
}