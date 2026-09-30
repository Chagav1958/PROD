// WikiSyncControl.xaml.cs — вкладка «Wiki» сервиса подготовки и обновления wiki (AS-1892)
// Страница: «Таблицы для системы AIS» (Confluence, pageId 985143066), таблица 18 колонок.
// Порядок работы: Скачать -> Расхождения -> Бэкап -> Применить. Восстановление — из бэкапа.
// Секрет (пароль) — файл %USERPROFILE%\.ais-secrets\opencode\confluence_password.txt (вне git);
// логин и адрес — секция [CONFLUENCE] файла param.ini (Url, PageId, User).

using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;

namespace N4.Rudiment.Team
{
    public partial class WikiSyncControl : UserControl
    {
        /// <summary>Поставщик подготовленных данных (SQL Table «Используется в АИС» + правила полей).</summary>
        public Func<List<WikiRec>> DataProvider { get; set; }

        ConfluencePage _currentPage;   // последнее скачанное состояние страницы
        string _password = "";         // пароль из секретного файла (никогда не показываем)

        public WikiSyncControl()
        {
            InitializeComponent();
        }

        /// <summary>Вызывается из MainWindow после установки DataProvider.</summary>
        public void InitializeControl()
        {
            LoadSavedSettings();
            RefreshOursData();
            RefreshBackupsList();
            Log("Сервис wiki готов.");
            if (string.IsNullOrEmpty(_password))
                Log("ПРЕДУПРЕЖДЕНИЕ: не найден файл секрета %USERPROFILE%\\.ais-secrets\\opencode\\confluence_password.txt — «Скачать с wiki» вернёт ошибку авторизации.");
            else
                Log($"Секрет пароля Confluence найден (файл вне git). Логин: {(string.IsNullOrEmpty(TbUser.Text) ? "НЕ УКАЗАН (нужен в param.ini [CONFLUENCE] User=)" : TbUser.Text)}");
        }

        // ===================== Настройки =====================

        void LoadSavedSettings()
        {
            try
            {
                var ini = ParamStore.Load();
                TbUrl.Text = ini.Get("CONFLUENCE", "Url", "https://wiki.renins.com");
                TbPageId.Text = ini.Get("CONFLUENCE", "PageId", "985143066");
                TbUser.Text = ini.Get("CONFLUENCE", "User", "");
            }
            catch (Exception ex)
            {
                Log("Ошибка чтения настроек [CONFLUENCE]: " + ex.Message);
            }
            _password = ReadConfluenceSecret();
        }

