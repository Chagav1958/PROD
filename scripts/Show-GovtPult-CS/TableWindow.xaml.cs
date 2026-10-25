using System.Data;
using System.Windows;

namespace Show_GovtPult
{
    /// <summary>Окно-таблица: показывает набор данных (DataTable) в виде таблицы.</summary>
    public partial class TableWindow : Window
    {
        public TableWindow(string title, string header, DataTable table)
        {
            InitializeComponent();
            Title = title;
            TxtHeader.Text = header;
            GridTable.ItemsSource = table.DefaultView;
            TxtStatus.Text = $"Строк: {table.Rows.Count}, столбцов: {table.Columns.Count}";
        }

        private void BtnClose_Click(object sender, RoutedEventArgs e) => Close();
    }
}
