// N4.Rudiment.Team — Коллективная инвентаризация БД (AS-1892, роль «Участник»)
// WPF ДО: просмотр каталога из galaxy.golden (таблицы AS_1892_DescribeAIS_*),
// поиск/фильтры, ручное Согласовано и СТАТУС (ПКМ) -> ObjManual + ChangeLog,
// журнал изменений, экспорт (MD/CSV/JSON), цепочки от первоисточника.
// Дизайн окон совпадает с полной версией N4.Rudiment (ведущий).
// Отличия: + вкладка «Параметры», кнопки ведущего задизейблены, полные тултипы.

using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Data;
using System.Data.Odbc;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;
using System.Windows.Media;
using Microsoft.Extensions.Configuration;
using Microsoft.Win32;

namespace N4.Rudiment.Team
{
    public partial class MainWindow : Window
    {
        // .NET 6: кодировка 1251 (Windows-1251) требует регистрации провайдера CodePages.
        static MainWindow()
        {
            Encoding.RegisterProvider(CodePagesEncodingProvider.Instance);
        }

        // ===================== НАСТРОЙКИ (локально, вне git) =====================
        private readonly string _configPath = Path.Combine(
            Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
            "N4.Rudiment.Team", "settings.json");
        private string _server = "", _database = "golden", _login = "", _password = "";
        private bool _verified;

        private OdbcConnection _conn;
        // Исходная строка подключения С ПАРОЛЕМ: OdbcConnection.ConnectionString после
        // Open() отдаёт строку без пароля (см. Connect()), для ProxyCatalog.Load нужна полная.
        private string _connStringFull;
        private string _userName = "";
        private string _hostName = "";

        // ===================== ДАННЫЕ =====================
        public ObservableCollection<RudimentRow> AllObjects { get; } = new();
        public ObservableCollection<RudimentRow> ConfirmedAll { get; } = new();
        public ObservableCollection<RudimentRow> UnconfirmedAll { get; } = new();
        public ObservableCollection<VersionedRow> VersionedTables { get; } = new();

        // Представления
        ICollectionView _allView, _confView, _unconfView, _verView;
        List<RudimentRow> _allSearchMatches = new(), _confSearchMatches = new(), _unconfSearchMatches = new();
        List<VersionedRow> _verSearchMatches = new();
        int _allSearchIndex = -1, _confSearchIndex = -1, _unconfSearchIndex = -1, _verSearchIndex = -1;

        // Кэши: Источник (кто использовал) / Состав (что использовал) / DESCRIBE
        Dictionary<string, string> _sendersCache = new(StringComparer.OrdinalIgnoreCase);
        Dictionary<string, string> _usedCache = new(StringComparer.OrdinalIgnoreCase);
        Dictionary<string, string> _describeCache = new(StringComparer.OrdinalIgnoreCase);
        // Используются в АИС (BFS от первоисточников) и островные
        Dictionary<string, string> _confirmReason = new(StringComparer.OrdinalIgnoreCase);
        HashSet<string> _confirmedSet = new(StringComparer.OrdinalIgnoreCase);
        HashSet<string> _islandSet = new(StringComparer.OrdinalIgnoreCase);

        // Объекты каталога
        Dictionary<string, int> _objIdByName = new(StringComparer.OrdinalIgnoreCase);
        List<ObjRec> _allObj = new();
        HashSet<string> _entryPoints = new(StringComparer.OrdinalIgnoreCase);
        Dictionary<string, string> _parentMap = new(StringComparer.OrdinalIgnoreCase); // имя -> родитель (по цепочке queue)
        Dictionary<string, HashSet<string>> _uses = new(StringComparer.OrdinalIgnoreCase);   // from -> to (кроме pb_inherit)
        Dictionary<string, HashSet<string>> _usedBy = new(StringComparer.OrdinalIgnoreCase); // to -> from (входящие)
        Dictionary<string, string> _inherit = new(StringComparer.OrdinalIgnoreCase);         // from -> предок (pb_inherit)

        // Согласовано / СТАТУС (ObjManual)
        HashSet<string> _approvedSet = new(StringComparer.OrdinalIgnoreCase);
        Dictionary<string, string> _manualStatus = new(StringComparer.OrdinalIgnoreCase);
        // Ручное перекрытие расчётного статуса использования (Э9): name -> «Используется в АИС»/«Не используется».
        // Хранится в AS_1892_DescribeAIS_ObjManual.om_status_override; '' = нет перекрытия (по расчёту).
        Dictionary<string, string> _overrideStatus = new(StringComparer.OrdinalIgnoreCase);
        // Доступна ли колонка om_status_override в текущей БД (сервер мог быть без миграции):
        // при отсутствии приложение работает, но перекрытие статуса недоступно.
        bool _overrideColAvailable = true;
        bool _isLoadingData; // защита от параллельных загрузок (общие HashSet не потокобезопасны)
        Dictionary<string, List<RudimentRow>> _rowsByName = new(StringComparer.OrdinalIgnoreCase);
        bool _approvedSyncing;
        bool _statusMenusBuilt;
        List<string> _statusList = new();
        Dictionary<string, string> _statusTitles = new();
        // Отложенное сохранение ручных изменений участника (Согласовано/СТАТУС)
        Dictionary<int, PendingChange> _pending = new();
        bool _suppressSave;
        bool _isFirstConnect = true; // первое успешное подключение: перейти на вкладку «Возможно рудименты»
        bool _updating;              // идёт обновление ПО: закрытие без вопроса о несохранённых (уже обработано)
        bool _workplaceRestored;     // место работы уже восстановлено из param.ini в этой сессии
        string _savedEncryptedPwd = ""; // ранее сохранённый зашифрованный пароль (не стирать при выключенной галочке)

        public MainWindow()
        {
            InitializeComponent();
            // СТАНДАРТ2 §4.1: овальные края безрамочного НЕпрозрачного окна —
            // CreateRoundRectRgn + SetWindowRgn (регион окна) и отключение рамки DWM
            // (DWMWA_NCRENDERING_POLICY = DWMNCRP_DISABLED). Повторный вызов безопасен.
            N4.Standard2.Std2Chrome.Apply(this);

            // Сервис wiki (Э5): данные подготовки — SQL Table «Используется в АИС» + правила полей
            WikiCtrl.DataProvider = BuildWikiData;
            WikiCtrl.InitializeControl();
            _userName = Environment.UserName;
            _hostName = Environment.MachineName;
            Loaded += MainWindow_Loaded;
            Closing += (s, e) =>
            {
                // Перед закрытием: если есть несохранённые ручные изменения — спросить
                if (!_updating && !ConfirmSavePendingOnExit()) { e.Cancel = true; return; }
                // Место работы запоминаем при любом закрытии программы (в param.ini)
                SaveWorkplaceToParamIni();
                _conn?.Close();
            };
        }

