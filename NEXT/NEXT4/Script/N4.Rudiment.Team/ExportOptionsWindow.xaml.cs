// ExportOptionsWindow.xaml.cs — диалог «Параметры выгрузки» ДО_NEXT (AS-1892)
// Выбор фильтра объектов (Вид/Тип/БД/Статус), применение правил wiki-полей
// и формата файла (MD/CSV/JSON/SQL INSERT/SQL UPDATE/SQL с проверкой/HTML/XLS).

using System.Collections.Generic;
using System.Linq;
using System.Windows;

namespace N4.Rudiment.Team
{
    public partial class ExportOptionsWindow : Window
    {
        public ExportOptions Options { get; private set; } = new ExportOptions();
        public string SelectedFormatHint { get; private set; } = "";

        /// <summary>
        /// Конструктор диалога параметров выгрузки.
        /// selectedMode = true → дефолт «Все» по всем колонкам (пользователь уже выбрал
        /// строки сам, дополнительный фильтр отсечёт лишнее; замечание пользователя
        /// 30.09.2026: «формируются SQL команды только для одной строки»).
        /// selectedMode = false (по умолчанию) → дефолт SQL/Table/golden для «ЭКСПОРТ ВСЕГО».
        /// </summary>
        public ExportOptionsWindow(List<string> knownTypes, List<string> knownDbs, bool selectedMode = false)
        {
            InitializeComponent();

            // СТАНДАРТ2 §4.1: овальные края безрамочного НЕпрозрачного окна —
            // CreateRoundRectRgn + SetWindowRgn (регион окна) и отключение рамки DWM
            // (DWMWA_NCRENDERING_POLICY = DWMNCRP_DISABLED). Повторный вызов безопасен.
            N4.Standard2.Std2Chrome.Apply(this);

            CbKind.ItemsSource = new[] { "Все", "PB", "SQL" };
            CbKind.SelectedItem = selectedMode ? "Все" : "SQL";

            var types = new List<string> { "Все" };
            types.AddRange(knownTypes.Where(t => !string.IsNullOrEmpty(t))
                                     .Distinct()
                                     .OrderBy(x => x, System.StringComparer.OrdinalIgnoreCase));
            CbType.ItemsSource = types;
            CbType.SelectedItem = selectedMode ? "Все" : "Table";

            var dbs = new List<string> { "Все" };
            dbs.AddRange(knownDbs.Where(d => !string.IsNullOrEmpty(d)).Distinct());
            CbDb.ItemsSource = dbs;
            CbDb.SelectedItem = selectedMode ? "Все" : "golden";

            CbStatus.ItemsSource = new[] { "Все", "Используется в АИС", "Островной", "Не используется" };
            CbStatus.SelectedItem = "Все";

            // Правила wiki при «Экспорт выбранных» по умолчанию выключаем — пользователь
            // уже выбрал строки сам, навязывать правила (to_postgres=DDL/Данные и т.п.) —
            // неожиданное поведение. Если нужно — можно включить вручную.
            CbRules.IsChecked = !selectedMode;

            // SQL INSERT — формат по умолчанию; для выбранных удобен как «выдать SQL»
            RdoSqlIns.IsChecked = true;
            RdoMd.IsChecked = !selectedMode;
        }

        void Fmt_Checked(object sender, RoutedEventArgs e)
        {
            // подпись текущего выбора в заголовке окна
            Title = "Параметры выгрузки — " + FmtName(CurrentFormat());
        }

        static string FmtName(ExportFormat f)
        {
            return f switch
            {
                ExportFormat.Markdown => "Markdown (.md)",
                ExportFormat.Csv => "CSV (.csv)",
                ExportFormat.Json => "JSON (.json)",
                ExportFormat.Html => "HTML",
                ExportFormat.Xls => "XLS (Excel 2003 XML)",
                ExportFormat.SqlInsert => "SQL INSERT (ASA)",
                ExportFormat.SqlUpdate => "SQL UPDATE (ASA)",
                ExportFormat.SqlCheck => "SQL с проверкой (ASA)",
                _ => "SQL"
            };
        }

        ExportFormat CurrentFormat()
        {
            if (RdoCsv.IsChecked == true) return ExportFormat.Csv;
            if (RdoJson.IsChecked == true) return ExportFormat.Json;
            if (RdoSqlIns.IsChecked == true) return ExportFormat.SqlInsert;
            if (RdoSqlUpd.IsChecked == true) return ExportFormat.SqlUpdate;
            if (RdoSqlChk.IsChecked == true) return ExportFormat.SqlCheck;
            if (RdoHtml.IsChecked == true) return ExportFormat.Html;
            if (RdoXls.IsChecked == true) return ExportFormat.Xls;
            return ExportFormat.Markdown;
        }

        void Ok_Click(object sender, RoutedEventArgs e)
        {
            Options = new ExportOptions
            {
                Kind = CbKind.SelectedItem?.ToString() ?? "Все",
                ObjType = CbType.SelectedItem?.ToString() ?? "Все",
                Db = CbDb.SelectedItem?.ToString() ?? "Все",
                Status = CbStatus.SelectedItem?.ToString() ?? "Все",
                ApplyWikiRules = CbRules.IsChecked == true,
                Format = CurrentFormat()
            };
            SelectedFormatHint = Options.FormatLabel();
            DialogResult = true;
        }

        void Cancel_Click(object sender, RoutedEventArgs e)
        {
            DialogResult = false;
        }
    }
}