        static string ReadConfluenceSecret()
        {
            try
            {
                var p = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.UserProfile),
                                     ".ais-secrets", "opencode", "confluence_password.txt");
                return File.Exists(p) ? File.ReadAllText(p).Trim() : "";
            }
            catch { return ""; }
        }

        ConfluenceApi CreateApi()
            => new ConfluenceApi(TbUrl.Text.Trim(), TbUser.Text.Trim(), _password, TbPageId.Text.Trim());

        // ===================== Данные подготовки =====================

        void RefreshOursData()
        {
            try
            {
                _ours = DataProvider?.Invoke() ?? new List<WikiRec>();
                GridOurs.ItemsSource = _ours;
                Log($"Подготовлено наших записей: {_ours.Count} (SQL Table «Используется в АИС» + правила полей).");
            }
            catch (Exception ex)
            {
                Log("Ошибка подготовки данных: " + ex.Message);
            }
        }

        void RefreshBackupsList()
        {
            var list = ConfluenceApi.ListBackups()
                .Select(p => new BackupItem { Name = Path.GetFileName(p), Path = p }).ToList();
            LbBackups.ItemsSource = list;
            LbBackups.SelectedIndex = list.Count > 0 ? 0 : -1;
        }

        List<WikiRec> _ours = new();

        sealed class BackupItem
        {
            public string Name { get; set; }
            public string Path { get; set; }
        }

        // ===================== Лог и статус =====================

        void Log(string msg)
        {
            var line = DateTime.Now.ToString("HH:mm:ss") + "  " + msg;
            if (Dispatcher.CheckAccess()) AppendLog(line);
            else Dispatcher.BeginInvoke(new Action(() => AppendLog(line)));
        }

        void AppendLog(string line)
        {
            WikiLog.AppendText(line + Environment.NewLine);
            WikiLog.ScrollToEnd();
        }

        void SetStatus(string text) => WikiStatus.Text = text;

        void SetBusy(bool busy)
        {
            foreach (var b in new[] { BtnRefresh, BtnFetch, BtnDiff, BtnBackup, BtnApply, BtnRestore })
                b.IsEnabled = !busy;
        }

        // ===================== События кнопок =====================

        void Refresh_Click(object sender, RoutedEventArgs e)
            => RefreshOursData();

        async void Fetch_Click(object sender, RoutedEventArgs e)
        {
            try
            {
                Log("Скачивание страницы wiki (GET)...");
                SetBusy(true);
                SetStatus("Скачивание...");
                var api = CreateApi();
                var page = await Task.Run(() => api.GetPage());
                _currentPage = page;
                GridWiki.ItemsSource = page.Rows;
                SetStatus($"Скачано: «{page.Title}», версия {page.Version}, строк таблицы: {page.Rows.Count}.");
                Log($"Скачано: «{page.Title}», версия {page.Version}, строк таблицы: {page.Rows.Count}.");
                if (page.Rows.Count == 0)
                    Log("ВНИМАНИЕ: строки таблицы (18 колонок, заголовок «ИМЯ ТАБЛИЦЫ») не найдены на странице.");
            }
            catch (Exception ex)
            {
                SetStatus("Ошибка скачивания: " + ex.Message);
                Log("ОШИБКА скачивания: " + ex.Message);
            }
            finally { SetBusy(false); }
        }

        void Diff_Click(object sender, RoutedEventArgs e)
        {
            if (_currentPage == null)
            {
                MessageBox.Show("Сначала скачайте текущие данные wiki (кнопка «Скачать с wiki»).",
                                "Расхождения", MessageBoxButton.OK, MessageBoxImage.Information);
                return;
            }
            var p = CompareOursWithWiki(_ours, _currentPage);
            var sb = new StringBuilder();
            sb.AppendLine($"Новых (нет в wiki): {p.NewCount}");
            sb.AppendLine($"Изменённых (непустые поля отличаются): {p.ChangedCount}");
            sb.AppendLine($"Совпавших (без изменений): {p.SameCount}");
            foreach (var d in p.Details) sb.AppendLine("  • " + d);
            var text = sb.ToString();
            Log("Расхождения с wiki:\n" + text);
            MessageBox.Show(text, "Расхождения с wiki", MessageBoxButton.OK, MessageBoxImage.Information);
        }

        void Backup_Click(object sender, RoutedEventArgs e)
        {
            if (_currentPage == null)
            {
                MessageBox.Show("Сначала скачайте текущие данные wiki (кнопка «Скачать с wiki»).",
                                "Бэкап", MessageBoxButton.OK, MessageBoxImage.Information);
                return;
            }
            try
            {
                var path = ConfluenceApi.SaveBackup(_currentPage, "бэкап прежних данных (вручную)");
                RefreshBackupsList();
                SetStatus("Бэкап прежних данных сохранён: " + Path.GetFileName(path));
                Log("Бэкап сохранён: " + path);
            }
            catch (Exception ex)
            {
                SetStatus("Ошибка бэкапа: " + ex.Message);
                Log("ОШИБКА бэкапа: " + ex.Message);
            }
        }

        async void Apply_Click(object sender, RoutedEventArgs e)
        {
            if (_currentPage == null)
            {
                MessageBox.Show("Сначала скачайте текущие данные wiki (кнопка «Скачать с wiki»).",
                                "Применить изменения", MessageBoxButton.OK, MessageBoxImage.Information);
                return;
            }
            if (_ours.Count == 0)
            {
                MessageBox.Show("Нет подготовленных данных (кнопка «Обновить данные»).",
                                "Применить изменения", MessageBoxButton.OK, MessageBoxImage.Warning);
                return;
            }

            ConfluenceApi.MergePreview preview;
            try { (_, preview) = ConfluenceApi.Merge(_ours, _currentPage); }
            catch (Exception ex)
            {
                Log("ОШИБКА подготовки merge: " + ex.Message);
                MessageBox.Show(ex.Message, "Применить изменения", MessageBoxButton.OK, MessageBoxImage.Error);
                return;
            }
            if (preview.NewCount + preview.ChangedCount == 0)
            {
                MessageBox.Show("Расхождений нет: все подготовленные записи уже актуальны в wiki.",
                                "Применить изменения", MessageBoxButton.OK, MessageBoxImage.Information);
                return;
            }
            var confirm = MessageBox.Show(
                $"Страница: «{_currentPage.Title}» (версия {_currentPage.Version} → {_currentPage.Version + 1}).\n\n" +
                $"Новых строк: {preview.NewCount}\nИзменённых: {preview.ChangedCount}\nСовпавших: {preview.SameCount}\n\n" +
                "Перед применением будет сохранён бэкап прежних данных. Продолжить?",
                "Применить изменения к wiki", MessageBoxButton.YesNo, MessageBoxImage.Question);
            if (confirm != MessageBoxResult.Yes) return;

            try
            {
                SetBusy(true);
                SetStatus("Применение изменений...");
                string backupName = "";
                await Task.Run(() =>
                {
                    var api = CreateApi();
                    // 1) бэкап прежних данных
                    var bp = ConfluenceApi.SaveBackup(_currentPage, "авто-бэкап перед применением");
                    backupName = Path.GetFileName(bp);
                    // 2) merge и PUT (версия +1)
                    var (body, _) = ConfluenceApi.Merge(_ours, _currentPage);
                    _currentPage.BodyHtml = body;
                    api.PutPage(_currentPage);
                    // 3) перечитать страницу (актуальные строки/версия)
                    _currentPage = api.GetPage();
                });
                GridWiki.ItemsSource = _currentPage.Rows;
                RefreshBackupsList();
                SetStatus("Изменения применены к wiki (версия " + _currentPage.Version + ").");
                Log($"Изменения применены: версия {_currentPage.Version}; бэкап прежних данных: {backupName}.");
            }
            catch (Exception ex)
            {
                SetStatus("Ошибка применения: " + ex.Message);
                Log("ОШИБКА применения: " + ex.Message);
            }
            finally { SetBusy(false); }
        }

        async void Restore_Click(object sender, RoutedEventArgs e)
        {
            if (!(LbBackups.SelectedItem is BackupItem item))
            {
                MessageBox.Show("Выберите бэкап из списка.", "Восстановление", MessageBoxButton.OK, MessageBoxImage.Information);
                return;
            }
            var confirm = MessageBox.Show(
                $"Вернуть страницу к состоянию бэкапа «{item.Name}»?\n" +
                "Будет выполнен PUT с телом из бэкапа (версия страницы увеличится на 1).",
                "Восстановление из бэкапа", MessageBoxButton.YesNo, MessageBoxImage.Question);
            if (confirm != MessageBoxResult.Yes) return;

            try
            {
                SetBusy(true);
                SetStatus("Восстановление из бэкапа...");
                string restName = item.Name;
                await Task.Run(() =>
                {
                    var restore = ConfluenceApi.LoadBackup(item.Path);
                    var api = CreateApi();
                    var cur = api.GetPage();            // актуальная версия сервера
                    restore.Id = cur.Id;
                    restore.Title = cur.Title;
                    restore.Version = cur.Version;      // PUT сделает version+1 от текущей
                    api.PutPage(restore);
                    _currentPage = api.GetPage();
                });
                GridWiki.ItemsSource = _currentPage.Rows;
                SetStatus("Восстановлено из бэкапа «" + restName + "» (версия " + _currentPage.Version + ").");
                Log("Восстановлено из бэкапа: " + restName + " (версия " + _currentPage.Version + ").");
            }
            catch (Exception ex)
            {
                SetStatus("Ошибка восстановления: " + ex.Message);
                Log("ОШИБКА восстановления: " + ex.Message);
            }
            finally { SetBusy(false); }
        }

        // ===================== Сравнение для «Расхождения» (без мутаций) =====================

        static ConfluenceApi.MergePreview CompareOursWithWiki(List<WikiRec> ours, ConfluencePage page)
        {
            var preview = new ConfluenceApi.MergePreview();
            var oursByName = new Dictionary<string, WikiRec>(StringComparer.OrdinalIgnoreCase);
            foreach (var o in ours)
                if (!string.IsNullOrEmpty(o.ObjName) && !oursByName.ContainsKey(o.ObjName))
                    oursByName[o.ObjName] = o;

            foreach (var w in page.Rows)
            {
                if (oursByName.TryGetValue(w.ObjName, out var o))
                {
                    if (FieldsDiffer(w, o)) { preview.ChangedCount++; preview.Details.Add("изменено: " + w.ObjName); }
                    else preview.SameCount++;
                }
                else preview.SameCount++;
            }
            foreach (var o in ours)
                if (!page.Rows.Any(r => string.Equals(r.ObjName, o.ObjName, StringComparison.OrdinalIgnoreCase)))
                { preview.NewCount++; preview.Details.Add("новая: " + o.ObjName); }
            return preview;
        }

        static bool FieldsDiffer(WikiRec w, WikiRec o)
            => (!string.IsNullOrEmpty(o.DescribedEarlier) && w.DescribedEarlier != o.DescribedEarlier)
            || (!string.IsNullOrEmpty(o.Description) && w.Description != o.Description)
            || (!string.IsNullOrEmpty(o.CrudReadOnly) && w.CrudReadOnly != o.CrudReadOnly)
            || (!string.IsNullOrEmpty(o.MasterSystem) && w.MasterSystem != o.MasterSystem)
            || (!string.IsNullOrEmpty(o.ToPostgres) && w.ToPostgres != o.ToPostgres)
            || (!string.IsNullOrEmpty(o.Replication) && w.Replication != o.Replication)
            || (!string.IsNullOrEmpty(o.DataSync) && w.DataSync != o.DataSync)
            || (!string.IsNullOrEmpty(o.IsProxy) && w.IsProxy != o.IsProxy)
            || (!string.IsNullOrEmpty(o.ProxyTarget) && w.ProxyTarget != o.ProxyTarget);
    }
}