        async void MainWindow_Loaded(object sender, RoutedEventArgs e)
        {
            try
            {
                LoadSettings();
                SetupToolTips();
                StampLocalVersion();

                if (_verified && !string.IsNullOrEmpty(_server) && !string.IsNullOrEmpty(_login)
                    && !string.IsNullOrEmpty(_password))
                {
                    try
                    {
                        Connect();
                        BtnRefresh.IsEnabled = true;
                    }
                    catch (Exception ex)
                    {
                        StatusDetails.Text = $"Подключение не удалось: {ex.Message}";
                        ShowParamsTab();
                        MessageBox.Show($"Не удалось подключиться к базе.\n{ex.Message}\n\nПроверьте параметры на вкладке «Параметры».",
                            "N4.Rudiment.Team", MessageBoxButton.OK, MessageBoxImage.Warning);
                        return;
                    }
                    await LoadData();
                    // Место работы: восстанавливаем последнее сохранённое (param.ini).
                    // Если его ещё не было — обычный переход на «Возможно рудименты».
                    if (!RestoreWorkplaceFromParamIni())
                        GoToUnconfirmedSqlTableType();
                }
                else
                {
                    ShowParamsTab();
                    // Пароль был сохранён, но сейчас его нет (ранние версии умели стирать его
                    // при выключенной галочке «Сохранить пароль») — подсказываем, что делать.
                    if (_verified && !string.IsNullOrEmpty(_server) && !string.IsNullOrEmpty(_login))
                        StatusDetails.Text = "Пароль не сохранён: введите его на вкладке «Параметры» и отметьте «Сохранить пароль»";
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Ошибка запуска ДО:\n{ex.Message}\n\n{ex.StackTrace}", "N4.Rudiment.Team",
                    MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        // ===================== МЕСТО РАБОТЫ: param.ini =====================
        // Секции WORKPLACE* файла param.ini (рядом с exe, резерв — %LOCALAPPDATA%).
        // Запись — при любом закрытии программы и перед обновлением ПО;
        // чтение и восстановление — при каждом открытии (после загрузки данных).

        /// <summary>Запомнить текущее место работы в param.ini (секции WORKPLACE*).</summary>
        void SaveWorkplaceToParamIni()
        {
            try
            {
                var ini = ParamStore.Load();
                var stamp = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                CaptureWorkplace().WriteTo(ini, stamp);
                ParamStore.Save(ini, ParamStore.Header());
            }
            catch { /* место работы — вспомогательные данные: не мешаем работе программы */ }
        }

        /// <summary>Восстановить последнее сохранённое место работы из param.ini.</summary>
        /// <returns>true, если место работы было и применено; false — если его ещё нет.</returns>
        bool RestoreWorkplaceFromParamIni()
        {
            if (_workplaceRestored) return true;
            try
            {
                var ini = ParamStore.Load();
                // Признак сохранённого места работы — дата записи в секции [WORKPLACE].
                // Пока её нет (например, в эталонном param.ini дистрибутива) — работаем с настройками по умолчанию.
                var savedAt = ini.Get(WorkplaceDto.SecMain, WorkplaceDto.KeyDate, "");
                if (string.IsNullOrEmpty(savedAt) || !WorkplaceDto.Sections.Any(ini.HasParams))
                    return false;

                var d = WorkplaceDto.ReadFrom(ini);
                RestoreWorkplace(d);
                _workplaceRestored = true;
                StatusDetails.Text = $"Место работы восстановлено из param.ini (сохранено {savedAt})";
            }
            catch { return false; }
            return _workplaceRestored;
        }

        /// <summary>Записать в param.ini дату установленной локальной версии ПО (секции [VERSION]/[UPDATE]).</summary>
        void StampLocalVersion()
        {
            try
            {
                var exe = Environment.ProcessPath;
                if (string.IsNullOrEmpty(exe) || !File.Exists(exe)) return;
                var ini = ParamStore.Load();
                if (string.IsNullOrEmpty(ini.Get(VersionInfo.SecVersion, VersionInfo.KeyDate)) ||
                    string.IsNullOrEmpty(ini.Get(VersionInfo.SecUpdate, VersionInfo.KeyShareDir)))
                {
                    VersionInfo.Write(ini,
                        File.GetLastWriteTime(exe).ToString("dd.MM.yyyy HH:mm:ss"),
                        Path.GetFileName(exe),
                        Sha256Of(exe),
                        TeamShareDir);
                    ParamStore.Save(ini, ParamStore.Header());
                }
            }
            catch { }
        }

        void Connect()
        {
            // Вызывается из MainWindow_Loaded (UI-поток) — параметры читать из UI допустимо.
            // Для фонового вызова используется перегрузка Connect(server, database, login, pwd).
            Connect(TbServer.Text.Trim(),
                    string.IsNullOrWhiteSpace(TbDatabase.Text.Trim()) ? "golden" : TbDatabase.Text.Trim(),
                    TbLogin.Text.Trim(),
                    PbPassword.Password);
        }

        void Connect(string server, string database, string login, string pwd)
        {
            if (_conn != null) { try { _conn.Close(); } catch { } _conn = null; }
            _proxyTargets = null; // новый сервер/БД — справочник прокси-таблиц загрузить заново
            var cs = BuildConnectionString(server, database, login, pwd);
            // ВАЖНО: сохраняем ИСХОДНУЮ строку (с паролем). После Open() свойство
            // OdbcConnection.ConnectionString ПОДМЕНЯЕТСЯ драйвером и пароль из неё УБИРАЕТ
            // (защита .NET, Persist Security Info=false по умолчанию). Если передать её
            // в ProxyCatalog.Load — новое соединение открыть не сможет, ошибка проглотится
            // пустым catch, справочник останется пустым и колонки PROXY будут без значений
            // (диагностика: NEXT4\Script\ProxyProbe --opened, проверено 01.10.2026).
            _connStringFull = cs;
            _conn = new OdbcConnection(cs);
            _conn.Open();
        }

        // ===================== SPRAVOCHNIK PROXY-TABLITS (AS-1892) =====================
        // Ключ "db|имя" -> remote-цель (куда смотрит proxy). Источник: ProxyCatalog
        // (sysobjects.sysstat2 & 2048 + sysattributes class=9, см. ProxyCatalog.cs).
        // Ленивая загрузка один раз на сессию подключения (1 SELECT на БД), сброс в Connect().
        // Для подсоединений используем _connStringFull (с паролем), а НЕ _conn.ConnectionString.
        Dictionary<string, string> _proxyTargets;
        readonly object _proxyLock = new object();
        Dictionary<string, string> ProxyTargets
        {
            get
            {
                if (_proxyTargets == null)
                    lock (_proxyLock)
                        if (_proxyTargets == null && _connStringFull != null && _conn != null)
                            _proxyTargets = ProxyCatalog.Load(_connStringFull, "golden", "mis");
                // До подключения пустой словарь НЕ кешируем: иначе справочник прокси
                // никогда не загрузится (сброс _proxyTargets есть только в Connect()).
                return _proxyTargets
                    ?? new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
            }
        }

        // Признак и цель proxy для объекта ("db|имя"); прокси -> ("Yes", pathname).
        (string isProxy, string target) ProxyInfo(string db, string name)
        {
            if (string.IsNullOrEmpty(name)) return ("", "");
            if (ProxyTargets.TryGetValue(ProxyCatalog.Key(db, name), out var t))
                return ("Yes", t ?? "");
            return ("", "");
        }

        string BuildConnectionString(string server, string database, string login, string pwd)
        {
            var knownAliases = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase)
            {
                ["galaxy"] = "ren-msksql02.mos.renins.com,4100",
                ["dev_golden"] = "ren-mskdev03.mos.renins.com,4100",
                ["dev"] = "ren-mskdev03.mos.renins.com,4101",
                ["prod"] = "ren-mskprod01.mos.renins.com,4100",
            };

            var sb = new StringBuilder();
            sb.Append("Driver={Adaptive Server Enterprise};");
            sb.Append($"Server={server};");
            if (knownAliases.TryGetValue(server, out var netAddr))
                sb.Append($"NetworkAddress={netAddr};");
            sb.Append($"Database={database};Uid={login};Pwd={pwd};");
            return sb.ToString();
        }

        // ===================== НАСТРОЙКИ: чтение/запись (DPAPI) =====================
        void LoadSettings()
        {
            try
            {
                if (!File.Exists(_configPath)) return;
                var config = new Microsoft.Extensions.Configuration.ConfigurationBuilder()
                    .AddJsonFile(_configPath, optional: true)
                    .Build();
                _server = config["AppSettings:DefaultServer"] ?? "";
                _database = config["AppSettings:DefaultDatabase"] ?? "golden";
                _login = config["AppSettings:DefaultLogin"] ?? "";
                _verified = bool.TryParse(config["AppSettings:Verified"], out var v) && v;
                var encPwd = config["AppSettings:EncryptedPassword"];
                _savedEncryptedPwd = encPwd ?? "";
                if (!string.IsNullOrEmpty(encPwd))
                {
                    try { _password = DpapiUnprotect(encPwd); } catch { _password = ""; }
                }
                TbServer.Text = _server;
                TbDatabase.Text = _database;
                TbLogin.Text = _login;
                if (!string.IsNullOrEmpty(_password)) PbPassword.Password = _password;
            }
            catch { /* игнорируем ошибки чтения */ }
        }

        void SaveSettings()
        {
            try
            {
                var dir = Path.GetDirectoryName(_configPath);
                if (!Directory.Exists(dir)) Directory.CreateDirectory(dir);

                var dict = new Dictionary<string, string>
                {
                    ["AppSettings:DefaultServer"] = TbServer.Text.Trim(),
                    ["AppSettings:DefaultDatabase"] = TbDatabase.Text.Trim(),
                    ["AppSettings:DefaultLogin"] = TbLogin.Text.Trim(),
                    ["AppSettings:Verified"] = _verified ? "true" : "false",
                };
                if (CbSavePwd.IsChecked == true && !string.IsNullOrEmpty(PbPassword.Password))
                    dict["AppSettings:EncryptedPassword"] = DpapiProtect(PbPassword.Password);
                else if (!string.IsNullOrEmpty(_savedEncryptedPwd))
                    dict["AppSettings:EncryptedPassword"] = _savedEncryptedPwd; // не стираем ранее сохранённый пароль
                else
                    dict["AppSettings:EncryptedPassword"] = "";

                var json = System.Text.Json.JsonSerializer.Serialize(dict,
                    new System.Text.Json.JsonSerializerOptions { WriteIndented = true });
                File.WriteAllText(_configPath, json);
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Не удалось сохранить настройки: {ex.Message}", "Предупреждение",
                    MessageBoxButton.OK, MessageBoxImage.Warning);
            }
        }

        string DpapiProtect(string plainText)
        {
            var data = Encoding.Unicode.GetBytes(plainText);
            var protectedData = ProtectedData.Protect(data, null, DataProtectionScope.CurrentUser);
            return Convert.ToBase64String(protectedData);
        }

        string DpapiUnprotect(string encryptedText)
        {
            var data = Convert.FromBase64String(encryptedText);
            var unprotectedData = ProtectedData.Unprotect(data, null, DataProtectionScope.CurrentUser);
            return Encoding.Unicode.GetString(unprotectedData);
        }

        // ===================== ТУЛТИПЫ (полная информация об объекте) =====================
        void SetupToolTips()
        {
            // Вкладки
            var tabTips = new Dictionary<string, string>
            {
                ["Все объекты"] = "Полный каталог объектов инвентаризации с Источником/Составом/DESCRIBE",
                ["Используются в АИС"] = "Достижимы от первоисточников (BFS + предки PB) — используются в АИС",
                ["Возможно рудименты"] = "НЕ достижимы от первоисточников — кандидаты в рудименты (проверить вручную)",
                ["Версионные копии"] = "Копии/версии таблиц по паттернам имени (_old, _copy, _vN, даты)",
                ["Итоговый отчёт"] = "Сводный отчёт по каталогу: используемые в АИС/возможные рудименты, Согласовано",
                ["Параметры"] = "Подключение к galaxy.golden (AS_1892_DescribeAIS_*) — заполняется при первом запуске",
            };
            foreach (TabItem tab in MainTabControl.Items)
            {
                var h = (tab.Header as string) ?? (tab.Header?.ToString() ?? "");
                if (tabTips.TryGetValue(h, out var tip)) tab.ToolTip = tip;
                else if (string.IsNullOrEmpty(tab.ToolTip?.ToString())) tab.ToolTip = h;
            }

            // Кнопки
            BtnRefresh.ToolTip = "Загрузить/обновить каталог объектов из galaxy.golden (заново читает AS_1892_DescribeAIS_*)";
            BtnUpdateSoft.ToolTip = "Сервис «Обновить ПО»: скачивает новую версию из сетевой папки \\\\servdev\\Software\\AI\\AS-1892 и перезапускает программу с восстановлением места работы";
            BtnClassify.ToolTip = "Доступно только ведущему (в полной версии N4.Rudiment)";
            BtnDescribe.ToolTip = "Доступно только ведущему (в полной версии N4.Rudiment)";
            BtnGenScript.ToolTip = "Доступно только ведущему (в полной версии N4.Rudiment)";
            BtnExportSel.ToolTip = "Выгрузить выделенные объекты. Диалог открывается с дефолтом «Все» по всем колонкам (пользователь уже выбрал — не нужно дополнительно фильтровать); формат SQL INSERT. После экспорта выделение сохраняется (Э9.2).";
            BtnExportAll.ToolTip = "Выгрузить все объекты с полной информацией (MD/CSV/JSON)";
            BtnJournal.ToolTip = "Журнал изменений: кто, когда и что менял (Согласовано/СТАТУС)";

            // Поля подключения
            TbServer.ToolTip = "Имя сервера ASE, например galaxy; для известных алиасов адрес подставится автоматически";
            TbDatabase.ToolTip = "Имя базы данных (golden)";
            TbLogin.ToolTip = "Логин пользователя БД";
            PbPassword.ToolTip = "Пароль (маскируется)";
            CbShowPwd.ToolTip = "Показать/скрыть пароль";
            CbSavePwd.ToolTip = "Сохранять пароль зашифрованным (DPAPI) в %LOCALAPPDATA%\\N4.Rudiment.Team\\settings.json";
            BtnTestConn.ToolTip = "Подключиться и загрузить каталог объектов из galaxy.golden";

            // Расширенные тултипы заголовков колонок основных гридов (в дополнение к стилю XAML)
            SetColumnHeadTips(AllGrid);
            SetColumnHeadTips(ConfirmedGrid);
            SetColumnHeadTips(UnconfirmedGrid);
            SetColumnHeadTips(VerGrid);
        }

        void SetColumnHeadTips(DataGrid dg)
        {
            if (dg == null) return;
            var tips = new Dictionary<string, string>
            {
                ["Согласовано"] = "Ручное согласование участником: Да/Нет (сохраняется в AS_1892_DescribeAIS_ObjManual с записью в журнал)",
                ["Вид"] = "Вид объекта: PB (PowerBuilder) или SQL",
                ["Объект"] = "Имя объекта",
                ["Тип"] = "Тип объекта (Table, View, Procedure, DataWindow и т.д.)",
                ["Библиотека"] = "Библиотека PBL (для SQL — имя БД: golden или mis)",
                ["БД"] = "База данных объекта SQL: golden или mis (для PB — пусто)",
                ["Статус"] = "Статус использования (расчётный): Используется в АИС / Островной / Не используется",
                ["PROXY"] = "Признак прокси-объекта ASE (sysobjects.sysstat2 & 2048): Yes — объект-прокси (данные лежат в другой БД/сервере)",
                ["КУДА СМОТРИТ"] = "Remote-цель прокси-объекта (sysattributes class=9, char_value): например loopback.golden.dbo.usp_xxx или prod_lnx.mis.dbo.\"table\"; у файлов — путь вида /sybdata/...",
                ["СТАТУС"] = "Ручной СТАТУС участника (new/processed/skipped/deferred): ПКМ → «СТАТУС (ручной)», сохраняется в ObjManual",
                ["Источник"] = "Кто использовал объект (входящие связи Lnk + цепочка обработки Queue)",
                ["Источник (кто использовал)"] = "Кто использовал объект (входящие связи Lnk + цепочка обработки Queue)",
                ["Состав"] = "Что использовал объект (исходящие связи Lnk)",
                ["Состав (что использовал)"] = "Что использовал объект (исходящие связи Lnk)",
                ["DESCRIBE"] = "Title + комментарии SENDER (без ссылок SYBASE/SUPRT)",
                ["Причина включения в АИС"] = "Откуда объект достижим: первоисточник / родитель по цепочке / предок PB",
                ["Имя копии"] = "Имя версионной/копийной таблицы",
                ["Оригинал"] = "Таблица-оригинал по паттерну имени",
                ["Паттерн"] = "Обнаруженный паттерн версионной копии (_old, _copy, _vN, дата...)",
                ["Действие"] = "Рекомендация: DELETE (дубликат) / REVIEW (проверить)",
                ["Обоснование"] = "Почему объект отнесён к версионным копиям",
            };
            foreach (var col in dg.Columns)
            {
                var h = col.Header as string;
                if (string.IsNullOrEmpty(h)) continue;
                if (tips.TryGetValue(h, out var tip))
                    col.Header = new TextBlock { Text = h, ToolTip = tip, VerticalAlignment = VerticalAlignment.Center };
            }
        }

        static string Cap(string s, int max = 400)
        {
            if (string.IsNullOrEmpty(s)) return "";
            s = s.Replace("\r", " ").Replace("\n", " ");
            return s.Length <= max ? s : s.Substring(0, max) + "…";
        }

        // Тултипы на строках грида ОТКЛЮЧЕНЫ (замечание: не вызывать вспомогательное окно
        // при движении мышки). Остаются только тултипы заголовков колонок (SetColumnHeadTips).

        // ===================== ПОДКЛЮЧЕНИЕ / ПРОВЕРКА =====================
        async void BtnTestConn_Click(object sender, RoutedEventArgs e)
        {
            try
            {
                // Читаем параметры в UI-потоке ДО фоновой работы:
                // из Task.Run UI-элементы недоступны (cross-thread InvalidOperationException).
                var server = TbServer.Text.Trim();
                var database = string.IsNullOrWhiteSpace(TbDatabase.Text.Trim()) ? "golden" : TbDatabase.Text.Trim();
                var login = TbLogin.Text.Trim();
                var pwd = PbPassword.Password;
                ShowProgress("Подключение и проверка таблиц...", true);
                await Task.Run(() => Connect(server, database, login, pwd));
                _verified = true;
                BtnRefresh.IsEnabled = true;
                SaveSettings();
                ShowProgress("Подключение установлено, загрузка данных...", true);
                LoadData();
                // Очевидные сообщения не выводим. Переход на вкладку — только при первом подключении,
                // чтобы повторное «обновить данные» не выдёргивало пользователя с текущей вкладки.
                if (_isFirstConnect)
                {
                    // Если место работы уже было сохранено в param.ini — восстанавливаем его,
                    // иначе обычный переход на «Возможно рудименты».
                    if (!RestoreWorkplaceFromParamIni())
                        GoToUnconfirmedSqlTableType();
                    _isFirstConnect = false;
                }
            }
            catch (Exception ex)
            {
                _verified = false;
                StatusDetails.Text = $"Ошибка подключения: {ex.Message}";
                MessageBox.Show($"Ошибка подключения:\n{ex.Message}", "Ошибка",
                    MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        void ShowParamsTab()
        {
            foreach (TabItem tab in MainTabControl.Items)
            {
                if ((tab.Header as string) == "Параметры") { MainTabControl.SelectedItem = tab; return; }
            }
            MainTabControl.SelectedIndex = 5;
        }

        void GoToUnconfirmedSqlTableType()
        {
            try
            {
                MainTabControl.SelectedIndex = 2; // Возможно рудименты
                UnconfirmedInner.SelectedIndex = 2; // SQL
                UnconfirmedSqlInner.SelectedIndex = 1; // По типам
                foreach (TabItem ti in UnconfirmedSqlTypeTabs.Items)
                {
                    var h = (ti.Header as TextBlock)?.Text ?? ti.Header?.ToString() ?? "";
                    if (string.Equals(h.Trim(), "Table", StringComparison.OrdinalIgnoreCase))
                    {
                        UnconfirmedSqlTypeTabs.SelectedItem = ti;
                        break;
                    }
                }
            }
            catch { }
        }

        // ===================== ЗАГРУЗКА ДАННЫХ =====================
        async Task LoadData()
        {
            if (_isLoadingData)
            {
                // Повторный «Обновить данные»/«Проверить подключение» во время загрузки — игнорируем:
                // параллельные загрузки гоняются за общими HashSet («concurrent update corrupted state»).
                return;
            }
            _isLoadingData = true;
            ShowProgress("Загрузка данных...", true);
            _rowsByName.Clear();
            try
            {
                // Тяжёлая работа (БД + расчёты) — в фоновом потоке и ТОЛЬКО в локальных коллекциях:
                // общие поля-коллекции из фонового потока не трогаем (HashSet/Dictionary не потокобезопасны).
                var (allRows, verRows, confirmed, island, reason, approve, status, overrideStatus) = await Task.Run(() =>
                {
                    var locApprove = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                    var locStatus = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
                    var locOverride = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
                    LoadDictionary(locApprove, locStatus, locOverride); // объекты, связи, кэши + Согласовано/СТАТУС/перекрытие из БД
                    ApplyPendingToState(locApprove, locStatus, locOverride); // несохранённые ручные правки не теряются
                    var locConfirmed = BuildConfirmedSet(); // локальные наборы «Используются в АИС»
                    // Э9: ручное перекрытие расчётного статуса (om_status_override) поверх набора,
                    // чтобы колонка «Статус», фильтры, вкладка «Используются в АИС» и правила wiki были согласованы.
                    ApplyOverrideToSets(locOverride, locConfirmed.Confirmed, locConfirmed.Island, locConfirmed.Reason);
                    var ver = BuildVersionedRows();
                    var all = BuildAllRows(locConfirmed.Confirmed, locConfirmed.Island, locConfirmed.Reason, locApprove, locStatus);
                    return (all, ver, locConfirmed.Confirmed, locConfirmed.Island, locConfirmed.Reason, locApprove, locStatus, locOverride);
                });

                // UI-поток (после await контекст WPF возвращается): атомарная публикация готовых наборов —
                // присвоение ссылок (не копирование): UI всегда видит целостный «старый» или «новый» набор.
                _confirmedSet = confirmed;
                _islandSet = island;
                _confirmReason = reason;
                _approvedSet = approve;
                _manualStatus = status;
                _overrideStatus = overrideStatus;

                // UI-поток (после await WPF-контекст возвращается на UI)
                AllObjects.Clear(); ConfirmedAll.Clear(); UnconfirmedAll.Clear(); VersionedTables.Clear();
                _suppressSave = true;
                try
                {
                    foreach (var r in allRows)
                    {
                        RegisterRow(r);
                        AllObjects.Add(r);
                        if (_confirmedSet.Contains(r.Name)) ConfirmedAll.Add(r); else UnconfirmedAll.Add(r);
                    }
                    foreach (var v in verRows) VersionedTables.Add(v);
                }
                finally { _suppressSave = false; }

                AllGrid.ItemsSource = AllObjects;
                ConfirmedGrid.ItemsSource = ConfirmedAll;
                UnconfirmedGrid.ItemsSource = UnconfirmedAll;
                VerGrid.ItemsSource = VersionedTables;

                SetupViews();
                // Тултипы строк отключены (замечание 1): только заголовки колонок (SetColumnHeadTips в SetupViews)
                if (!_statusMenusBuilt)
                {
                    AppendStatusMenus(AllGrid);
                    AppendStatusMenus(ConfirmedGrid);
                    AppendStatusMenus(UnconfirmedGrid);
                    AppendStatusMenus(VerGrid);
                    _statusMenusBuilt = true;
                }

                PopulateConfirmedTabs(); // создаёт вложенные вкладки PB/SQL (с тултипами и статус-меню)
                UpdateStats();
                UpdateLinkStats();
            }
            catch (Exception ex)
            {
                _isLoadingData = false;
                MessageBox.Show($"Ошибка загрузки данных:\n{ex.Message}\n\n{ex.StackTrace}", "N4.Rudiment.Team",
                    MessageBoxButton.OK, MessageBoxImage.Error);
            }
            _isLoadingData = false;
            ShowProgress("Загрузка завершена", false);
            // Напоминание о несохранённых ручных правках (не теряются при обновлении)
            if (_pending.Count > 0 && !string.IsNullOrEmpty(StatusDetails.Text) && "Загрузка завершена".Equals(StatusDetails.Text))
                StatusDetails.Text += $" | Несохранённых изменений: {_pending.Count} — кнопка «💾 Сохранить изменения»";
        }

        // Объекты каталога + кэши ИСТОЧНИК/СОСТАВ/DESCRIBE + точки входа + очередь.
        // Согласовано/СТАТУС (approvedOut/manualOut) — в ПЕРЕДАННЫЕ локальные контейнеры:
        // фоновый поток не пишет в общие поля-коллекции (защита от concurrent update).
        void LoadDictionary(HashSet<string> approvedOut, Dictionary<string, string> manualOut, Dictionary<string, string> overrideOut)
        {
            _allObj.Clear(); _objIdByName.Clear(); _entryPoints.Clear();
            _sendersCache.Clear(); _usedCache.Clear(); _describeCache.Clear();
            _uses.Clear(); _inherit.Clear(); _parentMap.Clear();
            approvedOut.Clear(); manualOut.Clear();
            _statusList.Clear(); _statusTitles.Clear();

            // -- Объекты --
            using (var cmd = _conn.CreateCommand())
            {
                cmd.CommandText = @"SELECT obj_id, obj_name, obj_kind, obj_type, obj_lib, obj_src,
                                           obj_title, obj_describe, obj_status, obj_priority, obj_db
                                    FROM AS_1892_DescribeAIS_Obj";
                using var rd = cmd.ExecuteReader();
                while (rd.Read())
                {
                    var rec = new ObjRec
                    {
                        Id = Convert.ToInt32(rd.GetValue(0)),
                        Name = GetS(rd, 1),
                        Kind = GetS(rd, 2).ToUpperInvariant() == "SQL" ? "SQL" : "PB",
                        ObjType = GetS(rd, 3),
                        // Замечание 2: для SQL в «Библиотеке» — только имя БД (golden/mis),
                        // тип объекта — только в колонке «Тип». Формат в БД: "db|Type".
                        Lib = GetS(rd, 2).ToUpperInvariant() == "SQL"
                            ? GetS(rd, 4).Split('|')[0]
                            : GetS(rd, 4),
                        Src = GetS(rd, 5),
                        Title = GetS(rd, 6),
                        Describe = GetS(rd, 7),
                        Status = GetS(rd, 8),
                        Priority = Convert.ToInt32(rd.GetValue(9)),
                        Db = GetS(rd, 10),
                    };
                    if (string.IsNullOrEmpty(rec.Name)) continue;
                    _allObj.Add(rec);
                    if (!_objIdByName.ContainsKey(rec.Name)) _objIdByName[rec.Name] = rec.Id;
                    if (rec.Priority == 0) _entryPoints.Add(rec.Name);
                    var sb = new StringBuilder();
                    if (!string.IsNullOrWhiteSpace(rec.Title)) sb.Append("Title: ").Append(rec.Title).Append(" | ");
                    if (!string.IsNullOrWhiteSpace(rec.Describe)) sb.Append(rec.Describe);
                    _describeCache[rec.Name] = CleanDescribe(sb.ToString());
                }
            }

            // -- Связи Lnk: from -> to (использовал), to -> from (источник), pb_inherit -> предок --
            using (var cmd = _conn.CreateCommand())
            {
                cmd.CommandText = @"SELECT lnk_from_obj, lnk_to_obj, lnk_dep FROM AS_1892_DescribeAIS_Lnk";
                using var rd = cmd.ExecuteReader();
                while (rd.Read())
                {
                    var from = GetS(rd, 0); var to = GetS(rd, 1); var dep = GetS(rd, 2);
                    if (string.IsNullOrEmpty(from) || string.IsNullOrEmpty(to)) continue;
                    if (dep == "pb_inherit")
                    {
                        if (!_inherit.ContainsKey(from)) _inherit[from] = to;
                    }
                    else
                    {
                        if (!_uses.TryGetValue(from, out var set)) _uses[from] = set = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                        set.Add(to);
                        if (!_usedBy.TryGetValue(to, out var rev)) _usedBy[to] = rev = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                        rev.Add(from);
                    }
                }
            }

            // -- Queue: реальный родитель по цепочке обработки (SENDER по алгоритму) --
            using (var cmd = _conn.CreateCommand())
            {
                cmd.CommandText = @"SELECT o.obj_name, q.q_parent
                                    FROM AS_1892_DescribeAIS_Queue q
                                    JOIN AS_1892_DescribeAIS_Obj o ON o.obj_id = q.q_obj_id
                                    WHERE o.obj_name IS NOT NULL";
                using var rd = cmd.ExecuteReader();
                while (rd.Read())
                {
                    var name = GetS(rd, 0);
                    var parentKey = GetS(rd, 1);
                    if (string.IsNullOrEmpty(parentKey)) continue;
                    if (parentKey.StartsWith("auto:", StringComparison.OrdinalIgnoreCase) ||
                        parentKey.StartsWith("ENTRY", StringComparison.OrdinalIgnoreCase)) continue;
                    var parentName = parentKey.Split(':')[0];
                    if (string.IsNullOrWhiteSpace(parentName) || parentName.Length < 2) continue;
                    if (name == parentName) continue;
                    if (!_parentMap.ContainsKey(name)) _parentMap[name] = parentName;
                }
            }

            // -- Источник = входящие Lnk + родитель по queue; Состав = исходящие Lnk --
            foreach (var rec in _allObj)
            {
                var srcParts = new List<string>();
                var linksNames = _usedBy.TryGetValue(rec.Name, out var rev) ? rev : null;
                if (linksNames != null) srcParts.AddRange(linksNames);
                if (_parentMap.TryGetValue(rec.Name, out var qp) && (linksNames == null || !linksNames.Contains(qp)))
                    srcParts.Add(qp + " (по цепочке обработки)");

                var srcJoined = srcParts.Where(s => !string.IsNullOrWhiteSpace(s))
                                        .Distinct(StringComparer.OrdinalIgnoreCase).ToList();
                if (srcJoined.Count > 0)
                    _sendersCache[rec.Name] = TrimList(string.Join(", ", srcJoined));
                else if (_entryPoints.Contains(rec.Name))
                    _sendersCache[rec.Name] = "Первоисточник (точка входа AIS)";
                else
                    _sendersCache[rec.Name] = "— (первоисточник не найден)";

                if (_uses.TryGetValue(rec.Name, out var usdSet) && usdSet.Count > 0)
                    _usedCache[rec.Name] = TrimList(string.Join(", ", usdSet));
                else
                    _usedCache[rec.Name] = "";
            }

            // -- ObjManual: Согласовано / СТАТУС / перекрытие статуса --
            // Э9: если колонка om_status_override отсутствует (сервер без миграции), работаем без перекрытия.
            try
            {
                ReadObjManual(@"SELECT om_obj_id, om_approved, om_status, om_status_override FROM AS_1892_DescribeAIS_ObjManual",
                    approvedOut, manualOut, overrideOut);
                _overrideColAvailable = true;
            }
            catch (System.Data.Odbc.OdbcException)
            {
                _overrideColAvailable = false;
                ReadObjManual(@"SELECT om_obj_id, om_approved, om_status FROM AS_1892_DescribeAIS_ObjManual",
                    approvedOut, manualOut, overrideOut);
            }

            // -- StatusList --
            using (var cmd = _conn.CreateCommand())
            {
                cmd.CommandText = @"SELECT sl_code, sl_title FROM AS_1892_DescribeAIS_StatusList WHERE sl_enabled = 1 ORDER BY sl_order";
                using var rd = cmd.ExecuteReader();
                while (rd.Read())
                {
                    var code = GetS(rd, 0);
                    _statusList.Add(code);
                    _statusTitles[code] = GetS(rd, 1);
                }
            }
        }

        // Чтение ObjManual (Согласовано/СТАТУС/перекрытие). Используется и для старой схемы
        // без колонки om_status_override (rd.FieldCount > 3 защищает от отсутствия 4-й колонки).
        void ReadObjManual(string sql, HashSet<string> approvedOut, Dictionary<string, string> manualOut, Dictionary<string, string> overrideOut)
        {
            using var cmd = _conn.CreateCommand();
            cmd.CommandText = sql;
            using var rd = cmd.ExecuteReader();
            while (rd.Read())
            {
                var objId = Convert.ToInt32(rd.GetValue(0));
                var name = _objIdByName.FirstOrDefault(kv => kv.Value == objId).Key;
                if (name == null) continue;
                if (!rd.IsDBNull(1) && Convert.ToInt32(rd.GetValue(1)) == 1) approvedOut.Add(name);
                if (!rd.IsDBNull(2)) manualOut[name] = GetS(rd, 2);
                if (rd.FieldCount > 3 && !rd.IsDBNull(3) && !string.IsNullOrEmpty(GetS(rd, 3)))
                    overrideOut[name] = GetS(rd, 3).Trim();
            }
        }

        static string GetS(OdbcDataReader rd, int i)
        {
            try { return rd.IsDBNull(i) ? "" : Convert.ToString(rd.GetValue(i)) ?? ""; }
            catch { return ""; }
        }

        // Восстановление несохранённых ручных правок после (пере)загрузки данных:
        // LoadDictionary считывает Согласовано/СТАТУС из ObjManual, поэтому накопленные правки
        // (_pending) накладываем поверх прочитанного состояния. Работаем с локальными контейнерами.
        void ApplyPendingToState(HashSet<string> approve, Dictionary<string, string> status, Dictionary<string, string> overrideOut)
        {
            foreach (var pc in _pending.Values)
            {
                if (pc.NewApproved.HasValue)
                { if (pc.NewApproved.Value) approve.Add(pc.Name); else approve.Remove(pc.Name); }
                if (!string.IsNullOrEmpty(pc.NewStatus))
                    status[pc.Name] = pc.NewStatus;
                if (pc.OverrideChanged)
                {
                    if (!string.IsNullOrEmpty(pc.NewOverride)) overrideOut[pc.Name] = pc.NewOverride;
                    else overrideOut.Remove(pc.Name);
                }
            }
        }

        // Э9: ручное перекрытие расчётного статуса (om_status_override) поверх набора
        // «Используются в АИС»/островных. Допустимые значения: «Используется в АИС» / «Не используется».
        static void ApplyOverrideToSets(IReadOnlyDictionary<string, string> over,
            ISet<string> confirmed, ISet<string> island, IDictionary<string, string> reason)
        {
            if (over == null) return;
            foreach (var kv in over)
            {
                var name = kv.Key;
                if (string.IsNullOrEmpty(name)) continue;
                if (string.Equals(kv.Value, "Используется в АИС", StringComparison.OrdinalIgnoreCase))
                {
                    if (confirmed.Add(name))
                        reason[name] = "ручное перекрытие аналитиком";
                    else if (island.Remove(name))
                        reason[name] = "ручное перекрытие аналитиком (расчёт: Островной)";
                }
                else if (string.Equals(kv.Value, "Не используется", StringComparison.OrdinalIgnoreCase))
                {
                    if (confirmed.Remove(name))
                        reason[name] = "ручное перекрытие аналитиком (расчёт: Используется в АИС)";
                    island.Remove(name);
                }
            }
        }

        // Э9: пересчёт статуса одной строки с учётом ручного перекрытия (для живой правки без перезагрузки данных).
        (string status, string rsn) CalcStatusWithOverride(string name)
        {
            if (_overrideStatus.TryGetValue(name, out var ov) && !string.IsNullOrEmpty(ov))
            {
                if (string.Equals(ov, "Используется в АИС", StringComparison.OrdinalIgnoreCase))
                    return (ov, "ручное перекрытие аналитиком");
                return (ov, "ручное перекрытие аналитиком (расчёт снят)");
            }
            var st = _confirmedSet.Contains(name) ? "Используется в АИС"
                : _islandSet.Contains(name) ? "Островной" : "Не используется";
            var rs = _confirmReason.TryGetValue(name, out var rr) ? rr : "";
            return (st, rs);
        }

        void RefreshOverrideDisplay(string name)
        {
            if (!_rowsByName.TryGetValue(name, out var list) || list.Count == 0) return;
            foreach (var r in list)
            {
                var (st, rs) = CalcStatusWithOverride(r.Name);
                r.ConfirmStatus = st;
                r.ConfirmReason = rs;
                r.RaiseTooltipChanged();
            }
        }

        // Используются в АИС = достижимы BFS от первоисточников с замыканием по предкам (PB ООП).
        // Строит ЛОКАЛЬНЫЕ наборы: публикуются в поля на UI-потоке после await (защита от concurrent update).
        (HashSet<string> Confirmed, HashSet<string> Island, Dictionary<string, string> Reason) BuildConfirmedSet()
        {
            var confirmed = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            var island = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            var reason = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
            var allNames = new HashSet<string>(_allObj.Select(o => o.Name), StringComparer.OrdinalIgnoreCase);
            var processed = new HashSet<string>(_allObj.Where(o => o.Status == "processed").Select(o => o.Name), StringComparer.OrdinalIgnoreCase);

            if (processed.Count > 10 && processed.Count < 7000)
            {
                // Строгий режим: доверяем статусу processed + берём реального родителя из queue
                foreach (var n in processed)
                {
                    confirmed.Add(n);
                    reason[n] = _parentMap.TryGetValue(n, out var par) && !string.IsNullOrEmpty(par)
                        ? par
                        : "processed (строгий BFS от первоисточников)";
                }
                foreach (var n in _entryPoints)
                {
                    if (confirmed.Add(n)) reason[n] = "Первоисточник";
                    else if (!reason.ContainsKey(n)) reason[n] = "Первоисточник";
                }
            }
            else
            {
                // Фолбэк: BFS от первоисточников по связям + предки PB
                HashSet<string> AncestorsOf(string name)
                {
                    var res = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                    var cur = name; int g = 0;
                    while (_inherit.TryGetValue(cur, out var par) && !string.IsNullOrEmpty(par) && g++ < 20)
                    {
                        if (!res.Add(par)) break;
                        cur = par;
                    }
                    return res;
                }
                var q = new Queue<string>(_entryPoints.Where(n => allNames.Contains(n)));
                foreach (var e in q) { confirmed.Add(e); reason[e] = "Первоисточник"; }
                foreach (var e in _entryPoints.ToList()) foreach (var a in AncestorsOf(e)) if (confirmed.Add(a)) reason[a] = $"Предок {e}";
                while (q.Count > 0)
                {
                    var cur = q.Dequeue();
                    if (!_uses.TryGetValue(cur, out var tos)) continue;
                    foreach (var nxt in tos)
                    {
                        if (!allNames.Contains(nxt)) continue;
                        if (confirmed.Add(nxt))
                        {
                            reason[nxt] = cur;
                            foreach (var a in AncestorsOf(nxt)) if (confirmed.Add(a)) reason[a] = $"Предок {nxt}";
                            q.Enqueue(nxt);
                        }
                    }
                }
            }

            // Островные: есть Источник (входящие), но не в используемых в АИС
            foreach (var name in allNames)
            {
                var src = _sendersCache.TryGetValue(name, out var s) ? s : "";
                bool hasSource = !string.IsNullOrEmpty(src) && !src.StartsWith("—");
                if (hasSource && !confirmed.Contains(name))
                    island.Add(name);
            }
            return (confirmed, island, reason);
        }

        List<RudimentRow> BuildAllRows(HashSet<string> confirmed, HashSet<string> island, Dictionary<string, string> reason,
            HashSet<string> approve, Dictionary<string, string> manualStatus)
        {
            var rows = new List<RudimentRow>(_allObj.Count);
            foreach (var o in _allObj.OrderBy(x => x.Kind).ThenBy(x => x.ObjType).ThenBy(x => x.Name, StringComparer.OrdinalIgnoreCase))
            {
                string status, reasonText;
                if (confirmed.Contains(o.Name))
                {
                    status = "Используется в АИС";
                    reason.TryGetValue(o.Name, out reasonText);
                    reasonText = string.IsNullOrEmpty(reasonText) ? "достижим от первоисточника" : $"достижим: {reasonText}";
                }
                else if (island.Contains(o.Name))
                {
                    status = "Островной";
                    reasonText = "есть Источник, но НЕ достижим от первоисточников — проверить сканер (островной кластер)";
                }
                else
                {
                    status = "Не используется";
                    reasonText = "нет Источника — кандидат в рудименты";
                }

                var (proxyMark, proxyTarget) = ProxyInfo(o.Db, o.Name);
                rows.Add(new RudimentRow
                {
                    ObjId = o.Id,
                    Name = o.Name,
                    Kind = o.Kind,
                    ObjType = o.ObjType,
                    Lib = o.Lib,
                    Db = o.Db,
                    Src = o.Src,
                    Status = o.Status,
                    Sources = _sendersCache.TryGetValue(o.Name, out var snd) ? snd : "— (первоисточник не найден)",
                    Used = _usedCache.TryGetValue(o.Name, out var usd) ? usd : "",
                    Describe = _describeCache.TryGetValue(o.Name, out var dsc) ? dsc : "",
                    ConfirmStatus = status,
                    ConfirmReason = reasonText,
                    Approved = approve.Contains(o.Name),
                    ManualStatus = manualStatus.TryGetValue(o.Name, out var st) ? st : "",
                    ProxyMark = proxyMark,
                    ProxyTarget = proxyTarget,
                });
            }
            return rows;
        }

        List<VersionedRow> BuildVersionedRows()
        {
            var items = new List<VersionedRow>();
            var pattern = new Regex(@"(_v\d+$|_\d+$|_old$|_copy$|_bak$|_audit$|_original$|_\d{6,8}$|20\d{6}$|_\d{4}_\d{2}_\d{2}$)", RegexOptions.IgnoreCase);
            foreach (var o in _allObj.Where(x => x.Kind == "SQL" && x.ObjType == "Table")
                                     .Where(x => pattern.IsMatch(x.Name))
                                     .OrderBy(x => x.Name, StringComparer.OrdinalIgnoreCase))
            {
                var (original, pat) = FindOriginal(o.Name);
                items.Add(new VersionedRow
                {
                    ObjId = o.Id,
                    Name = o.Name,
                    Kind = o.Kind,
                    ObjType = o.ObjType,
                    Lib = o.Lib,
                    Db = o.Db,
                    Src = o.Src,
                    OriginalName = original ?? "(не найден)",
                    Pattern = pat,
                    Reason = original != null
                        ? $"Обнаружен паттерн версионной копии: {pat} (оригинал: {original})"
                        : "Оригинал по паттернам не найден — необходима ручная проверка",
                    Action = original != null ? "DELETE (дубликат)" : "REVIEW",
                    Sources = _sendersCache.TryGetValue(o.Name, out var snd) ? snd : "",
                    Used = _usedCache.TryGetValue(o.Name, out var usd) ? usd : "",
                    Describe = original != null
                        ? $"Версионная копия таблицы {original} (паттерн {pat})"
                        : "Версионная копия без найденного оригинала — проверить назначение",
                    Selected = original != null,
                });
            }
            return items;
        }

        (string original, string pattern) FindOriginal(string name)
        {
            var patterns = new[]
            {
                @"_v\d+$", @"_\d+$", @"_old$", @"_copy$", @"_bak$", @"_audit$", @"_original$",
                @"_\d{6,8}$", @"20\d{6}$", @"_\d{4}_\d{2}_\d{2}$"
            };
            foreach (var pat in patterns)
            {
                var baseName = Regex.Replace(name, pat, "", RegexOptions.IgnoreCase);
                if (baseName != name && baseName.Length > 2)
                    return (baseName, pat);
            }
            return (null, "unknown");
        }

        string TrimList(string list)
        {
            if (string.IsNullOrWhiteSpace(list)) return "";
            if (list.Length <= 400) return list;
            var items = list.Split(new[] { ", " }, StringSplitOptions.RemoveEmptyEntries);
            var sb = new StringBuilder();
            for (int i = 0; i < items.Length && sb.Length < 400; i++)
            {
                if (sb.Length > 0) sb.Append(", ");
                sb.Append(items[i]);
            }
            sb.Append("…");
            return sb.ToString();
        }

        string CleanDescribe(string text)
        {
            if (string.IsNullOrWhiteSpace(text)) return "";
            var t = Regex.Replace(text, @"\b(?:SYBASE|SUPRT|SUPORT|TASK)[-_]?\d*\b", " ", RegexOptions.IgnoreCase);
            t = Regex.Replace(t, @"\s{2,}", " ");
            return t.Trim();
        }

        // ===================== ИСПОЛЬЗУЮТСЯ В АИС / ВОЗМОЖНО РУДИМЕНТЫ: вложенные вкладки PB/SQL =====================
        void PopulateConfirmedTabs()
        {
            try
            {
                BuildLibTypeTabs(ConfirmedPbLibTabs, ConfirmedPbTypeTabs, ConfirmedAll.Where(r => IsConfFilterMatch(r) && r.Kind == "PB"));
                BuildLibTypeTabs(ConfirmedSqlLibTabs, ConfirmedSqlTypeTabs, ConfirmedAll.Where(r => IsConfFilterMatch(r) && r.Kind == "SQL"), splitSqlByDb: true);
                BuildLibTypeTabs(UnconfirmedPbLibTabs, UnconfirmedPbTypeTabs, UnconfirmedAll.Where(r => IsUnconfFilterMatch(r) && r.Kind == "PB"));
                BuildLibTypeTabs(UnconfirmedSqlLibTabs, UnconfirmedSqlTypeTabs, UnconfirmedAll.Where(r => IsUnconfFilterMatch(r) && r.Kind == "SQL"), splitSqlByDb: true);
                // Замечание 3: подпапки во вкладке «Все объекты» — как в «Возможно рудименты».
                // Э9.1: фильтр «⚙ Фильтр» (Объект/Источник/Состав/...) применяется и к этим подвкладкам.
                BuildLibTypeTabs(AllPbLibTabs, AllPbTypeTabs, AllObjects.Where(r => IsAllFilterMatch(r) && r.Kind == "PB"));
                BuildLibTypeTabs(AllSqlLibTabs, AllSqlTypeTabs, AllObjects.Where(r => IsAllFilterMatch(r) && r.Kind == "SQL"), splitSqlByDb: true);
            }
            catch { }
        }

        void BuildLibTypeTabs(TabControl libTabs, TabControl typeTabs, IEnumerable<RudimentRow> source, bool splitSqlByDb = false)
        {
            libTabs.Items.Clear(); typeTabs.Items.Clear();
            var list = source.ToList();
            var byLib = list.GroupBy(r => string.IsNullOrEmpty(r.Lib) ? "(без библиотеки)" : r.Lib).OrderByDescending(g => g.Count());
            foreach (var g in byLib)
            {
                var typeInfo = g.GroupBy(x => x.ObjType).OrderByDescending(x => x.Count()).Select(x => $"{x.Key}:{x.Count()}");
                var info = $"Объектов: {g.Count()} | Типы: {string.Join(", ", typeInfo.Take(5))}";
                var grid = CreateSimpleGrid(g.ToList());
                var headerTb = new TextBlock { Text = g.Key };
                var panel = new DockPanel();
                var infoTb = new TextBlock { Text = info, Margin = new Thickness(4, 2, 4, 2), FontSize = 10, Foreground = Brushes.Black };
                DockPanel.SetDock(infoTb, Dock.Top);
                panel.Children.Add(infoTb);
                panel.Children.Add(grid);
                libTabs.Items.Add(new TabItem { Header = headerTb, ToolTip = info, Content = panel });
            }
            var byType = list.GroupBy(r => r.ObjType).OrderByDescending(g => g.Count());
            foreach (var g in byType)
            {
                var headerTb = new TextBlock { Text = g.Key };
                var panel = new DockPanel();
                var infoTb = new TextBlock { Text = "", Margin = new Thickness(4, 2, 4, 2), FontSize = 10, Foreground = Brushes.Black };
                DockPanel.SetDock(infoTb, Dock.Top);
                panel.Children.Add(infoTb);
                if (splitSqlByDb)
                {
                    // Э9: внутри типа — разделение по БД (golden/mis)
                    var byDb = g.GroupBy(x => string.IsNullOrEmpty(x.Db) ? "(без БД)" : x.Db)
                                .OrderBy(x => x.Key, StringComparer.OrdinalIgnoreCase)
                                .ThenByDescending(x => x.Count()).ToList();
                    infoTb.Text = $"Объектов: {g.Count()} | БД: {string.Join(", ", byDb.Select(x => x.Key))}";
                    var inner = new TabControl { Margin = new Thickness(0, 4, 0, 0) };
                    foreach (var dbg in byDb)
                    {
                        var dbLibInfo = dbg.GroupBy(x => string.IsNullOrEmpty(x.Lib) ? "(без)" : x.Lib)
                            .OrderByDescending(x => x.Count()).Select(x => $"{x.Key}:{x.Count()}");
                        var dbInfo = $"БД {dbg.Key} | Объектов: {dbg.Count()} | Библиотеки: {string.Join(", ", dbLibInfo.Take(5))}";
                        var dbPanel = new DockPanel();
                        var dbInfoTb = new TextBlock { Text = dbInfo, Margin = new Thickness(4, 2, 4, 2), FontSize = 10, Foreground = Brushes.Black };
                        DockPanel.SetDock(dbInfoTb, Dock.Top);
                        dbPanel.Children.Add(dbInfoTb);
                        dbPanel.Children.Add(CreateSimpleGrid(dbg.ToList()));
                        inner.Items.Add(new TabItem { Header = new TextBlock { Text = dbg.Key }, ToolTip = dbInfo, Content = dbPanel });
                    }
                    panel.Children.Add(inner);
                }
                else
                {
                    var libInfo = g.GroupBy(x => string.IsNullOrEmpty(x.Lib) ? "(без)" : x.Lib).OrderByDescending(x => x.Count()).Select(x => $"{x.Key}:{x.Count()}");
                    infoTb.Text = $"Объектов: {g.Count()} | Библиотеки: {string.Join(", ", libInfo.Take(5))}";
                    panel.Children.Add(CreateSimpleGrid(g.ToList()));
                }
                typeTabs.Items.Add(new TabItem { Header = headerTb, ToolTip = infoTb.Text, Content = panel });
            }
        }

        DataGrid CreateSimpleGrid(List<RudimentRow> rows)
        {
            var dg = new DataGrid
            {
                AutoGenerateColumns = false, IsReadOnly = false,
                HeadersVisibility = DataGridHeadersVisibility.All, RowHeaderWidth = 24,
                SelectionUnit = DataGridSelectionUnit.CellOrRowHeader,
                GridLinesVisibility = DataGridGridLinesVisibility.Horizontal
            };
            dg.MouseDoubleClick += Grid_DoubleClick;
            dg.PreviewMouseRightButtonDown += Grid_RightButtonDown;
            dg.Columns.Add(new DataGridCheckBoxColumn { Header = "Согласовано", Binding = new Binding("Approved") { Mode = BindingMode.TwoWay, UpdateSourceTrigger = UpdateSourceTrigger.PropertyChanged }, Width = 95 });
            dg.Columns.Add(new DataGridTextColumn { Header = "Объект", Binding = new Binding("Name"), Width = 170 });
            dg.Columns.Add(new DataGridTextColumn { Header = "Библиотека", Binding = new Binding("Lib"), Width = 120 });
            dg.Columns.Add(new DataGridTextColumn { Header = "БД", Binding = new Binding("Db"), Width = 60 });
            dg.Columns.Add(new DataGridTextColumn { Header = "Тип", Binding = new Binding("ObjType"), Width = 90 });
            dg.Columns.Add(new DataGridTextColumn { Header = "PROXY", Binding = new Binding("ProxyMark"), Width = 60 });
            dg.Columns.Add(new DataGridTextColumn { Header = "КУДА СМОТРИТ", Binding = new Binding("ProxyTarget"), Width = 220 });
            dg.Columns.Add(new DataGridTextColumn { Header = "Статус", Binding = new Binding("ConfirmStatus"), Width = 110 });
            dg.Columns.Add(new DataGridTextColumn { Header = "СТАТУС", Binding = new Binding("ManualStatus"), Width = 90 });
            dg.Columns.Add(new DataGridTextColumn { Header = "Источник", Binding = new Binding("Sources"), Width = 220 });
            dg.Columns.Add(new DataGridTextColumn { Header = "Состав", Binding = new Binding("Used"), Width = 220 });
            dg.Columns.Add(new DataGridTextColumn { Header = "DESCRIBE", Binding = new Binding("Describe"), Width = 250 });
            LockTextColumns(dg);
            dg.ItemsSource = rows;
            // Тултипы строк отключены (замечание 1)
            SetColumnHeadTips(dg);

            var cm = new ContextMenu();
            cm.Items.Add(MakeMenuItem("📋 Копировать выделенные строки", (s2, e2) => DoCopyRows(dg)));
            cm.Items.Add(MakeMenuItem("📋 Копировать выделенные поля", (s2, e2) => DoCopyCells(dg)));
            cm.Items.Add(new Separator());
            cm.Items.Add(MakeMenuItem("📋 Копировать имя", (s2, e2) => DoCopyName(dg)));
            cm.Items.Add(new Separator());
            cm.Items.Add(MakeMenuItem("✅ Согласовано: установить выделенным", (s2, e2) => DoApproveRows(dg, true)));
            cm.Items.Add(MakeMenuItem("❎ Согласовано: снять выделенным", (s2, e2) => DoApproveRows(dg, false)));
            cm.Items.Add(new Separator());
            cm.Items.Add(MakeMenuItem("✏ Редактировать объект… (СТАТУС/DESCRIBE/Согласовано)", (s2, e2) => EditObjectForGrid(dg)));
            dg.ContextMenu = cm;
            AppendStatusMenus(dg);
            return dg;
        }

        static MenuItem MakeMenuItem(string header, RoutedEventHandler click)
        {
            var mi = new MenuItem { Header = header };
            mi.Click += click;
            return mi;
        }

        // СТАТУС: контекстное подменю (ручной статус из StatusList) для грида
        void AppendStatusMenus(DataGrid dg)
        {
            if (dg == null || _statusList.Count == 0) return;
            // Замечание 8: подменю ручного СТАТУСа — пункты «код — название», результат виден в колонке «СТАТУС»
            var root = new MenuItem { Header = "🏷 СТАТУС (ручной): установить выделенным" };
            foreach (var code in _statusList)
            {
                var title = _statusTitles.TryGetValue(code, out var t) && !string.IsNullOrEmpty(t) ? t : code;
                var mi = new MenuItem
                {
                    Header = $"{code} — {title}",
                    ToolTip = $"Установить ручной СТАТУС «{title}» выделенным объектам (колонка «СТАТУС», запись в ObjManual + журнал)"
                };
                var c = code;
                mi.Click += (s, e) => SetStatusForGrid(dg, c);
                root.Items.Add(mi);
            }
            dg.ContextMenu.Items.Add(new Separator());
            dg.ContextMenu.Items.Add(root);
        }

        void SetStatusForGrid(DataGrid dg, string statusCode)
        {
            var sel = new HashSet<object>(dg.SelectedCells.Select(c => c.Item));
            foreach (var it in dg.SelectedItems) sel.Add(it);
            if (sel.Count == 0 && dg.SelectedItem != null) sel.Add(dg.SelectedItem);
            if (sel.Count == 0) { StatusDetails.Text = "Нет выделенных строк. Выделите строки (клик по заголовку строки слева, несколько — Shift/Ctrl), затем ПКМ."; return; }
            var rows = dg.Items.Cast<object>().Where(sel.Contains).OfType<RudimentRow>().ToList();
            if (rows.Count == 0) { StatusDetails.Text = "В выделении нет строк с объектами"; return; }
            int changed = 0, same = 0;
            foreach (var r in rows)
            {
                var cur = _manualStatus.TryGetValue(r.Name, out var st) ? st : "";
                if (string.Equals(cur, statusCode, StringComparison.OrdinalIgnoreCase)) { same++; continue; }
                SetManualStatus(r, statusCode);
                changed++;
            }
            var title = _statusTitles.TryGetValue(statusCode, out var tt) && !string.IsNullOrEmpty(tt) ? statusCode + " (" + tt + ")" : statusCode;
            StatusDetails.Text = $"СТАТУС '{title}' установлен: {changed} из {rows.Count} (уже был: {same}). См. колонку «СТАТУС».";
        }

        // ===================== РЕДАКТИРОВАНИЕ ОБЪЕКТА (замечание 4) =====================
        // ПКМ → «Редактировать объект…» или кнопка «Редактировать» в окне цепочки:
        // СТАТУС + Согласовано → очередь _pending (кнопка «Сохранить изменения»),
        // DESCRIBE → сразу в AS_1892_DescribeAIS_Obj.
        void EditObject_Click(object sender, RoutedEventArgs e)
        {
            if (sender is not MenuItem mi || mi.Tag is not string tag) return;
            EditObjectForGrid(GridFromTag(tag));
        }

        void EditObjectForGrid(DataGrid dg)
        {
            if (dg == null) return;
            var sel = new HashSet<object>(dg.SelectedCells.Select(c => c.Item));
            foreach (var it in dg.SelectedItems) sel.Add(it);
            if (sel.Count == 0 && dg.SelectedItem != null) sel.Add(dg.SelectedItem);
            var rows = dg.Items.Cast<object>().Where(sel.Contains).OfType<RudimentRow>().ToList();
            if (rows.Count == 0) { StatusDetails.Text = "Нет выделенной строки. Выделите строку (клик по заголовку строки слева), затем ПКМ → «Редактировать объект…»."; return; }
            if (rows.Count > 1) StatusDetails.Text = $"Выделено строк: {rows.Count} — редактируется первый ({rows[0].Name}).";
            OpenEditFor(rows[0].Name);
        }

        void OpenEditFor(string name)
        {
            if (string.IsNullOrEmpty(name)) return;
            if (!_objIdByName.TryGetValue(name, out var objId)) { StatusDetails.Text = $"Нет obj_id для {name}"; return; }
            bool approved = _approvedSet.Contains(name);
            string status = _manualStatus.TryGetValue(name, out var st) ? st : "";
            string describe = _describeCache.TryGetValue(name, out var d) ? d : "";
            var statuses = _statusList.Select(c => (c, _statusTitles.TryGetValue(c, out var t) ? t : "")).ToList();
            // Расчётный статус из главного окна (колонка «Статус») — показываем в ДО_РЕД для ясности.
            string confirmStatus = "";
            if (_rowsByName.TryGetValue(name, out var rl) && rl.Count > 0)
                confirmStatus = rl[0].ConfirmStatus;
            if (string.IsNullOrEmpty(confirmStatus))
                confirmStatus = _confirmedSet.Contains(name) ? "Используется в АИС"
                    : _islandSet.Contains(name) ? "Островной" : "Не используется";
            // PROXY (AS-1892): признак + куда смотрит (ProxyCatalog), источник — БД объекта.
            string objDb = "";
            if (_rowsByName.TryGetValue(name, out var dbl) && dbl.Count > 0) objDb = dbl[0].Db;
            if (string.IsNullOrEmpty(objDb))
                objDb = _allObj.FirstOrDefault(x => string.Equals(x.Name, name, StringComparison.OrdinalIgnoreCase))?.Db ?? "";
            var (isProxy, proxyTarget) = ProxyInfo(objDb, name);
            string statusOverride = _overrideStatus.TryGetValue(name, out var ov) ? ov : "";
            var win = new EditObjectWindow(name, approved, status, describe, statuses, confirmStatus, isProxy, proxyTarget, statusOverride);
            win.Owner = this;
            if (win.ShowDialog() != true) return;
            ApplyObjectEdit(objId, name, win.ResultApproved, win.ResultStatus, win.ResultDescribe, win.ResultOverride);
        }

        void ApplyObjectEdit(int objId, string name, bool approved, string statusCode, string describe, string overrideVal)
        {
            _rowsByName.TryGetValue(name, out var list);
            // Согласовано — через строки (SyncApproved разнесёт по всем копиям + очередь _pending)
            if (list != null && list.Count > 0)
            {
                if (list[0].Approved != approved) list[0].Approved = approved;
            }
            else
            {
                if (approved) _approvedSet.Add(name); else _approvedSet.Remove(name);
                if (!_suppressSave) MarkApprovedDirty(name, approved);
            }
            // СТАТУС — в очередь _pending
            var oldStatus = _manualStatus.TryGetValue(name, out var o) ? o : "";
            if (!string.Equals(oldStatus, statusCode ?? "", StringComparison.OrdinalIgnoreCase))
            {
                if (!_suppressSave) MarkStatusDirty(name, objId, statusCode ?? "", oldStatus);
                _manualStatus[name] = statusCode ?? "";
                if (list != null) foreach (var r in list) { r.ManualStatus = statusCode ?? ""; r.RaiseTooltipChanged(); }
            }
            // Э9: перекрытие расчётного статуса (om_status_override) — в очередь _pending + живое обновление строк
            // (только если колонка доступна в БД; при старой схеме перекрытие игнорируется).
            if (_overrideColAvailable)
            {
                var oldOverride = _overrideStatus.TryGetValue(name, out var ov2) ? ov2 : "";
                var newOverride = overrideVal ?? "";
                if (!string.Equals(oldOverride, newOverride, StringComparison.OrdinalIgnoreCase))
                {
                    if (!_suppressSave) MarkOverrideDirty(name, objId, newOverride, oldOverride);
                    if (string.IsNullOrEmpty(newOverride)) _overrideStatus.Remove(name);
                    else _overrideStatus[name] = newOverride;
                    RefreshOverrideDisplay(name);
                }
            }
            // DESCRIBE — сразу в каталог Obj
            var oldDesc = _describeCache.TryGetValue(name, out var od) ? od : "";
            if (!string.Equals(oldDesc, describe ?? ""))
            {
                try
                {
                    UpdateObjDescribe(objId, describe ?? "");
                    _describeCache[name] = describe ?? "";
                    if (list != null) foreach (var r in list) { r.Describe = describe ?? ""; r.RaiseTooltipChanged(); }
                }
                catch (Exception ex) { StatusDetails.Text = $"Ошибка записи DESCRIBE: {ex.Message}"; return; }
            }
            _allView?.Refresh(); _confView?.Refresh(); _unconfView?.Refresh();
            UpdateVisibleCounts();
            UpdateSelectedCounts();
            StatusDetails.Text = $"Объект {name} обновлён (Согласовано/СТАТУС — не сохранено, кнопка «💾 Сохранить изменения»; DESCRIBE записан в каталог сразу).";
        }

        void UpdateObjDescribe(int objId, string describe)
        {
            using var cmd = _conn.CreateCommand();
            cmd.CommandText = "UPDATE AS_1892_DescribeAIS_Obj SET obj_describe = ? WHERE obj_id = ?";
            cmd.Parameters.Add("?", OdbcType.Text).Value = (object)describe ?? DBNull.Value;
            cmd.Parameters.Add("?", OdbcType.Int).Value = objId;
            cmd.ExecuteNonQuery();
        }

        // ===================== Согласовано (ObjManual + ChangeLog) =====================
        void RegisterRow(RudimentRow row)
        {
            if (row == null || string.IsNullOrEmpty(row.Name)) return;
            if (!_rowsByName.TryGetValue(row.Name, out var list))
                _rowsByName[row.Name] = list = new List<RudimentRow>();
            if (list.Contains(row)) return;
            list.Add(row);
            row.PropertyChanged -= Row_ApprovedChanged;
            row.PropertyChanged += Row_ApprovedChanged;
            if (_approvedSet.Contains(row.Name) && !row.Approved)
                row.Approved = true;
        }

        void Row_ApprovedChanged(object sender, PropertyChangedEventArgs e)
        {
            if (e.PropertyName != nameof(RudimentRow.Approved)) return;
            if (sender is RudimentRow row) SyncApproved(row);
        }

        void SyncApproved(RudimentRow source)
        {
            if (_approvedSyncing) return;
            _approvedSyncing = true;
            try
            {
                if (!_suppressSave) MarkApprovedDirty(source.Name, source.Approved);
                if (source.Approved) _approvedSet.Add(source.Name); else _approvedSet.Remove(source.Name);
                if (_rowsByName.TryGetValue(source.Name, out var list))
                    foreach (var other in list)
                        if (!ReferenceEquals(other, source))
                            other.Approved = source.Approved;
                if (!_suppressSave)
                    StatusDetails.Text = source.Approved
                        ? $"Согласовано: {source.Name} (не сохранено — кнопка «Сохранить изменения»)"
                        : $"Согласовано снято: {source.Name} (не сохранено — кнопка «Сохранить изменения»)";
                Dispatcher.BeginInvoke(new Action(() =>
                {
                    _allView?.Refresh(); _confView?.Refresh(); _unconfView?.Refresh();
                    UpdateVisibleCounts();
                }));
            }
            catch (Exception ex)
            {
                StatusDetails.Text = $"Ошибка сохранения Согласовано: {ex.Message}";
            }
            finally { _approvedSyncing = false; }
        }

        void DoApproveRows(DataGrid dg, bool value)
        {
            if (dg == null) return;
            // Что считать выделенным (замечание 9): ячейки + строки + текущий элемент.
            // Выделять: клик по заголовку строки (серая колонка слева), несколько — Shift/Ctrl.
            var sel = new HashSet<object>(dg.SelectedCells.Select(c => c.Item));
            foreach (var it in dg.SelectedItems) sel.Add(it);
            if (sel.Count == 0 && dg.SelectedItem != null) sel.Add(dg.SelectedItem);
            if (sel.Count == 0) { StatusDetails.Text = "Нет выделенных строк. Выделите строки (клик по заголовку строки слева, несколько — Shift/Ctrl), затем ПКМ."; return; }
            var rows = dg.Items.Cast<object>().Where(sel.Contains).OfType<RudimentRow>().ToList();
            if (rows.Count == 0) { StatusDetails.Text = "В выделении нет строк с колонкой Согласовано"; return; }

            // Выявление противоречия: Согласовано (рудимент) для объектов, используемых в АИС
            if (value)
            {
                var used = rows.Where(r => _confirmedSet.Contains(r.Name)).ToList();
                if (used.Count > 0)
                {
                    var preview = string.Join(", ", used.Take(10).Select(r => r.Name));
                    if (used.Count > 10) preview += ", …";
                    var rr = MessageBox.Show(
                        $"{used.Count} из выделенных объектов используются в АИС, но будут согласованы как рудименты:\n{preview}\n\n" +
                        "Подтверждаете согласование? (Возможно, это ошибка алгоритма обработки связей или ошибка пользователя.)",
                        "N4.Rudiment.Team", MessageBoxButton.YesNo, MessageBoxImage.Warning);
                    if (rr != MessageBoxResult.Yes) { StatusDetails.Text = "Согласование отменено (объекты используются в АИС)"; return; }
                }
            }

            int changed = 0, same = 0;
            foreach (var r in rows)
            {
                if (r.Approved == value) { same++; continue; }
                r.Approved = value;
                changed++;
            }
            StatusDetails.Text = value
                ? $"Согласовано установлено: {changed} из {rows.Count} выделенных (уже было: {same})"
                : $"Согласовано снято: {changed} из {rows.Count} выделенных (уже было: {same})";
        }

        // Отложенная запись Согласовано: копим в _pending, в БД — по кнопке «Сохранить изменения»/при закрытии
        void MarkApprovedDirty(string name, bool approved)
        {
            if (!_objIdByName.TryGetValue(name, out var objId)) return;
            if (!_pending.TryGetValue(objId, out var pc))
            {
                pc = new PendingChange
                {
                    ObjId = objId,
                    Name = name,
                    OldApproved = _approvedSet.Contains(name),
                    OldStatus = _manualStatus.TryGetValue(name, out var st) ? st : ""
                };
                _pending[objId] = pc;
            }
            pc.NewApproved = approved;
        }

        void SetManualStatus(RudimentRow row, string statusCode)
        {
            var objId = row.ObjId > 0 ? row.ObjId : (_objIdByName.TryGetValue(row.Name, out var id) ? id : -1);
            if (objId <= 0) { StatusDetails.Text = $"Нет obj_id для {row.Name}"; return; }

            var oldVal = _manualStatus.TryGetValue(row.Name, out var old) ? old : "";

            if (!_suppressSave) MarkStatusDirty(row.Name, objId, statusCode, oldVal);
            _manualStatus[row.Name] = statusCode;
            row.ManualStatus = statusCode;
            row.RaiseTooltipChanged();
            StatusDetails.Text = $"СТАТУС '{statusCode}' изменён: {row.Name} (не сохранено — кнопка «Сохранить изменения»)";
        }

        void MarkStatusDirty(string name, int objId, string statusCode, string oldVal)
        {
            if (!_pending.TryGetValue(objId, out var pc))
            {
                pc = new PendingChange
                {
                    ObjId = objId,
                    Name = name,
                    OldApproved = _approvedSet.Contains(name),
                    OldStatus = oldVal
                };
                _pending[objId] = pc;
            }
            pc.NewStatus = statusCode;
        }

        // Э9: ручное перекрытие расчётного статуса (om_status_override) — в очередь _pending.
        void MarkOverrideDirty(string name, int objId, string overrideVal, string oldVal)
        {
            if (!_pending.TryGetValue(objId, out var pc))
            {
                pc = new PendingChange
                {
                    ObjId = objId,
                    Name = name,
                    OldApproved = _approvedSet.Contains(name),
                    OldStatus = _manualStatus.TryGetValue(name, out var st) ? st : "",
                    OldOverride = oldVal
                };
                _pending[objId] = pc;
            }
            if (string.IsNullOrEmpty(pc.OldOverride)) pc.OldOverride = oldVal;
            pc.NewOverride = overrideVal ?? "";
        }

        // Кнопка «Сохранить изменения»: записать накопленные ручные изменения в ObjManual + ChangeLog
        void BtnSave_Click(object sender, RoutedEventArgs e)
        {
            SavePending();
        }

        void SavePending()
        {
            if (_pending.Count == 0)
            {
                StatusDetails.Text = "Нет несохранённых изменений";
                return;
            }
            var list = _pending.Values.ToList();

            // Предупреждение: объекты, которые используются в АИС, но помечаются как Согласовано (рудимент)
            var usedApproved = list.Where(pc => pc.NewApproved == true && _confirmedSet.Contains(pc.Name)).Select(pc => pc.Name).ToList();
            if (usedApproved.Count > 0)
            {
                var preview = string.Join(", ", usedApproved.Take(10));
                if (usedApproved.Count > 10) preview += ", …";
                var r = MessageBox.Show(
                    $"Следующие объекты используются в АИС, но будут согласованы как рудименты ({usedApproved.Count}):\n{preview}\n\n" +
                    "Возможно, это ошибка алгоритма обработки связей или ошибка пользователя.\n\nПродолжить сохранение?",
                    "N4.Rudiment.Team", MessageBoxButton.YesNo, MessageBoxImage.Warning);
                if (r != MessageBoxResult.Yes) { StatusDetails.Text = "Сохранение отменено (выявлены противоречия Согласовано/Используется в АИС)"; return; }
            }

            foreach (var pc in list)
            {
                if (!_objIdByName.TryGetValue(pc.Name, out var objId)) continue;
                // Итоговые значения берём из накопленного изменения (устойчиво к перезагрузке данных),
                // fallback на текущее состояние — если поле не менялось.
                bool curApproved = pc.NewApproved.HasValue ? pc.NewApproved.Value : _approvedSet.Contains(pc.Name);
                string curStatus = !string.IsNullOrEmpty(pc.NewStatus)
                    ? pc.NewStatus
                    : (_manualStatus.TryGetValue(pc.Name, out var st) ? st : "");
                string curOverride = pc.OverrideChanged
                    ? pc.NewOverride
                    : (_overrideStatus.TryGetValue(pc.Name, out var ov) ? ov : "");
                string note;
                if (pc.ApprovedChanged && pc.StatusChanged && pc.OverrideChanged) note = "Ручная обработка участником";
                else if (pc.OverrideChanged) note = string.IsNullOrEmpty(curOverride)
                    ? "Перекрытие статуса снято участником (по расчёту)"
                    : $"Перекрытие расчётного статуса: {curOverride}";
                else if (pc.ApprovedChanged && pc.StatusChanged) note = "Ручная обработка участником";
                else if (pc.ApprovedChanged) note = "Согласовано установлено участником";
                else note = "СТАТУС установлен участником";

                UpsertObjManual(objId, curApproved ? 1 : 0,
                    string.IsNullOrEmpty(curStatus) ? null : curStatus,
                    string.IsNullOrEmpty(curOverride) ? null : curOverride, note);

                if (pc.ApprovedChanged)
                    InsertChangeLog(objId, pc.Name, "approved",
                        pc.OldApproved.HasValue ? (pc.OldApproved.Value ? "1" : "0") : null,
                        (pc.OldApproved.HasValue || !string.IsNullOrEmpty(pc.OldStatus)) ? 0 : 1,
                        curApproved ? "1" : "0", 0,
                        curApproved ? "set" : "clear",
                        curApproved ? "Согласовано = Да" : "Согласовано = Нет");

                if (pc.StatusChanged && !string.IsNullOrEmpty(pc.NewStatus))
                    InsertChangeLog(objId, pc.Name, "status",
                        string.IsNullOrEmpty(pc.OldStatus) ? null : pc.OldStatus,
                        string.IsNullOrEmpty(pc.OldStatus) ? 1 : 0,
                        pc.NewStatus, 0,
                        "status", $"СТАТУС = {pc.NewStatus}");

                if (pc.OverrideChanged && _overrideColAvailable)
                    InsertChangeLog(objId, pc.Name, "status_override",
                        string.IsNullOrEmpty(pc.OldOverride) ? null : pc.OldOverride,
                        string.IsNullOrEmpty(pc.OldOverride) ? 1 : 0,
                        string.IsNullOrEmpty(curOverride) ? null : curOverride,
                        string.IsNullOrEmpty(curOverride) ? 1 : 0,
                        string.IsNullOrEmpty(curOverride) ? "clear" : "set",
                        string.IsNullOrEmpty(curOverride)
                            ? "Перекрытие статуса снято (по расчёту)"
                            : $"Перекрытие расчётного статуса = {curOverride}");
            }
            _pending.Clear();
            StatusDetails.Text = $"Сохранено изменений: {list.Count}";
        }

        // Перед закрытием окна: спросить о несохранённых ручных изменениях
        bool ConfirmSavePendingOnExit()
        {
            if (_pending.Count == 0) return true;
            var r = MessageBox.Show(
                $"Есть несохранённые изменения ручной обработки: {_pending.Count}.\n\n" +
                "Сохранить их в базу перед закрытием?",
                "N4.Rudiment.Team", MessageBoxButton.YesNoCancel, MessageBoxImage.Question);
            if (r == MessageBoxResult.Yes)
            {
                try { SavePending(); return true; }
                catch (Exception ex)
                {
                    MessageBox.Show($"Не удалось сохранить изменения:\n{ex.Message}",
                        "N4.Rudiment.Team", MessageBoxButton.OK, MessageBoxImage.Error);
                    return false;
                }
            }
            return r == MessageBoxResult.No; // Cancel -> не закрывать окно
        }

        void UpsertObjManual(int objId, int? approved, string status, string statusOverride, string note)
        {
            // Э9: при старой схеме БД (нет om_status_override) записываем без этой колонки.
            var hasOvr = _overrideColAvailable;
            using (var upd = _conn.CreateCommand())
            {
                upd.CommandText = hasOvr
                    ? @"UPDATE AS_1892_DescribeAIS_ObjManual
                                    SET om_approved = ?, om_status = ?, om_status_override = ?, om_by = ?, om_at = getdate(), om_note = ?
                                    WHERE om_obj_id = ?"
                    : @"UPDATE AS_1892_DescribeAIS_ObjManual
                                    SET om_approved = ?, om_status = ?, om_by = ?, om_at = getdate(), om_note = ?
                                    WHERE om_obj_id = ?";
                upd.Parameters.Add("?", OdbcType.Int).Value = (object)approved ?? DBNull.Value;
                upd.Parameters.Add("?", OdbcType.VarChar, 16).Value = (object)status ?? DBNull.Value;
                if (hasOvr) upd.Parameters.Add("?", OdbcType.VarChar, 30).Value = (object)statusOverride ?? DBNull.Value;
                upd.Parameters.Add("?", OdbcType.VarChar, 32).Value = _userName;
                upd.Parameters.Add("?", OdbcType.VarChar, 255).Value = (object)note ?? DBNull.Value;
                upd.Parameters.Add("?", OdbcType.Int).Value = objId;
                if (upd.ExecuteNonQuery() > 0) return;
            }
            using var ins = _conn.CreateCommand();
            ins.CommandText = hasOvr
                ? @"INSERT INTO AS_1892_DescribeAIS_ObjManual (om_obj_id, om_approved, om_status, om_status_override, om_by, om_at, om_note)
                                VALUES (?, ?, ?, ?, ?, getdate(), ?)"
                : @"INSERT INTO AS_1892_DescribeAIS_ObjManual (om_obj_id, om_approved, om_status, om_by, om_at, om_note)
                                VALUES (?, ?, ?, ?, getdate(), ?)";
            ins.Parameters.Add("?", OdbcType.Int).Value = objId;
            ins.Parameters.Add("?", OdbcType.Int).Value = (object)approved ?? DBNull.Value;
            ins.Parameters.Add("?", OdbcType.VarChar, 16).Value = (object)status ?? DBNull.Value;
            if (hasOvr) ins.Parameters.Add("?", OdbcType.VarChar, 30).Value = (object)statusOverride ?? DBNull.Value;
            ins.Parameters.Add("?", OdbcType.VarChar, 32).Value = _userName;
            ins.Parameters.Add("?", OdbcType.VarChar, 255).Value = (object)note ?? DBNull.Value;
            ins.ExecuteNonQuery();
        }

        void InsertChangeLog(int objId, string objName, string field,
                             string oldVal, int oldIsNull, string newVal, int newIsNull,
                             string action, string comment)
        {
            using var cmd = _conn.CreateCommand();
            cmd.CommandText = @"INSERT INTO AS_1892_DescribeAIS_ChangeLog
                (cl_at, cl_user, cl_host, cl_table, cl_obj_id, cl_obj_name, cl_field, cl_row_key,
                 cl_old, cl_old_is_null, cl_new, cl_new_is_null, cl_action, cl_comment)
                VALUES (getdate(), ?, ?, 'ObjManual', ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
            cmd.Parameters.Add("?", OdbcType.VarChar, 32).Value = _userName;
            cmd.Parameters.Add("?", OdbcType.VarChar, 64).Value = _hostName;
            cmd.Parameters.Add("?", OdbcType.Int).Value = objId;
            cmd.Parameters.Add("?", OdbcType.VarChar, 64).Value = objName;
            cmd.Parameters.Add("?", OdbcType.VarChar, 32).Value = field;
            cmd.Parameters.Add("?", OdbcType.VarChar, 128).Value = objName;
            cmd.Parameters.Add("?", OdbcType.VarChar, 255).Value = (object)oldVal ?? DBNull.Value;
            cmd.Parameters.Add("?", OdbcType.Int).Value = oldIsNull;
            cmd.Parameters.Add("?", OdbcType.VarChar, 255).Value = (object)newVal ?? DBNull.Value;
            cmd.Parameters.Add("?", OdbcType.Int).Value = newIsNull;
            cmd.Parameters.Add("?", OdbcType.VarChar, 12).Value = action;
            cmd.Parameters.Add("?", OdbcType.VarChar, 255).Value = (object)comment ?? DBNull.Value;
            cmd.ExecuteNonQuery();
        }

        // ===================== VIEWS / ФИЛЬТРЫ / ПОИСК =====================
        void SetupViews()
        {
            _allView = CollectionViewSource.GetDefaultView(AllGrid.ItemsSource);
            _confView = CollectionViewSource.GetDefaultView(ConfirmedGrid.ItemsSource);
            _unconfView = CollectionViewSource.GetDefaultView(UnconfirmedGrid.ItemsSource);
            _verView = CollectionViewSource.GetDefaultView(VerGrid.ItemsSource);
            LockTextColumns(AllGrid);
            LockTextColumns(ConfirmedGrid);
            LockTextColumns(UnconfirmedGrid);
            LockTextColumns(VerGrid);
        }

        static void LockTextColumns(DataGrid dg)
        {
            if (dg == null) return;
            foreach (var c in dg.Columns)
                if (c is DataGridTextColumn) c.IsReadOnly = true;
        }

        string GetSearchFieldTag(ComboBox cb) => (cb.SelectedItem as ComboBoxItem)?.Tag?.ToString() ?? "All";

        bool MatchesField(RudimentRow r, string q, string field)
        {
            if (field == "All") return r.Name.ToLower().Contains(q) || (r.ObjType?.ToLower().Contains(q) ?? false) || (r.Sources?.ToLower().Contains(q) ?? false) || (r.Used?.ToLower().Contains(q) ?? false) || (r.Describe?.ToLower().Contains(q) ?? false);
            if (field == "Name") return r.Name.ToLower().Contains(q);
            if (field == "Sources") return (r.Sources?.ToLower().Contains(q) ?? false);
            if (field == "Used") return (r.Used?.ToLower().Contains(q) ?? false);
            if (field == "Describe") return (r.Describe?.ToLower().Contains(q) ?? false);
            if (field == "Lib") return (r.Lib?.ToLower().Contains(q) ?? false);
            if (field == "ObjType") return (r.ObjType?.ToLower().Contains(q) ?? false);
            if (field == "Approved")
            {
                var s = q.Trim();
                bool want;
                if (s == "0" || s == "no" || s == "false" || s == "нет" || s == "n" || s == "-" || s == "не") want = false;
                else if (s == "1" || s == "yes" || s == "true" || s == "да" || s == "y" || s == "+" || s == "согласовано" || s == "утверждено") want = true;
                else want = !(s.Contains("нет") || s.Contains("не"));
                return r.Approved == want;
            }
            return false;
        }

        void ApplyAllFilter()
        {
            if (_allView == null || AllFilterBox == null || AllFilterField == null) return;
            _allView.Filter = o => o is RudimentRow r && IsAllFilterMatch(r);
            RebuildAllSubTabs();
            UpdateVisibleCounts();
        }

        // Э9.1: предикат фильтра «Все объекты» (Объект/Источник/Состав/Библиотека/Тип/Согласовано + Вид + Только со связями).
        bool IsAllFilterMatch(RudimentRow r)
        {
            if (r == null) return false;
            var f = AllFilterBox?.Text?.ToLower() ?? "";
            var field = GetSearchFieldTag(AllFilterField);
            if (!string.IsNullOrEmpty(f) && !MatchesField(r, f, field)) return false;
            var k = (AllKindFilter.SelectedItem as ComboBoxItem)?.Tag?.ToString() ?? "all";
            if (k != "all" && r.Kind != k) return false;
            if (AllOnlyWithLinks?.IsChecked == true && string.IsNullOrEmpty(r.Sources) && string.IsNullOrEmpty(r.Used)) return false;
            return true;
        }

        // Э12: предикаты фильтров «Используются в АИС» / «Возможно рудименты» —
        // те же поля, что у их «⚙ Фильтр», только без Вид/«Только со связями»
        // (у этих вкладок таких контролов нет).
        bool IsConfFilterMatch(RudimentRow r)
        {
            if (r == null) return false;
            var f = ConfFilterBox?.Text?.Trim().ToLower() ?? "";
            if (f.Length == 0) return true;
            return MatchesField(r, f, GetSearchFieldTag(ConfFilterField));
        }

        bool IsUnconfFilterMatch(RudimentRow r)
        {
            if (r == null) return false;
            var f = UnconfFilterBox?.Text?.Trim().ToLower() ?? "";
            if (f.Length == 0) return true;
            return MatchesField(r, f, GetSearchFieldTag(UnconfFilterField));
        }

        // Э12: перестройка подвкладок «По библиотекам / По типам» вкладок
        // «Используются в АИС» и «Возможно рудименты» по их «⚙ Фильтр».
        // Эта ошибка: фильтр применялся только к гриду «Всё», подвкладки
        // оставались полными (в отличие от «Все объекты», где RebuildAllSubTabs был).
        void RebuildConfSubTabs()
        {
            try
            {
                if (ConfirmedPbLibTabs == null || ConfirmedSqlLibTabs == null) return;
                BuildLibTypeTabs(ConfirmedPbLibTabs, ConfirmedPbTypeTabs,
                    ConfirmedAll.Where(r => IsConfFilterMatch(r) && r.Kind == "PB"));
                BuildLibTypeTabs(ConfirmedSqlLibTabs, ConfirmedSqlTypeTabs,
                    ConfirmedAll.Where(r => IsConfFilterMatch(r) && r.Kind == "SQL"), splitSqlByDb: true);
            }
            catch { }
        }

        void RebuildUnconfSubTabs()
        {
            try
            {
                if (UnconfirmedPbLibTabs == null || UnconfirmedSqlLibTabs == null) return;
                BuildLibTypeTabs(UnconfirmedPbLibTabs, UnconfirmedPbTypeTabs,
                    UnconfirmedAll.Where(r => IsUnconfFilterMatch(r) && r.Kind == "PB"));
                BuildLibTypeTabs(UnconfirmedSqlLibTabs, UnconfirmedSqlTypeTabs,
                    UnconfirmedAll.Where(r => IsUnconfFilterMatch(r) && r.Kind == "SQL"), splitSqlByDb: true);
            }
            catch { }
        }

        // Э9.1: перестроить подвкладки «Все объекты» (PB/SQL → По библиотекам / По типам) по фильтру.
        // Раньше фильтр применялся только к гриду «Всё», подвкладки показывали все объекты без фильтра.
        void RebuildAllSubTabs()
        {
            try
            {
                if (AllObjects == null || AllPbLibTabs == null || AllSqlLibTabs == null) return;
                BuildLibTypeTabs(AllPbLibTabs, AllPbTypeTabs, AllObjects.Where(r => IsAllFilterMatch(r) && r.Kind == "PB"));
                BuildLibTypeTabs(AllSqlLibTabs, AllSqlTypeTabs, AllObjects.Where(r => IsAllFilterMatch(r) && r.Kind == "SQL"), splitSqlByDb: true);
            }
            catch { }
        }
        void AllFilterClear_Click(object sender, RoutedEventArgs e) { AllFilterBox.Text = ""; AllFilterField.SelectedIndex = 0; }
        void AllKindFilter_SelectionChanged(object sender, SelectionChangedEventArgs e) => ApplyAllFilter();
        void AllFilter_Changed(object sender, RoutedEventArgs e) => ApplyAllFilter();
        void AllFilterField_Changed(object sender, SelectionChangedEventArgs e) { if (AllFilterField == null) return; ApplyAllFilter(); }

        void ApplyConfFilter()
        {
            if (_confView == null || ConfFilterBox == null || ConfFilterField == null) return;
            _confView.Filter = o => o is RudimentRow r && IsConfFilterMatch(r);
            RebuildConfSubTabs(); // Э12: подвкладки «По библиотекам / По типам» тоже по фильтру
            UpdateVisibleCounts();
        }
        void ConfFilterClear_Click(object sender, RoutedEventArgs e) { if (ConfFilterBox != null) ConfFilterBox.Text = ""; if (ConfFilterField != null) ConfFilterField.SelectedIndex = 0; }
        void ConfFilter_Changed(object sender, RoutedEventArgs e) => ApplyConfFilter();
        void ConfFilterField_Changed(object sender, SelectionChangedEventArgs e) { if (ConfFilterField == null) return; ApplyConfFilter(); }

        void ApplyUnconfFilter()
        {
            if (_unconfView == null || UnconfFilterBox == null || UnconfFilterField == null) return;
            _unconfView.Filter = o => o is RudimentRow r && IsUnconfFilterMatch(r);
            RebuildUnconfSubTabs(); // Э12: подвкладки «По библиотекам / По типам» тоже по фильтру
            UpdateVisibleCounts();
        }
        void UnconfFilterClear_Click(object sender, RoutedEventArgs e) { if (UnconfFilterBox != null) UnconfFilterBox.Text = ""; if (UnconfFilterField != null) UnconfFilterField.SelectedIndex = 0; }
        void UnconfFilter_Changed(object sender, RoutedEventArgs e) => ApplyUnconfFilter();
        void UnconfFilterField_Changed(object sender, SelectionChangedEventArgs e) { if (UnconfFilterField == null) return; ApplyUnconfFilter(); }

        void ApplyVerFilter()
        {
            if (_verView == null) return;
            _verView.Filter = o =>
            {
                if (o is not VersionedRow r) return false;
                var f = VerSearchBox.Text?.ToLower() ?? "";
                return string.IsNullOrEmpty(f) || r.Name.ToLower().Contains(f) || (r.OriginalName?.ToLower().Contains(f) ?? false);
            };
            UpdateVisibleCounts();
        }
        void VerSearchBox_TextChanged(object sender, TextChangedEventArgs e) { ApplyVerFilter(); BuildVerSearch(VerSearchBox.Text); }

        void BuildAllSearch(string query)
        {
            _allSearchMatches.Clear();
            if (string.IsNullOrWhiteSpace(query)) return;
            var q = query.ToLower();
            var field = GetSearchFieldTag(AllSearchField);
            foreach (var item in _allView) if (item is RudimentRow r && MatchesField(r, q, field)) _allSearchMatches.Add(r);
            _allSearchIndex = -1;
            UpdateSearchStatus(AllSearchStatus, _allSearchMatches.Cast<object>().ToList(), _allSearchIndex);
        }
        void AllSearchBox_TextChanged(object sender, TextChangedEventArgs e) { if (AllSearchBox == null || _allView == null) return; BuildAllSearch(AllSearchBox.Text); }
        void AllSearchField_Changed(object sender, SelectionChangedEventArgs e) { if (AllSearchBox == null || AllSearchField == null || _allView == null) return; BuildAllSearch(AllSearchBox.Text); }

        void BuildConfSearch(string q)
        {
            if (_confView == null || ConfSearchField == null) return;
            _confSearchMatches.Clear();
            if (string.IsNullOrWhiteSpace(q)) return;
            var qq = q.ToLower(); var field = GetSearchFieldTag(ConfSearchField);
            foreach (var it in _confView) if (it is RudimentRow r && MatchesField(r, qq, field)) _confSearchMatches.Add(r);
            _confSearchIndex = -1;
            UpdateSearchStatus(ConfSearchStatus, _confSearchMatches.Cast<object>().ToList(), _confSearchIndex);
        }
        void ConfSearchBox_TextChanged(object sender, TextChangedEventArgs e) { if (ConfSearchBox == null || _confView == null) return; BuildConfSearch(ConfSearchBox.Text); }
        void ConfSearchField_Changed(object sender, SelectionChangedEventArgs e) { if (ConfSearchBox == null || ConfSearchField == null || _confView == null) return; BuildConfSearch(ConfSearchBox.Text); }

        void BuildUnconfSearch(string q)
        {
            if (_unconfView == null || UnconfSearchField == null) return;
            _unconfSearchMatches.Clear();
            if (string.IsNullOrWhiteSpace(q)) return;
            var qq = q.ToLower(); var field = GetSearchFieldTag(UnconfSearchField);
            foreach (var it in _unconfView) if (it is RudimentRow r && MatchesField(r, qq, field)) _unconfSearchMatches.Add(r);
            _unconfSearchIndex = -1;
            UpdateSearchStatus(UnconfSearchStatus, _unconfSearchMatches.Cast<object>().ToList(), _unconfSearchIndex);
        }
        void UnconfSearchBox_TextChanged(object sender, TextChangedEventArgs e) { if (UnconfSearchBox == null || _unconfView == null) return; BuildUnconfSearch(UnconfSearchBox.Text); }
        void UnconfSearchField_Changed(object sender, SelectionChangedEventArgs e) { if (UnconfSearchBox == null || UnconfSearchField == null || _unconfView == null) return; BuildUnconfSearch(UnconfSearchBox.Text); }

        void BuildVerSearch(string query)
        {
            _verSearchMatches.Clear();
            if (string.IsNullOrWhiteSpace(query)) return;
            var q = query.ToLower();
            foreach (var item in _verView) if (item is VersionedRow v && (v.Name.ToLower().Contains(q) || (v.OriginalName?.ToLower().Contains(q) ?? false))) _verSearchMatches.Add(v);
            _verSearchIndex = -1;
            UpdateSearchStatus(VerSearchStatus, _verSearchMatches.Cast<object>().ToList(), _verSearchIndex);
        }

        void UpdateSearchStatus(TextBlock statusBlock, List<object> matches, int index)
        {
            if (statusBlock == null) return;
            statusBlock.Text = matches.Count == 0 ? "Совпадений: 0" : $"Совпадение {index + 1} из {matches.Count}";
        }

        void AllSearchNext_Click(object sender, RoutedEventArgs e) => NavigateNext(_allSearchMatches, _allView, AllGrid, ref _allSearchIndex, AllSearchStatus);
        void AllSearchPrev_Click(object sender, RoutedEventArgs e) => NavigatePrev(_allSearchMatches, _allView, AllGrid, ref _allSearchIndex, AllSearchStatus);
        void ConfSearchNext_Click(object sender, RoutedEventArgs e) => NavigateNext(_confSearchMatches, _confView, ConfirmedGrid, ref _confSearchIndex, ConfSearchStatus);
        void ConfSearchPrev_Click(object sender, RoutedEventArgs e) => NavigatePrev(_confSearchMatches, _confView, ConfirmedGrid, ref _confSearchIndex, ConfSearchStatus);
        void UnconfSearchNext_Click(object sender, RoutedEventArgs e) => NavigateNext(_unconfSearchMatches, _unconfView, UnconfirmedGrid, ref _unconfSearchIndex, UnconfSearchStatus);
        void UnconfSearchPrev_Click(object sender, RoutedEventArgs e) => NavigatePrev(_unconfSearchMatches, _unconfView, UnconfirmedGrid, ref _unconfSearchIndex, UnconfSearchStatus);
        void VerSearchNext_Click(object sender, RoutedEventArgs e) => NavigateNext(_verSearchMatches, _verView, VerGrid, ref _verSearchIndex, VerSearchStatus);
        void VerSearchPrev_Click(object sender, RoutedEventArgs e) => NavigatePrev(_verSearchMatches, _verView, VerGrid, ref _verSearchIndex, VerSearchStatus);

        void NavigateNext<T>(List<T> matches, ICollectionView view, DataGrid grid, ref int index, TextBlock status) where T : class
        {
            if (matches.Count == 0) return;
            index = (index + 1) % matches.Count;
            var item = matches[index];
            view.MoveCurrentTo(item);
            if (grid.SelectedItem != item) grid.SelectedItem = item;
            grid.ScrollIntoView(item);
            UpdateSearchStatus(status, matches.Cast<object>().ToList(), index);
        }
        void NavigatePrev<T>(List<T> matches, ICollectionView view, DataGrid grid, ref int index, TextBlock status) where T : class
        {
            if (matches.Count == 0) return;
            index = (index - 1 + matches.Count) % matches.Count;
            var item = matches[index];
            view.MoveCurrentTo(item);
            if (grid.SelectedItem != item) grid.SelectedItem = item;
            grid.ScrollIntoView(item);
            UpdateSearchStatus(status, matches.Cast<object>().ToList(), index);
        }

        void UpdateVisibleCounts()
        {
            Dispatcher.Invoke(() =>
            {
                if (AllVisibleCount != null) AllVisibleCount.Text = $"Отображено: {_allView?.Cast<object>().Count() ?? 0}";
                if (ConfirmedVisibleCount != null) ConfirmedVisibleCount.Text = $"Отображено: {_confView?.Cast<object>().Count() ?? 0}";
                if (UnconfirmedVisibleCount != null) UnconfirmedVisibleCount.Text = $"Отображено: {_unconfView?.Cast<object>().Count() ?? 0}";
                if (VerVisibleCount != null) VerVisibleCount.Text = $"Отображено: {_verView?.Cast<object>().Count() ?? 0}";
            });
        }

        // ===================== КОПИРОВАНИЕ / ЦЕПОЧКИ =====================
        // ПКМ не сбрасывает выделение (замечание 9): клик по невыделенной строке —
        // выделить только её; клик по уже выделенной — оставить мультивыделение как есть.
        void Grid_RightButtonDown(object sender, MouseButtonEventArgs e)
        {
            if (sender is not DataGrid dg) return;
            try
            {
                DependencyObject dep = e.OriginalSource as DependencyObject;
                DataGridRow hitRow = null;
                while (dep != null)
                {
                    if (dep is DataGridRow r) { hitRow = r; break; }
                    dep = VisualTreeHelper.GetParent(dep);
                }
                if (hitRow == null) return;
                var item = hitRow.Item;
                if (item == null) return;
                if (dg.SelectedItems.Contains(item)) return; // уже в выделении — не трогаем
                dg.SelectedItems.Clear();
                dg.SelectedItems.Add(item);
                dg.SelectedItem = item;
                dg.CurrentCell = new DataGridCellInfo(item, dg.Columns[0]);
            }
            catch { }
        }

        void Grid_DoubleClick(object sender, MouseButtonEventArgs e)
        {            if (sender is not DataGrid dg) return;
            object item = null;
            var dep = e.OriginalSource as DependencyObject;
            while (dep != null && item == null)
            {
                if (dep is DataGridRow row) item = row.Item;
                dep = VisualTreeHelper.GetParent(dep);
            }
            if (item == null) item = dg.SelectedItem;
            if (item == null) { StatusDetails.Text = "Двойной клик по строке — цепочка от первоисточника"; return; }
            ShowChainFor(item);
        }

        void ShowChainFor(object item)
        {
            var name = GetStringProp(item, "Name");
            if (string.IsNullOrEmpty(name)) return;
            var status = GetStringProp(item, "ConfirmStatus");
            if (string.IsNullOrEmpty(status)) status = _confirmedSet.Contains(name) ? "Используется в АИС" : "Возможно рудимент";
            var reason = GetStringProp(item, "ConfirmReason") ?? "";
            var sources = GetStringProp(item, "Sources") ?? "";
            var used = GetStringProp(item, "Used") ?? "";
            var chain = BuildChain(name);
            var win = new ChainWindow(name, chain, status, reason, sources, used, _confirmedSet,
                                      LoadIncoming(name), LoadComposition(name), ShowChainByName, OpenEditFor);
            win.Owner = this;
            // Замечание 30.09.2026: окно цепочки открывается НЕмодально (Show вместо ShowDialog),
            // чтобы из него можно было открывать ДО_ЦЕП для других объектов (вкладки
            // «Источник»/«Состав»: двойной клик по строке — цепочка для указанного объекта).
            win.Show();
        }

        void ShowChainByName(string name)
        {
            if (string.IsNullOrEmpty(name)) return;
            var status = _confirmedSet.Contains(name) ? "Используется в АИС" : "Возможно рудимент";
            var reason = _confirmReason.TryGetValue(name, out var rr) ? rr : "";
            var chain = BuildChain(name);
            var win = new ChainWindow(name, chain, status, reason, "", "", _confirmedSet,
                                      LoadIncoming(name), LoadComposition(name), ShowChainByName, OpenEditFor);
            win.Owner = this;
            // Немодально (замечание 30.09.2026): новое ДО_ЦЕП открывается поверх текущего,
            // не требуя его закрытия.
            win.Show();
        }

        List<string> BuildChain(string target)
        {
            var chain = new List<string>();
            if (_confirmedSet.Contains(target))
            {
                var cur = target;
                int guard = 0;
                while (!string.IsNullOrEmpty(cur) && guard++ < 100)
                {
                    chain.Insert(0, cur);
                    if (_confirmReason.TryGetValue(cur, out var parent) && !string.IsNullOrEmpty(parent)
                        && !parent.Contains("Первоисточник") && parent != "processed (строгий BFS от первоисточников)")
                    {
                        var p = parent;
                        if (p.StartsWith("Предок ")) p = p.Substring(7).Split(' ')[0];
                        if (p.Contains("(")) p = p.Split(' ')[0];
                        if (p == cur) break;
                        cur = p;
                    }
                    else break;
                }
            }
            else
            {
                var cur2 = target;
                int guard2 = 0;
                var visited2 = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                while (!string.IsNullOrEmpty(cur2) && guard2++ < 100 && visited2.Add(cur2))
                {
                    chain.Insert(0, cur2);
                    var src2 = _sendersCache.TryGetValue(cur2, out var s2) ? s2 : "";
                    if (string.IsNullOrEmpty(src2) || src2.StartsWith("—")) break;
                    var first = src2.Split(new[] { ", " }, StringSplitOptions.RemoveEmptyEntries)[0].Split(' ')[0].Trim();
                    if (string.IsNullOrEmpty(first) || visited2.Contains(first)) break;
                    cur2 = first;
                }
                if (chain.Count == 0) chain.Add(target);
            }
            return chain;
        }

        List<SourcesWindow.SourceItem> LoadIncoming(string name)
        {
            var list = new List<SourcesWindow.SourceItem>();
            if (string.IsNullOrEmpty(name)) return list;
            try
            {
                using var cmd = _conn.CreateCommand();
                cmd.CommandText = "SELECT lnk_from_obj, lnk_from_kind, lnk_dep, lnk_ctx FROM AS_1892_DescribeAIS_Lnk WHERE lnk_to_obj = ?";
                cmd.Parameters.Add("?", OdbcType.VarChar, 64).Value = name;
                using var rd = cmd.ExecuteReader();
                var seen = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                while (rd.Read())
                {
                    var from = GetS(rd, 0);
                    var kind = GetS(rd, 1);
                    var dep = GetS(rd, 2);
                    var ctx = GetS(rd, 3);
                    if (string.IsNullOrEmpty(from)) continue;
                    if (!seen.Add(kind + "|" + from)) continue;
                    var conn = dep;
                    if (!string.IsNullOrEmpty(ctx))
                    {
                        var c = ctx.Length > 60 ? ctx.Substring(0, 60) + "…" : ctx;
                        conn = string.IsNullOrEmpty(conn) ? c : conn + " — " + c;
                    }
                    list.Add(new SourcesWindow.SourceItem { Name = from, Kind = kind, Connection = conn });
                }
            }
            catch { }
            list.Sort((a, b) =>
            {
                var k = string.Compare(a.Kind ?? "", b.Kind ?? "", StringComparison.OrdinalIgnoreCase);
                return k != 0 ? k : string.Compare(a.Name ?? "", b.Name ?? "", StringComparison.OrdinalIgnoreCase);
            });
            return list;
        }

        List<SourcesWindow.SourceItem> LoadComposition(string name)
        {
            var list = new List<SourcesWindow.SourceItem>();
            if (string.IsNullOrEmpty(name)) return list;
            try
            {
                // «СОСТАВ» объекта: кого он вызывает (исходящие связи) — из чего состоит.
                using var cmd = _conn.CreateCommand();
                cmd.CommandText = "SELECT lnk_to_obj, lnk_to_kind, lnk_dep, lnk_ctx FROM AS_1892_DescribeAIS_Lnk WHERE lnk_from_obj = ?";
                cmd.Parameters.Add("?", OdbcType.VarChar, 64).Value = name;
                using var rd = cmd.ExecuteReader();
                var seen = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                while (rd.Read())
                {
                    var to = GetS(rd, 0);
                    var kind = GetS(rd, 1);
                    var dep = GetS(rd, 2);
                    var ctx = GetS(rd, 3);
                    if (string.IsNullOrEmpty(to)) continue;
                    if (!seen.Add(kind + "|" + to)) continue;
                    var conn = dep;
                    if (!string.IsNullOrEmpty(ctx))
                    {
                        var c = ctx.Length > 60 ? ctx.Substring(0, 60) + "…" : ctx;
                        conn = string.IsNullOrEmpty(conn) ? c : conn + " — " + c;
                    }
                    list.Add(new SourcesWindow.SourceItem { Name = to, Kind = kind, Connection = conn });
                }
            }
            catch { }
            list.Sort((a, b) =>
            {
                var k = string.Compare(a.Kind ?? "", b.Kind ?? "", StringComparison.OrdinalIgnoreCase);
                return k != 0 ? k : string.Compare(a.Name ?? "", b.Name ?? "", StringComparison.OrdinalIgnoreCase);
            });
            return list;
        }

        static string GetStringProp(object o, string prop)
        {
            // Возвращает СТРОКУ (не null), даже если свойство отсутствует или значение == null.
            // Это критично для MatchesExport: string.Equals(null, "SQL") == false →
            // строка ошибочно отбрасывалась. ExportFormats.cs Prop() так и делает (line 150).
            if (o == null) return "";
            try
            {
                var v = o.GetType().GetProperty(prop)?.GetValue(o);
                if (v == null) return "";
                return v.ToString() ?? "";
            }
            catch { return ""; }
        }

        DataGrid GridFromTag(string tag)
        {
            switch (tag)
            {
                case "ConfirmedGrid": return ConfirmedGrid;
                case "UnconfirmedGrid": return UnconfirmedGrid;
                case "VerGrid": return VerGrid;
                default: return AllGrid;
            }
        }

        void CopyRows_Click(object sender, RoutedEventArgs e)
            => DoCopyRows(GridFromTag((sender as MenuItem)?.Tag?.ToString()));
        void CopyCells_Click(object sender, RoutedEventArgs e)
            => DoCopyCells(GridFromTag((sender as MenuItem)?.Tag?.ToString()));
        void CopyName_Click(object sender, RoutedEventArgs e)
            => DoCopyName(GridFromTag((sender as MenuItem)?.Tag?.ToString()));
        void ApproveSet_Click(object sender, RoutedEventArgs e)
            => DoApproveRows(GridFromTag((sender as MenuItem)?.Tag?.ToString()), true);
        void ApproveClear_Click(object sender, RoutedEventArgs e)
            => DoApproveRows(GridFromTag((sender as MenuItem)?.Tag?.ToString()), false);

        void DoCopyRows(DataGrid dg)
        {
            if (dg == null) return;
            var sel = new HashSet<object>(dg.SelectedCells.Select(c => c.Item));
            foreach (var it in dg.SelectedItems) sel.Add(it);
            if (sel.Count == 0 && dg.SelectedItem != null) sel.Add(dg.SelectedItem);
            if (sel.Count == 0) { StatusDetails.Text = "Нет выделенных строк. Выделите строки (клик по заголовку строки слева, несколько — Shift/Ctrl)."; return; }
            var ordered = dg.Items.Cast<object>().Where(sel.Contains).ToList();
            var sb = new StringBuilder();
            foreach (var row in ordered)
                sb.AppendLine(string.Join("\t", dg.Columns.OrderBy(c => c.DisplayIndex).Select(c => GetCellText(row, c))));
            CopyToClipboard(sb.ToString(), $"Скопировано строк: {ordered.Count}");
        }

        void DoCopyCells(DataGrid dg)
        {
            if (dg == null) return;
            var cells = dg.SelectedCells;
            if (cells.Count == 0) { StatusDetails.Text = "Нет выделенных полей"; return; }
            var byRow = new Dictionary<object, List<DataGridColumn>>();
            foreach (var c in cells)
            {
                if (!byRow.TryGetValue(c.Item, out var list)) byRow[c.Item] = list = new List<DataGridColumn>();
                if (!list.Contains(c.Column)) list.Add(c.Column);
            }
            var sb = new StringBuilder();
            foreach (var row in dg.Items.Cast<object>().Where(byRow.ContainsKey))
                sb.AppendLine(string.Join("\t", byRow[row].OrderBy(c => c.DisplayIndex).Select(c => GetCellText(row, c))));
            CopyToClipboard(sb.ToString(), $"Скопировано полей: {cells.Count} ({byRow.Count} стр.)");
        }

        void DoCopyName(DataGrid dg)
        {
            var name = dg?.SelectedItem != null ? GetStringProp(dg.SelectedItem, "Name")
                       : dg?.SelectedCells.Count > 0 ? GetStringProp(dg.SelectedCells[0].Item, "Name") : null;
            if (!string.IsNullOrEmpty(name)) CopyToClipboard(name, $"Скопировано: {name}");
            else StatusDetails.Text = "Нет выделенной строки";
        }

        static string GetCellText(object item, DataGridColumn col)
        {
            if (item == null || col == null) return "";
            try
            {
                var path = (col.ClipboardContentBinding as Binding)?.Path?.Path;
                if (!string.IsNullOrEmpty(path))
                {
                    var p = item.GetType().GetProperty(path);
                    if (p != null)
                    {
                        var v = p.GetValue(item);
                        if (v is bool b) return b ? "1" : "0";
                        return v?.ToString() ?? "";
                    }
                }
            }
            catch { }
            return "";
        }

        void CopyToClipboard(string text, string message)
        {
            for (int i = 0; i < 3; i++)
            {
                try { Clipboard.SetText(text ?? ""); StatusDetails.Text = message; return; }
                catch { System.Threading.Thread.Sleep(60); }
            }
            StatusDetails.Text = "Ошибка копирования: буфер обмена занят";
        }

        // ===================== ПРОГРЕСС / СТАТИСТИКА =====================
        void ShowProgress(string message, bool indeterminate)
        {
            Dispatcher.Invoke(() =>
            {
                ProgressBar.Visibility = indeterminate ? Visibility.Visible : Visibility.Collapsed;
                ProgressBar.IsIndeterminate = indeterminate;
                if (!string.IsNullOrEmpty(message)) StatusDetails.Text = message;
            });
        }

        // Замечание 3: количество всех объектов + в скобках количество выделенных
        void Grid_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            try { UpdateSelectedCounts(); } catch { }
        }

        void UpdateSelectedCounts()
        {
            // Вызывается из UI-потока (UpdateStats уже внутри Dispatcher; SelectionChanged — тоже UI)
            AllCount.Text = $"Всего: {AllObjects.Count} (выделено: {AllGrid?.SelectedItems.Count ?? 0})";
            ConfirmedCount.Text = $"{ConfirmedAll.Count} (PB:{ConfirmedAll.Count(r => r.Kind == "PB")} SQL:{ConfirmedAll.Count(r => r.Kind == "SQL")}) (выделено: {ConfirmedGrid?.SelectedItems.Count ?? 0})";
            UnconfirmedCount.Text = $"{UnconfirmedAll.Count} (PB:{UnconfirmedAll.Count(r => r.Kind == "PB")} SQL:{UnconfirmedAll.Count(r => r.Kind == "SQL")}) (выделено: {UnconfirmedGrid?.SelectedItems.Count ?? 0})";
        }

        void UpdateStats()
        {
            Dispatcher.Invoke(() =>
            {
                UpdateSelectedCounts();
                IslandCount.Text = $"{_islandSet.Count}";
                VerCount.Text = $"Версий: {VersionedTables.Count}";
                int ap = AllObjects.Count(r => r.Approved);
                StatsText.Text = $"Согласовано: {ap} из {AllObjects.Count} | Используются в АИС: {_confirmedSet.Count} | Островных: {_islandSet.Count}";
                // Противоречие: Согласовано (рудимент) + используется в АИС
                int conflicts = AllObjects.Count(r => r.Approved && _confirmedSet.Contains(r.Name));
                if (conflicts > 0)
                {
                    ConflictText.Text = $"⚠ Согласовано + Используется в АИС: {conflicts}";
                    ConflictText.Visibility = Visibility.Visible;
                }
                else
                {
                    ConflictText.Text = "";
                    ConflictText.Visibility = Visibility.Collapsed;
                }
                UpdateVisibleCounts();
            });
        }

        void UpdateLinkStats()
        {
            Dispatcher.Invoke(() =>
            {
                var withLinks = AllObjects.Count(r => !string.IsNullOrEmpty(r.Sources) && !r.Sources.StartsWith("—"));
                LinkStatsText.Text = $"Всего объектов: {AllObjects.Count} | С Источником: {withLinks}";
            });
        }

        // ===================== ДЕЙСТВИЯ: ОБНОВИТЬ ДАННЫЕ / ОБНОВИТЬ ПО =====================
        // Кнопка «Обновить данные» (замечание 2 раунда Team): заново читает каталог из galaxy.golden.
        // Не переподключается и не перебрасывает пользователя с текущей вкладки.
        async void Refresh_Click(object sender, RoutedEventArgs e)
        {
            if (_conn == null)
            {
                MessageBox.Show("Нет подключения к БД. Проверьте параметры на вкладке «Параметры».",
                    "Обновить данные", MessageBoxButton.OK, MessageBoxImage.Information);
                ShowParamsTab();
                return;
            }
            try
            {
                StatusDetails.Text = "Обновление данных...";
                await LoadData();
            }
            catch (Exception ex)
            {
                StatusDetails.Text = $"Ошибка обновления: {ex.Message}";
                MessageBox.Show($"Ошибка обновления данных:\n{ex.Message}", "N4.Rudiment.Team",
                    MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        // Сетевая папка с дистрибутивом Team (единый источник обновлений).
        // Может быть переопределена параметром ShareDir в секции [UPDATE] файла param.ini.
        const string TeamShareDirDefault = @"\\servdev\Software\AI\AS-1892";

        static string TeamShareDir
        {
            get
            {
                try
                {
                    var fromIni = VersionInfo.ShareDirOf(ParamStore.Load());
                    return string.IsNullOrWhiteSpace(fromIni) ? TeamShareDirDefault : fromIni.Trim();
                }
                catch { return TeamShareDirDefault; }
            }
        }

        // ===================== СЕРВИС «ОБНОВИТЬ ПО» =====================
        // Логика: проверка версии в сетевой папке → сохранение места работы в param.ini →
        // запуск обновлятора (отдельный процесс из %TEMP%\AisUpdater) → закрытие текущей программы.
        // Обновлятор копирует файлы (param.ini НЕ заменяется — меняется только дата обновления),
        // запускает обновлённую версию и передаёт ей фокус. Место работы восстанавливает
        // сама программа при открытии — из секций WORKPLACE* файла param.ini.
        async void BtnUpdateSoft_Click(object sender, RoutedEventArgs e)
        {
            try
            {
                string localDir = AppContext.BaseDirectory;
                string mainExe = Path.GetFileName(Environment.ProcessPath ?? "") ?? "N4.Rudiment.Team.exe";

                // 1. Программа не должна запускаться из сетевого диска
                if (IsNetworkPath(localDir) || IsNetworkPath(Environment.CurrentDirectory))
                {
                    MessageBox.Show(
                        "Программа запущена из сетевого диска — обновление невозможно.\n\n" +
                        "Скопируйте папку программы на локальный диск (например C:\\AIS\\Tools\\N4.Rudiment.Team) " +
                        "и запускайте обновление оттуда.",
                        "Обновить ПО", MessageBoxButton.OK, MessageBoxImage.Warning);
                    return;
                }

                // 2. Сетевая папка с ПО доступна?
                string shareDir = TeamShareDir;
                string shareExe = Path.Combine(shareDir, mainExe);
                if (!Directory.Exists(shareDir) || !File.Exists(shareExe))
                {
                    MessageBox.Show(
                        $"Сетевая папка с обновлением недоступна:\n{shareDir}\n\n" +
                        "Проверьте доступ к серверу и повторите позже.",
                        "Обновить ПО", MessageBoxButton.OK, MessageBoxImage.Warning);
                    return;
                }

                // 3. Есть ли НОВОЕ ПО (сравнение контрольной суммы exe)
                string localExe = Path.Combine(localDir, mainExe);
                string shareStamp = File.GetLastWriteTime(shareExe).ToString("dd.MM.yyyy HH:mm");
                bool sameVersion = File.Exists(localExe) && Sha256Of(localExe) == Sha256Of(shareExe);
                if (sameVersion)
                {
                    var r = MessageBox.Show(
                        $"Установлена последняя версия ПО (сборка от {shareStamp}).\n\n" +
                        "Сетевая версия идентична локальной — обновление не требуется.\n" +
                        "Продолжить принудительное обновление?",
                        "Обновить ПО", MessageBoxButton.YesNo, MessageBoxImage.Question);
                    if (r != MessageBoxResult.Yes) return;
                }
                else
                {
                    var r = MessageBox.Show(
                        $"В сетевой папке найдена новая версия ПО (сборка от {shareStamp}).\n\nОбновить сейчас?",
                        "Обновить ПО", MessageBoxButton.YesNo, MessageBoxImage.Question);
                    if (r != MessageBoxResult.Yes) return;
                }

                // 4. Несохранённая ручная работа (Согласовано/СТАТУС)
                if (_pending.Count > 0)
                {
                    var r = MessageBox.Show(
                        $"Есть несохранённые изменения ручной обработки: {_pending.Count}.\n\n" +
                        "Сохранить их в базу перед обновлением?",
                        "Обновить ПО", MessageBoxButton.YesNoCancel, MessageBoxImage.Question);
                    if (r == MessageBoxResult.Yes)
                    {
                        try { SavePending(); }
                        catch (Exception ex)
                        {
                            MessageBox.Show($"Не удалось сохранить изменения:\n{ex.Message}",
                                "Обновить ПО", MessageBoxButton.OK, MessageBoxImage.Error);
                            return;
                        }
                    }
                    else if (r == MessageBoxResult.Cancel) return;
                    else
                    {
                        var r2 = MessageBox.Show(
                            "Внимание: несохранённые изменения (Согласовано/СТАТУС) будут потеряны " +
                            "после перезапуска программы.\n\nПродолжить обновление?",
                            "Обновить ПО", MessageBoxButton.YesNo, MessageBoxImage.Warning);
                        if (r2 != MessageBoxResult.Yes) return;
                    }
                }

                // 5. Готовим обновлятор во временной папке (копия exe — чтобы можно было
                //    обновить файлы в папке программы, пока работает окно прогресса)
                string tempDir = Path.Combine(Path.GetTempPath(), "AisUpdater");
                Directory.CreateDirectory(tempDir);
                string updaterExe = Path.Combine(tempDir, mainExe);
                try
                {
                    // Копируем текущий exe в temp, если там ещё нет такой же версии
                    if (!File.Exists(updaterExe) || Sha256Of(updaterExe) != Sha256Of(localExe))
                    {
                        try { File.Delete(updaterExe); } catch { }
                        await Task.Run(() => File.Copy(localExe, updaterExe, true));
                    }
                }
                catch (Exception ex)
                {
                    MessageBox.Show($"Не удалось подготовить обновлятор:\n{ex.Message}",
                        "Обновить ПО", MessageBoxButton.OK, MessageBoxImage.Error);
                    return;
                }

                // 6. Задание обновлятору + запуск + закрытие текущей программы.
                //    Место работы уже записано в param.ini (пунктом 5 и при закрытии окна),
                //    обновлятор param.ini не заменяет — только меняет в нём дату обновления.
                SaveWorkplaceToParamIni();
                var task = new TaskInfo
                {
                    MainPid = Environment.ProcessId,
                    LocalDir = localDir,
                    ShareDir = shareDir,
                    MainExe = mainExe,
                    TempDir = tempDir,
                    ShareStamp = shareStamp,
                    ShareSha = Sha256Of(shareExe),
                    Force = sameVersion, // пользователь настоял при совпадении версий
                };
                string taskFile = Path.Combine(tempDir, $"task_{Environment.ProcessId}.json");
                File.WriteAllText(taskFile, JsonSerializer.Serialize(task));

                _updating = true; // несохранённые уже обработаны выше — при закрытии не спрашивать
                try
                {
                    var psi = new ProcessStartInfo(updaterExe, $"--updater \"{taskFile}\"")
                    { WorkingDirectory = tempDir, UseShellExecute = false };
                    Process.Start(psi);
                }
                catch (Exception ex)
                {
                    _updating = false;
                    MessageBox.Show($"Не удалось запустить обновлятор:\n{ex.Message}",
                        "Обновить ПО", MessageBoxButton.OK, MessageBoxImage.Error);
                    return;
                }
                _conn?.Close();
                Close();
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Ошибка сервиса обновления:\n{ex.Message}", "Обновить ПО",
                    MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        // ===================== МЕСТО РАБОТЫ: СОХРАНЕНИЕ / ВОССТАНОВЛЕНИЕ =====================
        // Какая вкладка, подвкладка, сортировка, фильтр, текущая строка активного грида.
        WorkplaceDto CaptureWorkplace()
        {
            var d = new WorkplaceDto();
            try { d.MainTab = MainTabControl.SelectedIndex; } catch { }
            d.AllInner = SafeIdx(AllInner); d.AllPbInner = SafeIdx(AllPbInner); d.AllSqlInner = SafeIdx(AllSqlInner);
            d.AllPbLib = SafeIdx(AllPbLibTabs); d.AllPbType = SafeIdx(AllPbTypeTabs);
            d.AllSqlLib = SafeIdx(AllSqlLibTabs); d.AllSqlType = SafeIdx(AllSqlTypeTabs);
            d.AllSearchField = GetSearchFieldTag(AllSearchField); d.AllSearchText = AllSearchBox?.Text ?? "";
            d.AllFilterField = TagOf(AllFilterField); d.AllFilterText = AllFilterBox?.Text ?? "";
            d.AllKindIndex = AllKindFilter?.SelectedIndex ?? -1; d.AllOnlyLinks = AllOnlyWithLinks?.IsChecked == true;

            d.ConfInner = SafeIdx(ConfirmedInner); d.ConfPbInner = SafeIdx(ConfirmedPbInner); d.ConfSqlInner = SafeIdx(ConfirmedSqlInner);
            d.ConfPbLib = SafeIdx(ConfirmedPbLibTabs); d.ConfPbType = SafeIdx(ConfirmedPbTypeTabs);
            d.ConfSqlLib = SafeIdx(ConfirmedSqlLibTabs); d.ConfSqlType = SafeIdx(ConfirmedSqlTypeTabs);
            d.ConfSearchField = GetSearchFieldTag(ConfSearchField); d.ConfSearchText = ConfSearchBox?.Text ?? "";
            d.ConfFilterField = TagOf(ConfFilterField); d.ConfFilterText = ConfFilterBox?.Text ?? "";

            d.UnconfInner = SafeIdx(UnconfirmedInner); d.UnconfPbInner = SafeIdx(UnconfirmedPbInner); d.UnconfSqlInner = SafeIdx(UnconfirmedSqlInner);
            d.UnconfPbLib = SafeIdx(UnconfirmedPbLibTabs); d.UnconfPbType = SafeIdx(UnconfirmedPbTypeTabs);
            d.UnconfSqlLib = SafeIdx(UnconfirmedSqlLibTabs); d.UnconfSqlType = SafeIdx(UnconfirmedSqlTypeTabs);
            d.UnconfSearchField = GetSearchFieldTag(UnconfSearchField); d.UnconfSearchText = UnconfSearchBox?.Text ?? "";
            d.UnconfFilterField = TagOf(UnconfFilterField); d.UnconfFilterText = UnconfFilterBox?.Text ?? "";

            d.VerSearchText = VerSearchBox?.Text ?? "";

            var grid = ActiveGrid();
            if (grid != null)
            {
                if (CollectionViewSource.GetDefaultView(grid.ItemsSource) is ListCollectionView lcv && lcv.SortDescriptions.Count > 0)
                {
                    var sd = lcv.SortDescriptions[0];
                    d.SortMember = sd.PropertyName; d.SortDir = sd.Direction.ToString();
                }
                var item = grid.SelectedItem ?? grid.SelectedCells.Select(c => c.Item).FirstOrDefault();
                if (item != null) d.SelectedObj = GetStringProp(item, "Name");
            }
            return d;
        }

        void RestoreWorkplace(WorkplaceDto d)
        {
            if (d == null) return;
            try
            {
                if (d.MainTab >= 0 && d.MainTab < MainTabControl.Items.Count) MainTabControl.SelectedIndex = d.MainTab;

                SetIdx(AllInner, d.AllInner); SetIdx(AllPbInner, d.AllPbInner); SetIdx(AllSqlInner, d.AllSqlInner);
                SetIdx(AllPbLibTabs, d.AllPbLib); SetIdx(AllPbTypeTabs, d.AllPbType);
                SetIdx(AllSqlLibTabs, d.AllSqlLib); SetIdx(AllSqlTypeTabs, d.AllSqlType);
                SetText(AllSearchBox, d.AllSearchText); SetTag(AllSearchField, d.AllSearchField);
                SetText(AllFilterBox, d.AllFilterText); SetTag(AllFilterField, d.AllFilterField);
                if (d.AllKindIndex >= 0 && d.AllKindIndex < AllKindFilter.Items.Count) AllKindFilter.SelectedIndex = d.AllKindIndex;
                if (AllOnlyWithLinks != null) AllOnlyWithLinks.IsChecked = d.AllOnlyLinks;

                SetIdx(ConfirmedInner, d.ConfInner); SetIdx(ConfirmedPbInner, d.ConfPbInner); SetIdx(ConfirmedSqlInner, d.ConfSqlInner);
                SetIdx(ConfirmedPbLibTabs, d.ConfPbLib); SetIdx(ConfirmedPbTypeTabs, d.ConfPbType);
                SetIdx(ConfirmedSqlLibTabs, d.ConfSqlLib); SetIdx(ConfirmedSqlTypeTabs, d.ConfSqlType);
                SetText(ConfSearchBox, d.ConfSearchText); SetTag(ConfSearchField, d.ConfSearchField);
                SetText(ConfFilterBox, d.ConfFilterText); SetTag(ConfFilterField, d.ConfFilterField);

                SetIdx(UnconfirmedInner, d.UnconfInner); SetIdx(UnconfirmedPbInner, d.UnconfPbInner); SetIdx(UnconfirmedSqlInner, d.UnconfSqlInner);
                SetIdx(UnconfirmedPbLibTabs, d.UnconfPbLib); SetIdx(UnconfirmedPbTypeTabs, d.UnconfPbType);
                SetIdx(UnconfirmedSqlLibTabs, d.UnconfSqlLib); SetIdx(UnconfirmedSqlTypeTabs, d.UnconfSqlType);
                SetText(UnconfSearchBox, d.UnconfSearchText); SetTag(UnconfSearchField, d.UnconfSearchField);
                SetText(UnconfFilterBox, d.UnconfFilterText); SetTag(UnconfFilterField, d.UnconfFilterField);

                SetText(VerSearchBox, d.VerSearchText);

                var grid = ActiveGrid();
                if (grid != null && !string.IsNullOrEmpty(d.SortMember)
                    && CollectionViewSource.GetDefaultView(grid.ItemsSource) is ListCollectionView lcv)
                {
                    try
                    {
                        lcv.SortDescriptions.Clear();
                        var dir = string.Equals(d.SortDir, "Descending", StringComparison.OrdinalIgnoreCase)
                            ? ListSortDirection.Descending : ListSortDirection.Ascending;
                        if (lcv.CanSort)
                        {
                            lcv.SortDescriptions.Add(new SortDescription(d.SortMember, dir));
                            lcv.Refresh();
                        }
                    }
                    catch { }
                }

                if (grid != null && !string.IsNullOrEmpty(d.SelectedObj))
                {
                    try
                    {
                        foreach (var it in grid.ItemsSource?.OfType<RudimentRow>() ?? Enumerable.Empty<RudimentRow>())
                        {
                            if (it != null && string.Equals(it.Name, d.SelectedObj, StringComparison.OrdinalIgnoreCase))
                            {
                                grid.SelectedItem = it;
                                grid.ScrollIntoView(it);
                                break;
                            }
                        }
                    }
                    catch { }
                }
            }
            catch { }
        }

        // Активный (видимый) грид по структуре вкладок
        DataGrid? ActiveGrid()
        {
            try
            {
                switch (MainTabControl.SelectedIndex)
                {
                    case 0:
                        switch (SafeIdx(AllInner))
                        {
                            case 0: return AllGrid;
                            case 1: return FindGrid((AllPbInner.SelectedItem as TabItem)?.Content);
                            case 2: return FindGrid((AllSqlInner.SelectedItem as TabItem)?.Content);
                        }
                        return AllGrid;
                    case 1:
                        switch (SafeIdx(ConfirmedInner))
                        {
                            case 0: return ConfirmedGrid;
                            case 1: return FindGrid((ConfirmedPbInner.SelectedItem as TabItem)?.Content);
                            case 2: return FindGrid((ConfirmedSqlInner.SelectedItem as TabItem)?.Content);
                        }
                        return ConfirmedGrid;
                    case 2:
                        switch (SafeIdx(UnconfirmedInner))
                        {
                            case 0: return UnconfirmedGrid;
                            case 1: return FindGrid((UnconfirmedPbInner.SelectedItem as TabItem)?.Content);
                            case 2: return FindGrid((UnconfirmedSqlInner.SelectedItem as TabItem)?.Content);
                        }
                        return UnconfirmedGrid;
                    case 3: return VerGrid;
                }
            }
            catch { }
            return null;
        }

        static DataGrid? FindGrid(object? content)
        {
            if (content is DataGrid dg) return dg;
            if (content is DockPanel dp)
                foreach (var ch in dp.Children) { var g = FindGrid(ch); if (g != null) return g; }
            if (content is TabControl tc && tc.SelectedItem is TabItem ti) return FindGrid(ti.Content);
            return null;
        }

        static int SafeIdx(TabControl? tc) => tc == null || tc.Items.Count == 0 ? -1 : tc.SelectedIndex;

        static void SetIdx(TabControl? tc, int idx)
        {
            if (tc == null || tc.Items.Count == 0) return;
            if (idx >= 0 && idx < tc.Items.Count) tc.SelectedIndex = idx;
        }

        static string TagOf(ComboBox? cb) => (cb?.SelectedItem as ComboBoxItem)?.Tag?.ToString() ?? "All";

        static void SetTag(ComboBox? cb, string tag)
        {
            if (cb == null || string.IsNullOrEmpty(tag)) return;
            for (int i = 0; i < cb.Items.Count; i++)
                if ((cb.Items[i] as ComboBoxItem)?.Tag?.ToString() == tag) { cb.SelectedIndex = i; return; }
        }

        static void SetText(TextBox? tb, string? text)
        {
            if (tb != null && text != null && tb.Text != text) tb.Text = text;
        }

        static bool IsNetworkPath(string path)
        {
            if (string.IsNullOrEmpty(path)) return false;
            if (path.StartsWith(@"\\", StringComparison.Ordinal)) return true;
            try
            {
                var root = Path.GetPathRoot(path);
                if (!string.IsNullOrEmpty(root))
                    return new DriveInfo(root).DriveType == DriveType.Network;
            }
            catch { }
            return false;
        }

        static string Sha256Of(string path)
        {
            try
            {
                using var fs = File.OpenRead(path);
                using var sha = SHA256.Create();
                return Convert.ToHexString(sha.ComputeHash(fs));
            }
            catch { return ""; }
        }

        // НЕДОСТУПНЫЕ ДЕЙСТВИЯ ВЕДУЩЕГО (остаются задизейбленными)
        void ClassifyAuto_Click(object sender, RoutedEventArgs e)
            => LeadOnly("Авто-классификация");
        void BuildDescribe_Click(object sender, RoutedEventArgs e)
            => LeadOnly("Построить DESCRIBE");
        void GenerateDeleteScript_Click(object sender, RoutedEventArgs e)
            => LeadOnly("Скрипт удаления (SQL)");

        void LeadOnly(string what)
        {
            MessageBox.Show(
                $"«{what}» доступно только ведущему — в полной версии N4.Rudiment (ярлык «N4.Rudiment_Full»).\n\n" +
                "В коллективной версии N4.Rudiment.Team эта функция отключена.",
                "N4.Rudiment.Team", MessageBoxButton.OK, MessageBoxImage.Information);
        }

        void OpenJournal_Click(object sender, RoutedEventArgs e)
        {
            if (_conn == null) { MessageBox.Show("Нет подключения к БД. Проверьте параметры на вкладке «Параметры».", "Журнал"); return; }
            try
            {
                var win = new JournalWindow(_conn, _userName, _hostName, ShowChainByName);
                win.Owner = this;
                win.ShowDialog();
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Ошибка открытия журнала:\n{ex.Message}", "N4.Rudiment.Team", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        // Противоречия: Согласовано (рудимент) + Используется в АИС
        void OpenConflicts_Click(object sender, RoutedEventArgs e)
        {
            if (_conn == null) { MessageBox.Show("Нет подключения к БД. Проверьте параметры на вкладке «Параметры».", "Противоречия"); return; }
            try
            {
                var items = AllObjects
                    .Where(r => r.Approved && _confirmedSet.Contains(r.Name))
                    .Select(r => new ConflictsWindow.ConflictItem
                    {
                        Name = r.Name,
                        Kind = r.Kind,
                        ObjType = r.ObjType,
                        Lib = r.Lib,
                        Reason = _confirmReason.TryGetValue(r.Name, out var why) ? why : "",
                        UsedBy = r.Sources,
                        ApprovedAt = LastApprovedBy(r.ObjId)
                    })
                    .OrderBy(x => x.Name, StringComparer.OrdinalIgnoreCase)
                    .ToList();
                var win = new ConflictsWindow(items, ShowChainByName);
                win.Owner = this;
                win.ShowDialog();
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Ошибка открытия противоречий:\n{ex.Message}", "N4.Rudiment.Team", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        // Кто/когда последним выставил Согласовано = Да (из журнала)
        string LastApprovedBy(int objId)
        {
            try
            {
                using var cmd = _conn.CreateCommand();
                cmd.CommandText = @"SELECT TOP 1 cl_user, cl_at FROM AS_1892_DescribeAIS_ChangeLog
                                    WHERE cl_obj_id = ? AND cl_field = 'approved' AND cl_action = 'set'
                                    ORDER BY cl_at DESC";
                cmd.Parameters.Add("?", OdbcType.Int).Value = objId;
                using var rd = cmd.ExecuteReader();
                if (rd.Read())
                    return $"{GetS(rd, 0)} @ {(!rd.IsDBNull(1) ? rd.GetDateTime(1).ToString("yyyy-MM-dd HH:mm") : "?")}";
            }
            catch { }
            return "";
        }

        // ===================== ЭКСПОРТ =====================
        // ЭКСПОРТ ВЫБРАННЫХ: диалог «Параметры выгрузки» -> фильтр выделенных строк.
        // По умолчанию (замечание 30.09.2026): SQL / Table / golden / все статусы.
        async void ExportSelected_Click(object sender, RoutedEventArgs e)
        {
            // Замечание 30.09.2026: «ЭКСПОРТ ВЫБРАННЫХ нескольких строк → только для одной
            // SQL-команда». Причина — дефолт диалога SQL/Table/golden отбирает всё, кроме
            // «кандидатов на перенос», а пользователь хочет выгрузить **именно то, что
            // выделил**. Поэтому selectedMode:true → дефолт «Все» по всем колонкам.
            var dlg = new ExportOptionsWindow(KnownExportTypes(), KnownExportDbs(), selectedMode: true) { Owner = this };
            if (dlg.ShowDialog() != true) return;
            var opts = dlg.Options;

            // Сохраняем ключи выделенных ДО async-операции: после экспорта + MessageBox
            // фокус может сбросить выделение (замечание пользователя 30.09.2026 —
            // «после экспорта выделение автоматически снимается»).
            var savedKeysByGrid = new Dictionary<DataGrid, List<string>>();
            var selected = new List<object>();
            var seen = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            foreach (var g in AllGrids())
            {
                var keys = new List<string>();
                foreach (var it in g.SelectedItems)
                {
                    var k = ExportKey(it);
                    keys.Add(k);
                    AddExportRow(selected, seen, it);
                }
                foreach (var cell in g.SelectedCells)
                {
                    var k = ExportKey(cell.Item);
                    if (!keys.Contains(k)) keys.Add(k);
                    AddExportRow(selected, seen, cell.Item);
                }
                if (keys.Count > 0) savedKeysByGrid[g] = keys;
            }
            if (selected.Count == 0)
            {
                StatusDetails.Text = "Экспорт выбранных: нет выделенных строк";
                MessageBox.Show(
                    "Нет выделенных строк.\n\nВыделите строки в любом окне (клик по заголовку строки; несколько — через Shift/Ctrl) " +
                    "и нажмите «Экспорт выбранных».\nЛибо используйте «Экспорт всего» или «Выделить всё (по фильтру)».",
                    "Экспорт выбранных", MessageBoxButton.OK, MessageBoxImage.Information);
                return;
            }
            var filtered = selected.Where(r => MatchesExport(r, opts)).ToList();
            if (filtered.Count == 0)
            {
                MessageBox.Show(
                    $"Выделенные строки ({selected.Count}) не соответствуют параметрам выгрузки:\n" +
                    $"Вид={opts.Kind}, Тип={opts.ObjType}, БД={opts.Db}, Статус={opts.Status}.\n\n" +
                    "Измените параметры выгрузки либо уберите фильтры («Все»).",
                    "Экспорт выбранных", MessageBoxButton.OK, MessageBoxImage.Warning);
                return;
            }
            var path = AskExportSavePath(opts, "selected");
            if (path == null) return;
            await ExportAsync(path, filtered, $"по выделению строк ({filtered.Count} из {selected.Count})", opts);

            // Восстановить выделение (после MessageBox фокус может сбросить selection).
            foreach (var kv in savedKeysByGrid)
            {
                var dg = kv.Key;
                if (dg == null || !dg.IsLoaded) continue;
                var keys = new HashSet<string>(kv.Value, StringComparer.OrdinalIgnoreCase);
                dg.SelectedItems.Clear();
                foreach (var item in dg.Items)
                {
                    if (item != null && keys.Contains(ExportKey(item)))
                        dg.SelectedItems.Add(item);
                }
            }
            UpdateSelectedCounts();
        }

        // Ключ строки для дедупликации и восстановления выделения.
        static string ExportKey(object item)
        {
            if (item == null) return "";
            return $"{item.GetType().Name}|{GetStringProp(item, "Name")}|{GetStringProp(item, "Kind")}|{GetStringProp(item, "ObjType")}|{GetStringProp(item, "Lib")}|{GetStringProp(item, "Src")}";
        }

        // Э9.2: «Выделить всё (по фильтру)» — заполнить SelectedItems всеми видимыми строками активного грида.
        void SelectAll_Click(object sender, RoutedEventArgs e)
        {
            var dg = ActiveDataGrid();
            if (dg == null)
            {
                StatusDetails.Text = "Выделить всё: нет активного грида";
                MessageBox.Show("Не найден активный DataGrid (откройте вкладку со списком и попробуйте снова).",
                    "Выделить всё", MessageBoxButton.OK, MessageBoxImage.Information);
                return;
            }

            var set = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            int added = 0;
            // SelectionUnit=CellOrRowHeader (стиль DataGrid) — добавляем через Items,
            // DataGrid.SelectAll() сработает только при SelectionUnit=FullRow.
            foreach (var it in dg.Items)
            {
                if (it == null) continue;
                var k = ExportKey(it);
                if (set.Add(k))
                {
                    dg.SelectedItems.Add(it);
                    added++;
                }
            }
            StatusDetails.Text = $"Выделить всё (по фильтру): добавлено {added} строк в грид «{dg.Name}»";
            UpdateSelectedCounts();
        }

        // Активный DataGrid: с фокусом ввода; если фокус не на гриде, берём тот,
        // у которого выделено больше всего строк (или первый из AllGrid по умолчанию).
        DataGrid ActiveDataGrid()
        {
            try
            {
                var focused = Keyboard.FocusedElement as DataGrid;
                if (focused != null) return focused;
            }
            catch { }
            // запасной вариант: грид с наибольшим SelectedItems.Count
            DataGrid best = null; int max = -1;
            foreach (var dg in AllGrids())
            {
                int n = dg.SelectedItems?.Count ?? 0;
                if (n > max) { max = n; best = dg; }
            }
            if (best != null) return best;
            // последний резерв — AllGrid
            return AllGrid;
        }

        // ЭКСПОРТ ВСЕГО: диалог «Параметры выгрузки» -> фильтр всех объектов.
        async void ExportAll_Click(object sender, RoutedEventArgs e)
        {
            var dlg = new ExportOptionsWindow(KnownExportTypes(), KnownExportDbs()) { Owner = this };
            if (dlg.ShowDialog() != true) return;
            var opts = dlg.Options;

            var all = new List<object>();
            var seen = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            foreach (var r in AllObjects) AddExportRow(all, seen, r);
            foreach (var r in ConfirmedAll) AddExportRow(all, seen, r);
            foreach (var r in UnconfirmedAll) AddExportRow(all, seen, r);
            foreach (var r in VersionedTables) AddExportRow(all, seen, r);
            foreach (var g in AllGrids())
                foreach (var it in g.Items) AddExportRow(all, seen, it);

            var filtered = all.Where(r => MatchesExport(r, opts)).ToList();
            if (filtered.Count == 0)
            {
                StatusDetails.Text = "Экспорт всего: нет данных по параметрам";
                MessageBox.Show(
                    $"Нет объектов, соответствующих параметрам выгрузки:\n" +
                    $"Вид={opts.Kind}, Тип={opts.ObjType}, БД={opts.Db}, Статус={opts.Status}.",
                    "Экспорт всего", MessageBoxButton.OK, MessageBoxImage.Warning);
                return;
            }
            var path = AskExportSavePath(opts, "all");
            if (path == null) return;
            await ExportAsync(path, filtered, $"все объекты ({filtered.Count} из {all.Count})", opts);
        }

        // Диалог сохранения файла: фильтр и имя по выбранному формату.
        string AskExportSavePath(ExportOptions o, string what)
        {
            var dlg = new SaveFileDialog { Filter = o.FormatFilter(), FileName = o.FormatDefaultName() };
            return dlg.ShowDialog() == true ? dlg.FileName : null;
        }

        // Фильтр строки по параметрам выгрузки (Вид/Тип/БД/Статус).
        bool MatchesExport(object row, ExportOptions o)
        {
            if (o.Kind != "Все" && !string.Equals(GetStringProp(row, "Kind"), o.Kind, StringComparison.OrdinalIgnoreCase))
                return false;
            if (o.ObjType != "Все" && !string.Equals(GetStringProp(row, "ObjType"), o.ObjType, StringComparison.OrdinalIgnoreCase))
                return false;
            if (o.Db != "Все" && !string.Equals(GetStringProp(row, "Db"), o.Db, StringComparison.OrdinalIgnoreCase))
                return false;
            if (o.Status != "Все")
            {
                var st = GetStringProp(row, "ConfirmStatus");
                if (string.IsNullOrEmpty(st)) st = IsConfirmedRow(row) ? "Используется в АИС" : "Не используется";
                if (!string.Equals(st, o.Status, StringComparison.OrdinalIgnoreCase)) return false;
            }
            return true;
        }

        // «Используется в АИС»: по набору _confirmedSet либо по ConfirmStatus строки.
        bool IsConfirmedRow(object row)
        {
            var name = GetStringProp(row, "Name");
            if (!string.IsNullOrEmpty(name) && _confirmedSet.Contains(name)) return true;
            return string.Equals(GetStringProp(row, "ConfirmStatus"), "Используется в АИС", StringComparison.OrdinalIgnoreCase);
        }

        // Уникальные типы объектов для диалога «Параметры выгрузки».
        List<string> KnownExportTypes()
        {
            var set = new HashSet<string>();
            foreach (var r in AllObjects) { if (!string.IsNullOrEmpty(r.ObjType)) set.Add(r.ObjType); }
            foreach (var r in VersionedTables) { if (!string.IsNullOrEmpty(r.ObjType)) set.Add(r.ObjType); }
            return set.ToList();
        }

        // Уникальные БД (golden/mis) для диалога «Параметры выгрузки».
        List<string> KnownExportDbs()
        {
            var set = new HashSet<string>();
            foreach (var r in AllObjects) { if (!string.IsNullOrEmpty(r.Db)) set.Add(r.Db); }
            foreach (var r in VersionedTables) { if (!string.IsNullOrEmpty(r.Db)) set.Add(r.Db); }
            return set.ToList();
        }

        List<object> CollectExportRows(bool selectedOnly)
        {
            var rows = new List<object>();
            var seen = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            if (selectedOnly)
            {
                foreach (var dg in AllGrids())
                {
                    foreach (var it in dg.SelectedItems) AddExportRow(rows, seen, it);
                    foreach (var cell in dg.SelectedCells) AddExportRow(rows, seen, cell.Item);
                }
            }
            else
            {
                foreach (var r in AllObjects) AddExportRow(rows, seen, r);
                foreach (var r in ConfirmedAll) AddExportRow(rows, seen, r);
                foreach (var r in UnconfirmedAll) AddExportRow(rows, seen, r);
                foreach (var r in VersionedTables) AddExportRow(rows, seen, r);
                foreach (var dg in AllGrids())
                    foreach (var it in dg.Items) AddExportRow(rows, seen, it);
            }
            return rows;
        }

        List<DataGrid> AllGrids()
        {
            var list = new List<DataGrid>();
            void WalkTree(object node, int depth)
            {
                if (node == null || depth > 60) return;
                if (node is DataGrid dg) { list.Add(dg); return; }
                if (node is DependencyObject d)
                    foreach (var child in LogicalTreeHelper.GetChildren(d)) WalkTree(child, depth + 1);
            }
            WalkTree(this, 0);
            return list;
        }

        void AddExportRow(List<object> rows, HashSet<string> seen, object item)
        {
            if (item == null) return;
            // Используем общий ExportKey для согласованности с восстановлением выделения.
            if (seen.Add(ExportKey(item))) rows.Add(item);
        }

        static bool GetBoolProp(object o, string prop)
        {
            try { return o?.GetType().GetProperty(prop)?.GetValue(o) is bool b && b; }
            catch { return false; }
        }

        static readonly string[] ExportFieldOrder =
        {
            "Name", "Kind", "ObjType", "Lib", "Src", "Status",
            "ConfirmStatus", "ConfirmReason", "Sources", "Used", "Describe",
            "Approved", "ManualStatus", "OriginalName", "Pattern", "Action", "Reason", "Selected"
        };

        static readonly Dictionary<string, string> ExportFieldLabels = new Dictionary<string, string>
        {
            ["Name"] = "Имя",
            ["Kind"] = "Вид (PB/SQL)",
            ["ObjType"] = "Тип",
            ["Lib"] = "Библиотека",
            ["Src"] = "Источник данных",
            ["Status"] = "Статус каталога",
            ["ConfirmStatus"] = "Статус использования",
            ["ConfirmReason"] = "Причина включения в АИС",
            ["Sources"] = "Источник (кто использовал)",
            ["Used"] = "Состав (что использовал)",
            ["Describe"] = "DESCRIBE",
            ["Approved"] = "Согласовано",
            ["ManualStatus"] = "Ручной СТАТУС",
            ["OriginalName"] = "Оригинал",
            ["Pattern"] = "Паттерн",
            ["Action"] = "Действие",
            ["Reason"] = "Обоснование",
            ["Selected"] = "Отмечен"
        };

        static Dictionary<string, string> ToExportRecord(object item)
        {
            var dict = new Dictionary<string, string>(StringComparer.Ordinal);
            if (item == null) return dict;
            foreach (var pi in item.GetType().GetProperties(System.Reflection.BindingFlags.Public | System.Reflection.BindingFlags.Instance))
            {
                if (!pi.CanRead || pi.GetIndexParameters().Length > 0) continue;
                var t = pi.PropertyType;
                if (t != typeof(string) && t != typeof(bool) && !t.IsPrimitive) continue;
                object raw;
                try { raw = pi.GetValue(item); } catch { continue; }
                if (raw is bool b) { dict[pi.Name] = b ? "Да" : "Нет"; continue; }
                dict[pi.Name] = raw?.ToString() ?? "";
            }
            return dict;
        }

        static List<string> OrderedFields(List<Dictionary<string, string>> records)
        {
            var all = new HashSet<string>();
            foreach (var r in records) foreach (var k in r.Keys) all.Add(k);
            var ordered = new List<string>();
            foreach (var f in ExportFieldOrder) if (all.Remove(f)) ordered.Add(f);
            ordered.AddRange(all.OrderBy(x => x, StringComparer.Ordinal));
            return ordered;
        }

        static string FieldLabel(string f) => ExportFieldLabels.TryGetValue(f, out var l) ? l : f;
        static string EscapeFlattened(string s) => (s?.Replace("\r", " ").Replace("\n", " ") ?? "");
        string Escape(string s) => "\"" + (s?.Replace("\"", "\"\"") ?? "") + "\"";
        string EscapeMd(string s) => (s?.Replace("|", "\\|").Replace("\n", " ").Replace("\r", "") ?? "");

        async Task ExportAsync(string path, List<object> rows, string mode, ExportOptions o)
        {
            ShowProgress($"Экспорт: {rows.Count} объектов...", true);
            await Task.Run(() =>
            {
                try
                {
                    switch (o.Format)
                    {
                        case ExportFormat.Markdown:
                        case ExportFormat.Csv:
                        case ExportFormat.Json:
                            WritePlainExport(path, rows, o);
                            break;
                        case ExportFormat.SqlInsert:
                        case ExportFormat.SqlUpdate:
                        case ExportFormat.SqlCheck:
                            WriteSqlExport(path, rows, o);
                            break;
                        case ExportFormat.Html:
                            File.WriteAllText(path,
                                ExportFormats.BuildHtml(BuildWikiRecords(rows, o), "Таблицы для системы AIS (выгрузка ДО_NEXT)"),
                                Encoding.UTF8);
                            break;
                        case ExportFormat.Xls:
                            File.WriteAllText(path,
                                ExportFormats.BuildXls(BuildWikiRecords(rows, o), "Таблицы для системы AIS"),
                                new UTF8Encoding(true));
                            break;
                    }
                }
                catch (Exception ex)
                {
                    Dispatcher.Invoke(() =>
                    {
                        ShowProgress("Ошибка экспорта", false);
                        MessageBox.Show("Ошибка экспорта: " + ex.Message, "Экспорт", MessageBoxButton.OK, MessageBoxImage.Error);
                    });
                    return;
                }
                Dispatcher.Invoke(() => ShowProgress("Экспорт завершен", false));
            });
            MessageBox.Show($"Экспортировано объектов: {rows.Count} ({mode})\nФормат: {o.FormatLabel()}\nФайл: {Path.GetFileName(path)}");
            StatusDetails.Text = $"Экспорт: {rows.Count} объектов -> {Path.GetFileName(path)}";
        }

        // MD/CSV/JSON — прежние форматы (поля реестра ДО_NEXT).
        void WritePlainExport(string path, List<object> rows, ExportOptions o)
        {
            var records = rows.Select(ToExportRecord).Where(d => d.Count > 0).ToList();
            var count = records.Count;
            if (o.Format == ExportFormat.Json)
            {
                var data = new { generated = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"), count, objects = records };
                File.WriteAllText(path, System.Text.Json.JsonSerializer.Serialize(data,
                    new System.Text.Json.JsonSerializerOptions { WriteIndented = true }), Encoding.UTF8);
                return;
            }
            if (o.Format == ExportFormat.Csv)
            {
                var fields = OrderedFields(records);
                var sbCsv = new StringBuilder();
                sbCsv.AppendLine(string.Join(",", fields.Select(Escape)));
                foreach (var r in records)
                    sbCsv.AppendLine(string.Join(",", fields.Select(f => Escape(r.TryGetValue(f, out var v) ? EscapeFlattened(v) : ""))));
                File.WriteAllText(path, sbCsv.ToString(), Encoding.UTF8);
                return;
            }
            var fieldsMd = OrderedFields(records);
            var sbMd = new StringBuilder();
            sbMd.AppendLine("# NEXT4 N4-6 — Экспорт объектов (коллективная инвентаризация)");
            sbMd.AppendLine($"*Сгенерирован: {DateTime.Now:yyyy-MM-dd HH:mm:ss}*");
            sbMd.AppendLine($"*Объектов: {count}*");
            sbMd.AppendLine();
            for (int i = 0; i < records.Count; i++)
            {
                var r = records[i];
                var nm = EscapeFlattened(r.TryGetValue("Name", out var n) ? n : "(без имени)");
                sbMd.AppendLine($"## {i + 1}. {nm}");
                sbMd.AppendLine();
                foreach (var f in fieldsMd)
                {
                    if (!r.TryGetValue(f, out var v)) continue;
                    if (string.IsNullOrWhiteSpace(v)) v = "—";
                    sbMd.AppendLine($"- **{FieldLabel(f)}:** {EscapeMd(v)}");
                }
                sbMd.AppendLine();
            }
            File.WriteAllText(path, sbMd.ToString(), Encoding.UTF8);
        }

        // SQL INSERT / UPDATE / с проверкой -> файл .sql (Windows-1251 без BOM, для isql/dbArtisan).
        void WriteSqlExport(string path, List<object> rows, ExportOptions o)
        {
            const string table = "AS_1892_DescribeAIS_Report";
            var recs = BuildWikiRecords(rows, o);
            string sql = o.Format switch
            {
                ExportFormat.SqlInsert => ExportFormats.BuildSqlInsert(recs, table),
                ExportFormat.SqlUpdate => ExportFormats.BuildSqlUpdate(recs, table),
                _ => ExportFormats.BuildSqlCheck(recs, table)
            };
            File.WriteAllBytes(path, Encoding.GetEncoding(1251).GetBytes(sql));
        }

        // Строки реестра в wiki-записи (18 колонок + BaseDb) с правилами полей аНАЛИТИКА.
        List<WikiRec> BuildWikiRecords(List<object> rows, ExportOptions o)
        {
            var recs = new List<WikiRec>(rows.Count);
            int num = 0;
            var proxy = ProxyTargets;
            foreach (var r in rows)
                recs.Add(WikiRec.FromRow(r, ++num, IsConfirmedRow(r), o.ApplyWikiRules, proxy));
            return recs;
        }

        // Данные для вкладки «🛰 Wiki»: SQL Table «Используется в АИС» (правила полей применены).
        List<WikiRec> BuildWikiData()
        {
            var recs = new List<WikiRec>();
            int num = 0;
            var proxy = ProxyTargets;
            foreach (var r in ConfirmedAll)
            {
                if (!string.Equals(r.Kind, "SQL", StringComparison.OrdinalIgnoreCase)) continue;
                if (!string.Equals(r.ObjType, "Table", StringComparison.OrdinalIgnoreCase)) continue;
                recs.Add(WikiRec.FromRow(r, ++num, true, true, proxy));
            }
            return recs;
        }

        // ===================== ИТОГОВЫЙ ОТЧЁТ =====================
        void GenerateReport_Click(object sender, RoutedEventArgs e)
        {
            ShowProgress("Формирование отчёта...", true);
            var sb = new StringBuilder();
            var now = DateTime.Now;
            int ap = AllObjects.Count(r => r.Approved);
            int apConf = ConfirmedAll.Count(r => r.Approved);
            int apUnconf = UnconfirmedAll.Count(r => r.Approved);

            sb.AppendLine("# NEXT4 N4-6 — КОЛЛЕКТИВНАЯ ИНВЕНТАРИЗАЦИЯ БД (AS-1892)");
            sb.AppendLine($"**Дата:** {now:yyyy-MM-dd HH:mm:ss}");
            sb.AppendLine($"**Оператор:** {_userName} ({_hostName})");
            sb.AppendLine($"**Источник:** galaxy.golden, таблицы AS_1892_DescribeAIS_*");
            sb.AppendLine();
            sb.AppendLine("## Сводка");
            sb.AppendLine();
            sb.AppendLine("| Показатель | Значение |");
            sb.AppendLine("|------------|----------|");
            sb.AppendLine($"| Всего объектов в каталоге | {AllObjects.Count} |");
            sb.AppendLine($"| Используются в АИС (достижимы от первоисточников) | {ConfirmedAll.Count} |");
            sb.AppendLine($"| Возможно рудименты (кандидаты, НЕ достижимы от первоисточников) | {UnconfirmedAll.Count} |");
            sb.AppendLine($"| из них островных (есть Источник, но не достижимы) | {_islandSet.Count} |");
            sb.AppendLine($"| Версионных копий таблиц | {VersionedTables.Count} |");
            sb.AppendLine($"| Согласовано: всего | {ap} |");
            sb.AppendLine($"| Согласовано: среди используемых в АИС | {apConf} |");
            sb.AppendLine($"| Согласовано: среди возможных рудиментов | {apUnconf} |");
            sb.AppendLine();

            sb.AppendLine("## Распределение по видам/типам (Возможно рудименты — кандидаты)");
            sb.AppendLine();
            sb.AppendLine("| Вид | Тип | Кол-во |");
            sb.AppendLine("|-----|-----|--------|");
            foreach (var g in UnconfirmedAll.GroupBy(r => r.Kind + "|" + r.ObjType).OrderByDescending(x => x.Count()))
            {
                var parts = g.Key.Split('|');
                sb.AppendLine($"| {parts[0]} | {parts[1]} | {g.Count()} |");
            }
            sb.AppendLine();

            sb.AppendLine("## Ручные отметки Согласовано (последние по алфавиту 20)");
            sb.AppendLine();
            var approvedRows = AllObjects.Where(r => r.Approved).OrderBy(r => r.Name, StringComparer.OrdinalIgnoreCase).Take(20).ToList();
            sb.AppendLine("| Объект | Вид | Тип | Статус использования |");
            sb.AppendLine("|--------|-----|-----|-----------------------|");
            foreach (var r in approvedRows)
                sb.AppendLine($"| {EscapeMd(r.Name)} | {r.Kind} | {r.ObjType} | {r.ConfirmStatus} |");
            if (approvedRows.Count == 0) sb.AppendLine("| _(пока нет отметок Согласовано)_ | | | |");
            sb.AppendLine();

            ReportBox.Text = sb.ToString();
            ReportStats.Text = $"Сформирован: {now:HH:mm:ss}";
            ShowProgress("Отчёт сформирован", false);
        }

        void ExportReport_Click(object sender, RoutedEventArgs e)
        {
            if (string.IsNullOrEmpty(ReportBox.Text)) GenerateReport_Click(sender, e);
            var dlg = new SaveFileDialog { Filter = "Markdown|*.md", FileName = "AIS1892_TEAM_REPORT.md" };
            if (dlg.ShowDialog() == true)
            {
                File.WriteAllText(dlg.FileName, ReportBox.Text, Encoding.UTF8);
                MessageBox.Show($"Отчёт сохранён: {dlg.FileName}");
            }
        }

        // ===================== ПОКАЗАТЬ/СКРЫТЬ ПАРОЛЬ =====================
        void CbShowPwd_Checked(object sender, RoutedEventArgs e)
        {
            TbPasswordVisible.Text = PbPassword.Password;
            PbPassword.Visibility = Visibility.Collapsed;
            TbPasswordVisible.Visibility = Visibility.Visible;
        }

        void CbShowPwd_Unchecked(object sender, RoutedEventArgs e)
        {
            PbPassword.Password = TbPasswordVisible.Text;
            TbPasswordVisible.Visibility = Visibility.Collapsed;
            PbPassword.Visibility = Visibility.Visible;
        }

        // ===================== МОДЕЛИ =====================
        public class ObjRec
        {
            public int Id; public string Name = ""; public string Kind = "";
            public string ObjType = ""; public string Lib = ""; public string Src = "";
            public string Title = ""; public string Describe = ""; public string Status = "";
            public string Db = ""; // golden/mis для SQL, пусто для PB
            public int Priority;
        }

        public class RudimentRow : INotifyPropertyChanged
        {
            public int ObjId { get; set; }
            public string Name { get; set; } = "";
            public string Kind { get; set; } = "";
            public string ObjType { get; set; } = "";
            public string Lib { get; set; } = "";
            public string Db { get; set; } = ""; // БД объекта (golden/mis для SQL, пусто для PB)
            public string Src { get; set; } = "";
            public string Status { get; set; } = "";
            public string Sources { get; set; } = "";
            public string Used { get; set; } = "";
            public string Describe { get; set; } = "";
            public string ConfirmStatus { get; set; } = "";
            public string ConfirmReason { get; set; } = "";
            public string ManualStatus { get; set; } = "";
            // ПРИЗНАК PROXY (Yes/пусто) и КУДА СМОТРИТ PROXY — источник ProxyCatalog
            // (sysstat2 & 2048 + sp_helpobjectdef), см. колонку «PROXY» и окно редактирования.
            public string ProxyMark { get; set; } = "";
            public string ProxyTarget { get; set; } = "";
            public bool Selected { get; set; }

            bool _approved;
            public bool Approved
            {
                get => _approved;
                set
                {
                    if (_approved == value) return;
                    _approved = value;
                    PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(nameof(Approved)));
                    RaiseTooltipChanged();
                }
            }

            public void RaiseTooltipChanged()
                => PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(nameof(TooltipText)));

            public string TooltipText
            {
                get
                {
                    var sb = new StringBuilder();
                    sb.AppendLine($"Объект: {Name}");
                    sb.AppendLine($"Вид: {Kind} | Тип: {ObjType}");
                    sb.AppendLine($"Библиотека: {Lib} | Источник данных: {Src}");
                    if (!string.IsNullOrEmpty(Db)) sb.AppendLine($"БД: {Db}");
                    if (!string.IsNullOrEmpty(Status)) sb.AppendLine($"Статус каталога: {Status}");
                    sb.AppendLine($"Статус использования: {ConfirmStatus}");
                    if (!string.IsNullOrEmpty(ConfirmReason)) sb.AppendLine($"Причина: {ConfirmReason}");
                    sb.AppendLine($"Согласовано: {(Approved ? "ДА" : "нет")}");
                    if (!string.IsNullOrEmpty(ManualStatus)) sb.AppendLine($"Ручной СТАТУС: {ManualStatus}");
                    if (!string.IsNullOrEmpty(ProxyMark)) sb.AppendLine($"PROXY: {ProxyMark} -> {ProxyTarget}");
                    sb.AppendLine($"ИСТОЧНИК (кто использовал): {Cap(Sources, 300)}");
                    sb.AppendLine($"СОСТАВ (что использовал): {Cap(Used, 300)}");
                    sb.AppendLine($"DESCRIBE: {Cap(Describe, 500)}");
                    return sb.ToString().TrimEnd();
                }
            }

            public event PropertyChangedEventHandler PropertyChanged;
        }

        public class VersionedRow : INotifyPropertyChanged
        {
            public int ObjId { get; set; }
            public string Name { get; set; } = "";
            public string Kind { get; set; } = "";
            public string ObjType { get; set; } = "";
            public string Lib { get; set; } = "";
            public string Db { get; set; } = ""; // БД объекта (golden/mis для SQL, пусто для PB)
            public string Src { get; set; } = "";
            public string OriginalName { get; set; } = "";
            public string Pattern { get; set; } = "";
            public string Action { get; set; } = "";
            public string Reason { get; set; } = "";
            public string Sources { get; set; } = "";
            public string Used { get; set; } = "";
            public string Describe { get; set; } = "";
            public bool Selected { get; set; }

            public string TooltipText
            {
                get
                {
                    var sb = new StringBuilder();
                    sb.AppendLine($"Объект: {Name}");
                    sb.AppendLine($"Вид: {Kind} | Тип: {ObjType}");
                    sb.AppendLine($"Библиотека: {Lib} | Источник данных: {Src}");
                    if (!string.IsNullOrEmpty(Db)) sb.AppendLine($"БД: {Db}");
                    sb.AppendLine($"Оригинал: {OriginalName}");
                    sb.AppendLine($"Паттерн: {Pattern}");
                    sb.AppendLine($"Действие: {Action}");
                    sb.AppendLine($"Обоснование: {Cap(Reason, 400)}");
                    sb.AppendLine($"ИСТОЧНИК (кто использовал): {Cap(Sources, 300)}");
                    sb.AppendLine($"СОСТАВ (что использовал): {Cap(Used, 300)}");
                    sb.AppendLine($"DESCRIBE: {Cap(Describe, 500)}");
                    return sb.ToString().TrimEnd();
                }
            }

            public event PropertyChangedEventHandler PropertyChanged;
        }

        // Накопленное ручное изменение (Согласовано/СТАТУС), ожидающее сохранения
        public class PendingChange
        {
            public int ObjId { get; set; }
            public string Name { get; set; } = "";
            public bool? OldApproved { get; set; }
            public bool? NewApproved { get; set; }
            public string OldStatus { get; set; } = "";
            public string NewStatus { get; set; } = "";
            // Ручное перекрытие расчётного статуса (Э9): null = не менялось, "" = сбросить (по расчёту)
            public string OldOverride { get; set; } = "";
            public string NewOverride { get; set; } = "";

            public bool ApprovedChanged => OldApproved != NewApproved;
            public bool StatusChanged => !string.Equals(OldStatus, NewStatus, StringComparison.OrdinalIgnoreCase);
            public bool OverrideChanged => !string.Equals(OldOverride, NewOverride ?? "", StringComparison.OrdinalIgnoreCase);
        }
    }
}