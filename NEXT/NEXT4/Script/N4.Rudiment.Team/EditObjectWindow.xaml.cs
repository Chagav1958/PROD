// EditObjectWindow — редактирование объекта участником (замечание 4):
// СТАТУС (ручной, из StatusList), DESCRIBE (текст каталога), Согласовано (флажок).
// Согласовано/СТАТУС уходят в очередь _pending главного окна (кнопка «Сохранить изменения»),
// DESCRIBE пишется в AS_1892_DescribeAIS_Obj сразу.

using System;
using System.Collections.Generic;
using System.Windows;
using System.Windows.Controls;

namespace N4.Rudiment.Team
{
    public partial class EditObjectWindow : Window
    {
        public bool ResultApproved { get; private set; }
        public string ResultStatus { get; private set; } = "";
        public string ResultDescribe { get; private set; } = "";

        public EditObjectWindow(string name, bool approved, string statusCode, string describe,
                                List<(string code, string title)> statuses, string confirmStatus,
                                string isProxy = "", string proxyTarget = "")
        {
            InitializeComponent();
            HeaderText.Text = $"Редактирование объекта: {name}";
            TbName.Text = name;
            CbApproved.IsChecked = approved;
            TbDescribe.Text = describe ?? "";
            // Расчётный статус из главного окна (колонка «Статус») — только для сведения, не редактируется.
            TbConfirmStatus.Text = string.IsNullOrEmpty(confirmStatus) ? "(не рассчитан)" : confirmStatus;
            // PROXY (AS-1892): признак Proxy = Yes + куда смотрит (ProxyCatalog, только чтение).
            TbIsProxy.Text = string.IsNullOrEmpty(isProxy) ? "— (не прокси)" : isProxy;
            TbProxyTarget.Text = string.IsNullOrEmpty(proxyTarget) ? "—" : proxyTarget;

            CbStatus.Items.Add(new ComboBoxItem { Content = "(не задан)", Tag = "" });
            CbStatus.SelectedIndex = 0;
            if (statuses != null)
            {
                foreach (var (code, title) in statuses)
                {
                    var item = new ComboBoxItem
                    {
                        Content = string.IsNullOrEmpty(title) ? code : $"{code} — {title}",
                        Tag = code
                    };
                    CbStatus.Items.Add(item);
                    if (!string.IsNullOrEmpty(statusCode) &&
                        string.Equals(code, statusCode, StringComparison.OrdinalIgnoreCase))
                        CbStatus.SelectedItem = item;
                }
            }
        }

        void Ok_Click(object sender, RoutedEventArgs e)
        {
            ResultApproved = CbApproved.IsChecked == true;
            ResultStatus = (CbStatus.SelectedItem as ComboBoxItem)?.Tag as string ?? "";
            ResultDescribe = TbDescribe.Text ?? "";
            DialogResult = true;
            Close();
        }

        void Cancel_Click(object sender, RoutedEventArgs e)
        {
            DialogResult = false;
            Close();
        }
    }
}
