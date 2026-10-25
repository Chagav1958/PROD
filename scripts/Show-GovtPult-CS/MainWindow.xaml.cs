using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Data;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.Json;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Media;
using System.Windows.Threading;

namespace Show_GovtPult
{
    /// <summary>ДО-пульт GOVT: табы по службам (со своими действиями) + Мои задания + Архив.</summary>
    public partial class MainWindow : Window
    {
        public static readonly string[] Statuses =
            { "Принято", "Назначена служба", "В работе", "Готово", "Замечания GOVT", "Закрыто" };

        private readonly List<SvcCard> _services;
        private readonly ObservableCollection<TaskItem> _tasks;
        private readonly ObservableCollection<TaskItem> _archive;
        private readonly List<List<Action>> _tabActionRunners = new();
        private readonly List<CycleView> _cycleViews = new();
        private DispatcherTimer? _refreshTimer;

        /// <summary>Блок фактов недельного цикла в табе службы (Разведка/Аналитика).</summary>
        private sealed class CycleView
        {
            public string Unit = "";
            public string Service = "";
            public TextBox Box = null!;
        }

        // ---------- Автотест (СТАНДАРТ2 §9, СТАНДАРТ3 §4) ----------
        private static bool _exitAfterAutoTest;
        private static List<string> _autoTestCommands = new();
        private int _autoTestCmdIndex;
        private int _autoTestFailures, _expectedExit = -1;
        private readonly List<string> _trace = new();

        public MainWindow()
        {
            ParseAutoTestArgs();
            InitializeComponent();
            Topmost = false; // СТАНДАРТ2 (изм. 22.10.2026): окна ДО НЕ Topmost

            _services = ServicesMap.Load();

            var tabStyle = (Style)FindResource("TabStyle");
            for (int i = 0; i < _services.Count; i++)
            {
                var ti = BuildServiceTab(_services[i], tabStyle);
                MainTabs.Items.Insert(i, ti);
            }
            MainTabs.SelectedIndex = 0;

            _tasks = new ObservableCollection<TaskItem>(TaskStore.Load(TaskStore.TasksFile));
            _archive = new ObservableCollection<TaskItem>(TaskStore.Load(TaskStore.ArchiveFile));
            GridTasks.ItemsSource = _tasks;
            GridArchive.ItemsSource = _archive;
            // Замечание 14: закрепляем копируемое выделение ячеек сразу (колонки уже
            // созданы в InitializeComponent, поэтому не ждём Loaded таблицы — архив
            // лежит в неактивном табе и его Loaded может не наступить).
            GridCopy.ApplyToColumns(GridTasks);
            GridCopy.ApplyToColumns(GridArchive);
            CmbStatus.ItemsSource = Statuses;
            CmbService.ItemsSource = _services.Select(s => s.Name).ToList();

            Journal.Log("INFO", $"gui_started version={App.DoVersion}");

            // Авто-обновление задач из tasks.json — ВНУТРИ ДО (без фоновых процессов).
            _refreshTimer = new DispatcherTimer { Interval = TimeSpan.FromSeconds(3) };
            _refreshTimer.Tick += (_, __) => { RefreshTasks(); RefreshRunnerStatus(); RefreshCycleViews(); };
            _refreshTimer.Start();
        }

        protected override void OnClosed(EventArgs e)
        {
            try { _refreshTimer?.Stop(); } catch { }
            base.OnClosed(e);
        }

        // ---------- Таб службы: карточка + действия + вывод ----------

        private TabItem BuildServiceTab(SvcCard s, Style tabStyle)
        {
            string? cycleUnit = CycleUnitFor(s);

            var root = new Grid();
            root.RowDefinitions.Add(new RowDefinition { Height = new GridLength(1, GridUnitType.Star) });
            root.RowDefinitions.Add(new RowDefinition { Height = GridLength.Auto });
            int cycleRow = -1;
            if (cycleUnit != null)
            {
                cycleRow = root.RowDefinitions.Count;
                root.RowDefinitions.Add(new RowDefinition { Height = new GridLength(180) });
            }
            int outRow = root.RowDefinitions.Count;
            root.RowDefinitions.Add(new RowDefinition { Height = new GridLength(160) });

            // карточка службы (белая овальная панель, скроллинг) — текст копируем
            // (замечание id=14: любой текст должен выделяться и копироваться, поэтому
            // не TextBlock, а поле только для чтения).
            var cardTb = new TextBox
            {
                IsReadOnly = true,
                IsReadOnlyCaretVisible = false,
                BorderThickness = new Thickness(0),
                Background = Brushes.Transparent,
                Padding = new Thickness(0),
                TextWrapping = TextWrapping.Wrap,
                FontSize = 12,
                VerticalScrollBarVisibility = ScrollBarVisibility.Auto,
                Foreground = new SolidColorBrush(Color.FromRgb(0x1A, 0x20, 0x2C)),
                Text = BuildCard(s),
                Margin = new Thickness(12),
                ToolTip = "Карточка службы: назначение, зона, состав, баги, планы, метрики. Текст можно выделять и копировать."
            };
            var cardPanel = new Border
            {
                Style = (Style)FindResource("Panel"),
                Child = cardTb
            };
            Grid.SetRow(cardPanel, 0);
            root.Children.Add(cardPanel);

            // вывод действий (белая овальная панель, скроллинг)
            var output = new TextBox
            {
                IsReadOnly = true,
                FontFamily = new FontFamily("Consolas"),
                FontSize = 11,
                VerticalScrollBarVisibility = ScrollBarVisibility.Auto,
                BorderThickness = new Thickness(0),
                Background = Brushes.Transparent,
                Foreground = new SolidColorBrush(Color.FromRgb(0x1A, 0x20, 0x2C)),
                Margin = new Thickness(10, 6, 10, 10),
                ToolTip = "Вывод выполненного действия (команды). Текст можно выделять и копировать."
            };
            var outPanel = new Border
            {
                Style = (Style)FindResource("Panel"),
                Margin = new Thickness(0, 8, 0, 0),
                Child = output
            };
            Grid.SetRow(outPanel, outRow);
            root.Children.Add(outPanel);

            // Блок фактов недельного цикла (Разведка/Аналитика) — копируемый текст
            // (замечание id=15): когда запускался, результат, ресурсы поиска, что
            // обнаружено и взято в обработку, куда перенесена обработанная информация.
            if (cycleUnit != null)
            {
                var cycleTb = new TextBox
                {
                    IsReadOnly = true,
                    BorderThickness = new Thickness(0),
                    Background = Brushes.Transparent,
                    Padding = new Thickness(0),
                    TextWrapping = TextWrapping.Wrap,
                    FontSize = 11,
                    VerticalScrollBarVisibility = ScrollBarVisibility.Auto,
                    Foreground = new SolidColorBrush(Color.FromRgb(0x1A, 0x20, 0x2C)),
                    Margin = new Thickness(12),
                    Text = BuildCycleInfo(cycleUnit, s.Name),
                    ToolTip = "Факты недельного цикла службы: когда запускался, результат, ресурсы поиска, что обнаружено и взято в обработку, куда перенесена обработанная информация. Источник — cycle-state.json и cycle-log.jsonl. Текст можно выделять и копировать."
                };
                RegisterName("CycleInfo_" + (s.Skill ?? s.Name), cycleTb);
                var cyclePanel = new Border
                {
                    Style = (Style)FindResource("Panel"),
                    Margin = new Thickness(0, 8, 0, 0),
                    Child = cycleTb
                };
                Grid.SetRow(cyclePanel, cycleRow);
                root.Children.Add(cyclePanel);
                _cycleViews.Add(new CycleView { Unit = cycleUnit, Service = s.Name, Box = cycleTb });
            }

            // полоса прогресса (показывается во время долгих операций)
            var pb = new ProgressBar
            {
                IsIndeterminate = true,
                Height = 6,
                Margin = new Thickness(0, 6, 0, 0),
                Visibility = Visibility.Collapsed,
                ToolTip = "Выполняется долгая операция…"
            };

            // кнопки действий службы
            var actionsPanel = new WrapPanel { Margin = new Thickness(0, 8, 0, 0) };
            var runners = new List<Action>();
            foreach (var act in s.Actions)
            {
                var btn = new Button
                {
                    Content = act.Label,
                    Style = (Style)FindResource("BtnPrimary"),
                    ToolTip = TooltipFor(act)
                };
                var a = act;
                var o = output;
                var p = pb;
                btn.Click += (_, __) => RunAction(a, o, p);
                actionsPanel.Children.Add(btn);
                runners.Add(() => RunAction(act, output, pb));
            }
            _tabActionRunners.Add(runners);
            if (s.Actions.Count == 0)
                actionsPanel.Children.Add(new TextBlock
                {
                    Text = "Нет действий для этой службы",
                    Foreground = new SolidColorBrush(Color.FromRgb(0x4A, 0x55, 0x68)),
                    FontSize = 11,
                    VerticalAlignment = VerticalAlignment.Center
                });

            // Кнопка принудительного запуска недельного цикла (замечание id=15):
            // занять юнит координации Konflikt (kf_claim). Добавляется кодом, если
            // карта служб ещё не содержит действия с этим юнитом.
            if (cycleUnit != null && !s.Actions.Any(ac =>
                    (ac.Target ?? "").IndexOf(cycleUnit, StringComparison.OrdinalIgnoreCase) >= 0))
            {
                var cycleBtn = new Button
                {
                    Content = "ЗАПУСТИТЬ ЦИКЛ",
                    Style = (Style)FindResource("BtnPrimary"),
                    ToolTip = $"Принудительно заявить недельный цикл службы «{s.Name}»: занять юнит {cycleUnit} в координации Konflikt (kf_claim). Если юнита ещё нет — он будет создан автоматически. Результат с кодом возврата показывается в панели вывода."
                };
                string cu = cycleUnit;
                var cout = output;
                var cpb = pb;
                cycleBtn.Click += (_, __) => RunCycleClaim(cu, s.Name, cout, cpb);
                RegisterName("BtnCycle_" + (s.Skill ?? s.Name), cycleBtn);
                actionsPanel.Children.Add(cycleBtn);
                runners.Add(() => RunCycleClaim(cu, s.Name, output, pb));
            }

            var actionsStack = new StackPanel();
            actionsStack.Children.Add(actionsPanel);
            actionsStack.Children.Add(pb);
            Grid.SetRow(actionsStack, 1);
            root.Children.Add(actionsStack);

            return new TabItem
            {
                Header = s.Name,
                Content = root,
                Style = tabStyle,
                ToolTip = $"Служба «{s.Name}» ({s.Alias}). {s.Purpose}"
            };
        }

        /// <summary>Подсказка для кнопки действия: из поля hint или по типу действия.</summary>
        private static string TooltipFor(ActionDef a)
        {
            if (!string.IsNullOrWhiteSpace(a.Hint)) return a.Hint!;
            return a.Kind switch
            {
                "cmd" => "Выполнить команду:\n" + a.Target,
                "open" => "Открыть папку или файл:\n" + a.Target,
                "app" => "Запустить приложение:\n" + a.Target,
                "docs" => "Открыть окно документов (таблица списка + таблица содержимого):\n" + a.Target,
                "table" => "Показать данные в отдельном окне-таблице:\n" + a.Target,
                _ => a.Label
            };
        }

        private void RunAction(ActionDef a, TextBox output, ProgressBar pb) => Safe("action_" + a.Label, () =>
        {
            output.Text = "> " + a.Label + "\r\n";
            TxtStatus.Text = "Выполняю: " + a.Label;
            Journal.Log("INFO", $"action label={a.Label} kind={a.Kind} target={a.Target}");

            if (a.Kind == "open")
            {
                // Замечание id=15: файлы .md/.html/.pdf (и каталоги с документами)
                // открываются предпросмотром — в окне «Документы» (рендер md),
                // а не внешним приложением Проводника.
                if (TryOpenPreview(a.Target, a.Label, output)) return;
                Process.Start(new ProcessStartInfo("explorer.exe", "\"" + a.Target + "\"")
                { UseShellExecute = true });
                Journal.Log("INFO", $"open_explorer path={a.Target}");
                output.Text += "Открыто (Проводник): " + a.Target;
                TxtStatus.Text = "Открыто: " + a.Label;
                return;
            }
            if (a.Kind == "app")
            {
                Process.Start(new ProcessStartInfo(a.Target) { UseShellExecute = true });
                output.Text += "Запущено: " + a.Target;
                TxtStatus.Text = "Запущено: " + a.Label;
                return;
            }
            if (a.Kind == "docs")
            {
                // Замечание 8 (23.10.2026): окно документов НЕ дочернее — перекрывается другими
                // окнами, показывается в панели задач (Owner не назначается, Topmost=False).
                OpenDocsWindow(a.Target, "Документы — " + a.Label, null);
                Journal.Log("INFO", $"open_docs path={a.Target}");
                output.Text += "Открыто окно документов: " + a.Target;
                TxtStatus.Text = "Открыто: " + a.Label;
                return;
            }
            if (a.Kind == "table")
            {
                OpenTableView(a, output);
                return;
            }

            // cmd — асинхронно, с полосой прогресса (долгие операции не подвешивают окно)
            output.Text += "Запуск (может занять время)…\r\n";
            pb.Visibility = Visibility.Visible;
            var psi = new ProcessStartInfo
            {
                FileName = "cmd.exe",
                Arguments = "/c " + a.Target,
                RedirectStandardOutput = true,
                RedirectStandardError = true,
                UseShellExecute = false,
                CreateNoWindow = true,
                StandardOutputEncoding = Encoding.UTF8,
                StandardErrorEncoding = Encoding.UTF8
            };
            string lbl = a.Label;
            var tb = output;
            var bar = pb;
            System.Threading.Tasks.Task.Run(() =>
            {
                int code = -1;
                string o1 = "", e1 = "";
                try
                {
                    using var p = Process.Start(psi);
                    if (p != null)
                    {
                        var so = p.StandardOutput.ReadToEndAsync();
                        var se = p.StandardError.ReadToEndAsync();
                        p.WaitForExit(600000);
                        o1 = so.Result;
                        e1 = se.Result;
                        code = p.ExitCode;
                    }
                }
                catch (Exception ex) { e1 = ex.Message; }
                Dispatcher.Invoke(() =>
                {
                    tb.Text += o1;
                    if (!string.IsNullOrEmpty(e1)) tb.Text += "\r\n[stderr]\r\n" + e1;
                    tb.Text += "\r\n[код " + code + "]";
                    bar.Visibility = Visibility.Collapsed;
                    TxtStatus.Text = "Готово: " + lbl + " (код " + code + ")";
                    Journal.Log("INFO", $"action_done label={lbl} exit={code}");
                });
            });
        });

        /// <summary>Открыть окно «Документы» (СТАНДАРТ-ДОКУМЕНТ-1). Owner не назначается,
        /// окно закрывается вместе с главным ДО.</summary>
        private void OpenDocsWindow(string root, string title, string? preselectPath)
        {
            var w = new DocViewerWindow(root, title, preselectPath);
            Closed += (_, __) => { try { w.Close(); } catch { } };
            w.Show();
        }

        /// <summary>Файлы .md/.html/.pdf (и каталоги с документами) открываются
        /// предпросмотром в окне «Документы» с предвыбранным документом (замечание id=15).
        /// Возвращает true, если открыт предпросмотр (тогда Проводник не используется).</summary>
        private bool TryOpenPreview(string target, string label, TextBox output)
        {
            try
            {
                string ext = Path.GetExtension(target).ToLowerInvariant();
                bool docFile = ext == ".md" || ext == ".html" || ext == ".pdf";
                if (File.Exists(target) && docFile)
                {
                    string dir = Path.GetDirectoryName(target) ?? "";
                    if (string.IsNullOrEmpty(dir)) dir = target;
                    OpenDocsWindow(dir, "Документы — " + label, target);
                    Journal.Log("INFO", $"open_preview file={target}");
                    output.Text += "Открыт предпросмотр (окно «Документы»): " + target;
                    TxtStatus.Text = "Предпросмотр: " + label;
                    return true;
                }
                if (Directory.Exists(target) && ContainsDocuments(target))
                {
                    OpenDocsWindow(target, "Документы — " + label, null);
                    Journal.Log("INFO", $"open_preview dir={target}");
                    output.Text += "Открыт предпросмотр (окно «Документы»): " + target;
                    TxtStatus.Text = "Предпросмотр: " + label;
                    return true;
                }
            }
            catch (Exception ex)
            {
                Journal.Log("ERROR", $"open_preview path={target} error={ex.Message}");
            }
            return false;
        }

        /// <summary>Есть ли в каталоге (ограниченно-рекурсивно) документы .md/.html/.pdf.</summary>
        private static bool ContainsDocuments(string dir)
        {
            try
            {
                int scanned = 0;
                foreach (var f in Directory.EnumerateFiles(dir, "*.*", SearchOption.AllDirectories))
                {
                    if (++scanned > 5000) break;
                    string e = Path.GetExtension(f).ToLowerInvariant();
                    if (e == ".md" || e == ".html" || e == ".pdf") return true;
                }
            }
            catch { }
            return false;
        }

        /// <summary>Юнит недельного цикла службы — по полю skill карты служб.</summary>
        private static string? CycleUnitFor(SvcCard s) => s.Skill switch
        {
            "razvedka" => "razvedka_weekly",
            "analitika" => "analitika_weekly",
            _ => null
        };

        /// <summary>Команда занятия юнита недельного цикла (хелпер cycle_claim.py рядом с exe).</summary>
        private static string CycleClaimCommand(string unit) =>
            "python \"" + CyclePaths.HelperClaim + "\" " + unit + " --project prod --actor govtpult";

        /// <summary>Кнопка «ЗАПУСТИТЬ ЦИКЛ»: занять юнит координации и показать результат.</summary>
        private void RunCycleClaim(string unit, string service, TextBox output, ProgressBar pb) =>
            Safe("cycle_claim_" + unit, () =>
        {
            output.Text = "> Запуск недельного цикла службы «" + service + "» (юнит " + unit + ")\r\n";
            TxtStatus.Text = "Запускаю цикл: " + service;
            Journal.Log("INFO", $"cycle_claim unit={unit} service={service}");
            pb.Visibility = Visibility.Visible;
            string outp = RunCaptureEx(CycleClaimCommand(unit), out int code);
            pb.Visibility = Visibility.Collapsed;
            output.Text += outp;
            output.Text += "\r\n[код " + code + (code == 0 ? " — цикл заявлен" : " — отказ координации") + "]\r\n";
            TxtStatus.Text = "Цикл «" + service + "»: код " + code;
            Journal.Log(code == 0 ? "INFO" : "ERROR", $"cycle_claim_done unit={unit} exit={code}");
            RefreshCycleViews();
        });

        /// <summary>Текст блока фактов недельного цикла для таба службы.</summary>
        private static string BuildCycleInfo(string unit, string service)
        {
            var sb = new StringBuilder();
            sb.AppendLine("НЕДЕЛЬНЫЙ ЦИКЛ СЛУЖБЫ «" + service + "»");
            sb.AppendLine("Юнит координации: " + unit);
            sb.AppendLine("Запуск: кнопкой «ЗАПУСТИТЬ ЦИКЛ» (занятие юнита kf_claim) либо по заявке GOVT.");
            var st = CycleStore.Load();
            st.Cycles.TryGetValue(unit, out var e);
            string lastRun = (e == null || string.IsNullOrWhiteSpace(e.LastRun)) ? "не запускалась" : e.LastRun!;
            string result = (e == null || string.IsNullOrWhiteSpace(e.Result)) ? "нет данных (цикл не проводился)" : e.Result;
            sb.AppendLine("Запуск (последний): " + lastRun);
            sb.AppendLine("Результат: " + result);
            if (e != null && e.Facts.Count > 0)
            {
                sb.AppendLine("Факты цикла:");
                foreach (var f in e.Facts)
                    sb.AppendLine("  " + (string.IsNullOrWhiteSpace(f.Label) ? "Факт" : f.Label) + ": " + f.Value);
            }
            if (e != null && !string.IsNullOrWhiteSpace(e.Notes)) sb.AppendLine("Заметки: " + e.Notes);
            string? log = CycleStore.LastLogLine(unit);
            if (!string.IsNullOrWhiteSpace(log)) sb.AppendLine("Последнее событие журнала цикла: " + log);
            sb.AppendLine("Источник: " + CyclePaths.StateFile + " | журнал: " + CyclePaths.LogFile);
            return sb.ToString();
        }

        /// <summary>Перечитать состояние цикла и обновить блоки в табах служб.</summary>
        private void RefreshCycleViews()
        {
            foreach (var v in _cycleViews)
                try { v.Box.Text = BuildCycleInfo(v.Unit, v.Service); } catch { }
        }

        /// <summary>Инвариант замечания id=15: в блоке данных цикла есть юнит, «Запуск»,
        /// «Результат» и ссылка на источник (cycle-state.json).</summary>
        public bool CycleDataOk(string unit, out string detail)
        {
            var v = _cycleViews.FirstOrDefault(x => string.Equals(x.Unit, unit, StringComparison.OrdinalIgnoreCase));
            if (v == null) { detail = "нет блока данных цикла для юнита " + unit; return false; }
            string t = v.Box.Text ?? "";
            bool hasUnit = t.IndexOf(unit, StringComparison.Ordinal) >= 0;
            bool hasRun = t.IndexOf("Запуск", StringComparison.Ordinal) >= 0;
            bool hasResult = t.IndexOf("Результат", StringComparison.Ordinal) >= 0;
            bool hasSource = t.IndexOf("cycle-state.json", StringComparison.Ordinal) >= 0;
            bool ok = hasUnit && hasRun && hasResult && hasSource;
            detail = $"блок цикла {unit}: юнит={hasUnit}, запуск={hasRun}, результат={hasResult}, источник={hasSource}";
            return ok;
        }

        /// <summary>Инвариант замечания id=15: md-цель открыта предпросмотром (окно
        /// «Документы»), а не Проводником (в журнале есть open_preview и нет позднего open_explorer).</summary>
        public bool OpenPreviewOk(out string detail)
        {
            var dv = FindDocViewer();
            string path = Journal.CurrentPath ?? "";
            string txt = (path.Length > 0 && File.Exists(path)) ? File.ReadAllText(path) : "";
            int iPreview = txt.LastIndexOf("open_preview", StringComparison.Ordinal);
            int iExplorer = txt.LastIndexOf("open_explorer", StringComparison.Ordinal);
            bool preview = iPreview >= 0 && iPreview > iExplorer;
            bool ok = dv != null && preview;
            detail = ok
                ? "md-цель открыта предпросмотром (окно «Документы»); Проводник не использован"
                : $"предпросмотр={preview}, окно «Документы»={(dv != null)}";
            return ok;
        }

        private static string Shorten(string s)
        {
            s = (s ?? "").Replace("\r", " ").Replace("\n", " ").Trim();
            return s.Length > 300 ? s.Substring(0, 300) + "…" : s;
        }

        /// <summary>Действие «table»: выполнить команду и показать её вывод в окне-таблице.</summary>
        private void OpenTableView(ActionDef a, TextBox output)
        {
            string text = RunCapture(a.Target);
            var dt = TryParseJsonToTable(text);
            if (dt == null)
            {
                dt = new DataTable();
                dt.Columns.Add("Значение");
                foreach (var line in text.Replace("\r\n", "\n").Split('\n'))
                    dt.Rows.Add(line.TrimEnd());
            }
            var w = new TableWindow(a.Label, a.Label + " — " + a.Target, dt) { Owner = this };
            w.Show();
            output.Text += "Открыто окно-таблица: " + a.Label;
            TxtStatus.Text = "Открыто: " + a.Label;
        }

        private static string RunCapture(string target) => RunCaptureEx(target, out _);

        /// <summary>Выполнить команду cmd.exe и вернуть вывод вместе с кодом возврата.</summary>
        private static string RunCaptureEx(string target, out int code)
        {
            code = -1;
            try
            {
                var psi = new ProcessStartInfo
                {
                    FileName = "cmd.exe",
                    Arguments = "/c " + target,
                    RedirectStandardOutput = true,
                    RedirectStandardError = true,
                    UseShellExecute = false,
                    CreateNoWindow = true,
                    StandardOutputEncoding = Encoding.UTF8,
                    StandardErrorEncoding = Encoding.UTF8
                };
                using var p = Process.Start(psi);
                if (p == null) return "";
                var so = p.StandardOutput.ReadToEndAsync();
                var se = p.StandardError.ReadToEndAsync();
                p.WaitForExit(120000);
                code = p.ExitCode;
                string o = so.Result;
                if (!string.IsNullOrEmpty(se.Result)) o += "\r\n[stderr]\r\n" + se.Result;
                return o;
            }
            catch (Exception ex) { return "Ошибка: " + ex.Message; }
        }

        /// <summary>Пытается превратить JSON в таблицу (первый массив объектов верхнего уровня).</summary>
        private static DataTable? TryParseJsonToTable(string json)
        {
            try
            {
                using var doc = JsonDocument.Parse(json);
                if (doc.RootElement.ValueKind != JsonValueKind.Object) return null;
                foreach (var prop in doc.RootElement.EnumerateObject())
                {
                    if (prop.Value.ValueKind != JsonValueKind.Array || prop.Value.GetArrayLength() == 0) continue;
                    var first = prop.Value.EnumerateArray().First();
                    if (first.ValueKind != JsonValueKind.Object) continue;
                    var dt = new DataTable();
                    var cols = new List<string>();
                    foreach (var f in first.EnumerateObject()) { cols.Add(f.Name); dt.Columns.Add(f.Name); }
                    foreach (var el in prop.Value.EnumerateArray())
                    {
                        var row = dt.NewRow();
                        foreach (var c in cols)
                            row[c] = el.TryGetProperty(c, out var v) ? JsonToStr(v) : "";
                        dt.Rows.Add(row);
                    }
                    return dt;
                }
            }
            catch { }
            return null;
        }

        private static string JsonToStr(JsonElement e) => e.ValueKind switch
        {
            JsonValueKind.String => e.GetString() ?? "",
            JsonValueKind.Number => e.GetRawText(),
            JsonValueKind.True => "да",
            JsonValueKind.False => "нет",
            JsonValueKind.Null => "",
            JsonValueKind.Array => string.Join(", ", e.EnumerateArray().Select(JsonToStr)),
            JsonValueKind.Object => string.Join("; ", e.EnumerateObject().Select(p => p.Name + "=" + JsonToStr(p.Value))),
            _ => ""
        };

        private static string BuildCard(SvcCard s)
        {
            var sb = new StringBuilder();
            sb.AppendLine($"СЛУЖБА: {s.Name} ({s.Alias})");
            sb.AppendLine($"Статус: {s.Status}    Отчёт: {s.LastReport ?? "—"}");
            sb.AppendLine();
            sb.AppendLine("НАЗНАЧЕНИЕ (обоснование необходимости):");
            sb.AppendLine(s.Purpose);
            sb.AppendLine();
            sb.AppendLine("ЗОНА:");
            foreach (var z in s.Zone) sb.AppendLine("  " + z);
            sb.AppendLine();
            sb.AppendLine("СОСТАВ: " + string.Join(", ", s.Components));
            if (!string.IsNullOrEmpty(s.Skill)) sb.AppendLine("СКИЛЛ: " + s.Skill);
            sb.AppendLine();
            sb.AppendLine("БАГИ:");
            foreach (var b in s.Bugs.Count > 0 ? s.Bugs : new List<string> { "нет" })
                sb.AppendLine("  - " + b);
            sb.AppendLine("ПЛАНЫ:");
            foreach (var p in s.Plans.Count > 0 ? s.Plans : new List<string> { "нет" })
                sb.AppendLine("  - " + p);
            sb.AppendLine("ЭФФЕКТИВНОСТЬ (метрики):");
            sb.AppendLine("  " + JsonSerializer.Serialize(s.Metrics, JsonOpt.O));
            return sb.ToString();
        }

        /// <summary>ОБР-готовность: любая ошибка обработчика пишется в журнал уровнем ERROR.</summary>
        private void Safe(string ev, Action act)
        {
            try { act(); }
            catch (Exception ex)
            {
                Journal.Log("ERROR", $"ev={ev} error={ex.Message}");
                if (TxtStatus != null) TxtStatus.Text = "Ошибка: " + ex.Message;
            }
        }

        // ---------- Шапка окна (безрамочный режим) ----------

        private void TitleBar_MouseDown(object sender, MouseButtonEventArgs e)
        {
            if (e.ClickCount == 2) { ToggleMax(); return; }
            if (e.LeftButton == MouseButtonState.Pressed)
            {
                try { DragMove(); } catch { }
            }
        }

        private void BtnMin_Click(object sender, RoutedEventArgs e) =>
            WindowState = WindowState.Minimized;

        private void BtnMax_Click(object sender, RoutedEventArgs e) => ToggleMax();

        private void BtnClose_Click(object sender, RoutedEventArgs e) => Close();

        private void ToggleMax() =>
            WindowState = WindowState == WindowState.Maximized
                ? WindowState.Normal : WindowState.Maximized;

        // ---------- Окно: скругление краёв (эталон Show-Appl2Standard) ----------

        [DllImport("gdi32.dll")]
        private static extern IntPtr CreateRoundRectRgn(int nLeftRect, int nTopRect,
            int nRightRect, int nBottomRect, int nWidthEllipse, int nHeightEllipse);
        [DllImport("user32.dll")]
        private static extern int SetWindowRgn(IntPtr hWnd, IntPtr hRgn, bool bRedraw);
        [DllImport("gdi32.dll")]
        private static extern bool DeleteObject(IntPtr hObject);

        private void Window_Loaded(object sender, RoutedEventArgs e)
        {
            Journal.Log("INFO", "window_loaded");
            ApplyRoundedRegion();
            RefreshRunnerStatus();
            RefreshCycleViews();
            if (_autoTestCommands.Count > 0)
            {
                Journal.Log("AUTOTEST", $"loaded {_autoTestCommands.Count} commands");
                var t = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(500) };
                t.Tick += (s, ev) => { t.Stop(); RunAutoTestCommand(); };
                t.Start();
            }
        }

        private void Window_SizeChanged(object sender, SizeChangedEventArgs e)
        {
            ApplyRoundedRegion();
        }

        private void ApplyRoundedRegion()
        {
            try
            {
                IntPtr hwnd = new WindowInteropHelper(this).Handle;
                if (hwnd == IntPtr.Zero) return;
                IntPtr hRgn = CreateRoundRectRgn(0, 0,
                    (int)ActualWidth + 1, (int)ActualHeight + 1, 36, 36);
                if (hRgn == IntPtr.Zero) return;
                // Регион, принятый SetWindowRgn, ПЕРЕХОДИТ В СОБСТВЕННОСТЬ СИСТЕМЫ.
                // DeleteObject после успешного вызова освобождал регион, и окно снова
                // рисовалось прямоугольником (видны квадратные углы). Освобождаем регион
                // только при отказе SetWindowRgn (замечание 4, 23.10.2026).
                if (SetWindowRgn(hwnd, hRgn, true) == 0)
                    DeleteObject(hRgn);
            }
            catch (Exception ex)
            {
                Journal.Log("ERROR", $"apply_rounded_region error={ex.Message}");
            }
        }

        // ---------- Окно: изменение размера с любого края/угла (эталон Show-Appl2Standard) ----------

        private const int RESIZE_MARGIN = 8;
        private const int WM_NCHITTEST = 0x0084;
        private const int HTLEFT = 10, HTRIGHT = 11, HTTOP = 12, HTTOPLEFT = 13,
            HTTOPRIGHT = 14, HTBOTTOM = 15, HTBOTTOMLEFT = 16, HTBOTTOMRIGHT = 17;

        protected override void OnSourceInitialized(EventArgs e)
        {
            base.OnSourceInitialized(e);
            if (PresentationSource.FromVisual(this) is HwndSource src)
                src.AddHook(WndProc);
        }

        private IntPtr WndProc(IntPtr hwnd, int msg, IntPtr wParam, IntPtr lParam, ref bool handled)
        {
            if (msg == WM_NCHITTEST && WindowState == WindowState.Normal)
            {
                int x = (int)(lParam.ToInt64() & 0xFFFF);
                int y = (int)((lParam.ToInt64() >> 16) & 0xFFFF);
                Point p = PointFromScreen(new Point(x, y));
                double w = ActualWidth, h = ActualHeight;
                int m = RESIZE_MARGIN;
                bool onLeft = p.X < m, onRight = p.X > w - m;
                bool onTop = p.Y < m, onBottom = p.Y > h - m;
                if (onTop && onLeft) { handled = true; return (IntPtr)HTTOPLEFT; }
                if (onTop && onRight) { handled = true; return (IntPtr)HTTOPRIGHT; }
                if (onBottom && onLeft) { handled = true; return (IntPtr)HTBOTTOMLEFT; }
                if (onBottom && onRight) { handled = true; return (IntPtr)HTBOTTOMRIGHT; }
                if (onLeft) { handled = true; return (IntPtr)HTLEFT; }
                if (onRight) { handled = true; return (IntPtr)HTRIGHT; }
                if (onTop) { handled = true; return (IntPtr)HTTOP; }
                if (onBottom) { handled = true; return (IntPtr)HTBOTTOM; }
            }
            return IntPtr.Zero;
        }

        // ---------- Автотест: движок сценариев (СТАНДАРТ2 §9) ----------

        private static void ParseAutoTestArgs()
        {
            var args = Environment.GetCommandLineArgs();
            for (int i = 1; i < args.Length; i++)
            {
                if (args[i] == "--autotest" && i + 1 < args.Length)
                {
                    string f = args[i + 1];
                    try
                    {
                        if (File.Exists(f))
                        {
                            _autoTestCommands = File.ReadAllLines(f).ToList();
                            _exitAfterAutoTest = true;
                        }
                    }
                    catch { }
                }
            }
        }

        private void RunAutoTestCommand()
        {
            if (_autoTestCmdIndex >= _autoTestCommands.Count) return;
            string line = _autoTestCommands[_autoTestCmdIndex++].Trim();
            if (line.Length == 0 || line.StartsWith("#")) { Next(); return; }
            Journal.Log("AUTOTEST", $"CMD[{_autoTestCmdIndex - 1}]: {line}");
            var parts = line.Split(new[] { ' ' }, 2);
            string cmd = parts[0].ToLowerInvariant();
            string arg = parts.Length > 1 ? parts[1].Trim() : "";
            try
            {
                if (cmd.StartsWith("assert_")) DoAssert(cmd, arg);
                else
                {
                    switch (cmd)
                    {
                        case "select_tab":
                            if (int.TryParse(arg, out int ti) && ti >= 0 && ti < MainTabs.Items.Count)
                                MainTabs.SelectedIndex = ti;
                            else { _autoTestFailures++; Journal.Log("ERROR", $"select_tab: нет вкладки {arg}"); }
                            break;
                        case "run_action":
                            {
                                var aa = arg.Split(' ');
                                if (aa.Length == 2 && int.TryParse(aa[0], out int t2) && int.TryParse(aa[1], out int a2)
                                    && t2 >= 0 && t2 < _tabActionRunners.Count
                                    && a2 >= 0 && a2 < _tabActionRunners[t2].Count)
                                    _tabActionRunners[t2][a2]();
                                else { _autoTestFailures++; Journal.Log("ERROR", $"run_action: нет действия {arg}"); }
                            }
                            break;
                        case "close": Close(); return;
                        case "click":
                            if (FindName(arg) is Button b)
                                b.RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
                            else { _autoTestFailures++; Journal.Log("ERROR", $"click: нет кнопки {arg}"); }
                            break;
                        case "press_cycle":
                            // Нажать кнопку недельного цикла по skill службы (razvedka/analitika).
                            if (FindName("BtnCycle_" + arg) is Button cbtn)
                                cbtn.RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
                            else { _autoTestFailures++; Journal.Log("ERROR", $"press_cycle: нет кнопки цикла {arg}"); }
                            break;
                        case "wait":
                            if (int.TryParse(arg, out int ms)) System.Threading.Thread.Sleep(ms);
                            break;
                        case "log": Journal.Log("AUTOTEST", arg); break;
                        case "set_text":
                            {
                                var kv = arg.Split(new[] { '=' }, 2);
                                if (FindName(kv[0].Trim()) is TextBox tb)
                                    tb.Text = kv.Length > 1 ? kv[1] : "";
                                else { _autoTestFailures++; Journal.Log("ERROR", $"set_text: нет поля {kv[0]}"); }
                            }
                            break;
                        case "move":
                            {
                                var p = arg.Split(',');
                                if (p.Length == 2 && int.TryParse(p[0], out int x) && int.TryParse(p[1], out int y))
                                { Left = x; Top = y; }
                            }
                            break;
                        case "doc_tab":
                            {
                                var dv = FindDocViewer();
                                if (dv == null) { _autoTestFailures++; Journal.Log("ERROR", "doc_tab: окно документов не открыто"); }
                                else dv.AutotestSelectTab(arg);
                            }
                            break;
                        case "doc_search":
                            {
                                var dv = FindDocViewer();
                                if (dv == null) { _autoTestFailures++; Journal.Log("ERROR", "doc_search: окно документов не открыто"); }
                                else dv.AutotestSearch(arg);
                            }
                            break;
                        case "doc_search_title":
                            {
                                var dv = FindDocViewer();
                                if (dv == null) { _autoTestFailures++; Journal.Log("ERROR", "doc_search_title: окно документов не открыто"); }
                                else Journal.Log("AUTOTEST", "doc_search_title q=" + dv.AutotestSearchTitle());
                            }
                            break;
                        case "doc_filter":
                            {
                                var dv = FindDocViewer();
                                if (dv == null) { _autoTestFailures++; Journal.Log("ERROR", "doc_filter: окно документов не открыто"); }
                                else dv.AutotestFilter(arg);
                            }
                            break;
                        case "doc_diag":
                            {
                                var dv = FindDocViewer();
                                if (dv == null) { _autoTestFailures++; Journal.Log("ERROR", "doc_diag: окно документов не открыто"); }
                                else
                                {
                                    var task = dv.DiagnoseAsync();
                                    task.ContinueWith(t => Journal.Log("AUTOTEST",
                                        "doc_diag " + (t.IsFaulted
                                            ? "ERR " + t.Exception?.GetBaseException().Message
                                            : t.Result)));
                                }
                            }
                            break;
                        case "resize":
                            {
                                var wh = arg.Split(',');
                                if (wh.Length == 2 && double.TryParse(wh[0], out double w)
                                    && double.TryParse(wh[1], out double h))
                                { Width = w; Height = h; }
                            }
                            break;
                        default:
                            _autoTestFailures++;
                            Journal.Log("ERROR", $"неизвестная команда: {cmd}");
                            break;
                    }
                }
            }
            catch (Exception ex) { _autoTestFailures++; Journal.Log("ERROR", $"CMD failed: {ex.Message}"); }
            Next();
        }

        private void DoAssert(string kind, string arg)
        {
            bool ok; string detail;
            switch (kind)
            {
                case "assert_visible":
                    {
                        var el = FindName(arg) as UIElement;
                        ok = el != null && el.Visibility == Visibility.Visible;
                        detail = $"видимость {arg}";
                    }
                    break;
                case "assert_text":
                    {
                        var kv = arg.Split(new[] { '=' }, 2);
                        string nm = kv[0].Trim(), want = kv.Length > 1 ? kv[1] : "";
                        string got = ControlText(FindName(nm));
                        ok = got == want;
                        detail = $"текст {nm}='{got}' (ожидалось '{want}')";
                    }
                    break;
                case "assert_log":
                    {
                        var kv = arg.Split(new[] { '=' }, 2);
                        string lvl = kv[0].Trim().ToUpperInvariant(), needle = kv.Length > 1 ? kv[1] : "";
                        string path = Journal.CurrentPath ?? "";
                        string txt = (path.Length > 0 && File.Exists(path)) ? File.ReadAllText(path) : "";
                        ok = txt.Contains($"[{lvl}]") && txt.Contains(needle);
                        detail = $"журнал {lvl}={needle}";
                    }
                    break;
                case "assert_file":
                    ok = File.Exists(arg);
                    detail = $"файл {arg}";
                    break;
                case "assert_owned_windows":
                    {
                        int n = OwnedWindows.Count;
                        ok = n == int.Parse(arg);
                        detail = $"дочерних окон {n} (ожидалось {arg})";
                    }
                    break;
                case "assert_any_element":
                    {
                        var el = FindInAnyWindow(arg) as UIElement;
                        ok = el != null && el.Visibility == Visibility.Visible;
                        detail = $"элемент {arg} в любом открытом окне";
                    }
                    break;
                case "assert_any_text":
                    {
                        var kv = arg.Split(new[] { '=' }, 2);
                        string nm = kv[0].Trim(), want = kv.Length > 1 ? kv[1] : "";
                        string got = ControlText(FindInAnyWindow(nm));
                        ok = got == want;
                        detail = $"текст {nm}='{got}' (ожидалось '{want}')";
                    }
                    break;
                case "assert_doc_tabs":
                    {
                        var dv = FindDocViewer();
                        if (dv == null) { ok = false; detail = "окно документов не открыто"; }
                        else { ok = dv.TabsMatchFormats(out detail); }
                    }
                    break;
                case "assert_doc_instant":
                    {
                        var dv = FindDocViewer();
                        if (dv == null) { ok = false; detail = "окно документов не открыто"; }
                        else { ok = dv.InstantViewOk(out detail); }
                    }
                    break;
                case "assert_doc_rules":
                    {
                        var dv = FindDocViewer();
                        if (dv == null) { ok = false; detail = "окно документов не открыто"; }
                        else { ok = dv.TabRulesOk(out detail); }
                    }
                    break;
                case "assert_doc_search":
                    {
                        var dv = FindDocViewer();
                        string info = dv?.SearchInfo ?? "";
                        ok = dv != null && info.IndexOf(arg, StringComparison.OrdinalIgnoreCase) >= 0;
                        detail = $"строка поиска «{info}» (ожидалось вхождение «{arg}»)";
                    }
                    break;
                case "assert_doc_filter":
                    {
                        var dv = FindDocViewer();
                        int n = dv?.FilteredCount ?? -1;
                        int want = int.Parse(arg);
                        ok = want == 0 ? n == 0 : n >= want;
                        detail = $"после фильтра строк {n} (ожидалось {(want == 0 ? "0" : "не менее " + want)})";
                    }
                    break;
                case "assert_doc_rounded":
                    {
                        // Замечание 1 (23.10.2026): окно документов физически скруглено (регион окна),
                        // а не только овальная рамка Border.
                        var dv = FindDocViewer();
                        if (dv == null) { ok = false; detail = "окно документов не открыто"; }
                        else { ok = dv.RoundedWindowOk(out detail); }
                    }
                    break;
                case "assert_doc_mirror":
                    {
                        // Замечание 2 (23.10.2026): контекст поиска из левой панели всегда
                        // переносится в правую (старый контекст стирается).
                        var dv = FindDocViewer();
                        if (dv == null) { ok = false; detail = "окно документов не открыто"; }
                        else { ok = dv.MirrorSearchOk(out detail); }
                    }
                    break;
                case "assert_doc_leftsearch":
                    {
                        // Замечание 3 (23.10.2026): поиск в левой панели идёт по всему тексту
                        // документа, а не только по наименованию.
                        var dv = FindDocViewer();
                        if (dv == null) { ok = false; detail = "окно документов не открыто"; }
                        else { ok = dv.LeftSearchByContentOk(out detail); }
                    }
                    break;
                case "assert_task_cell_copy":
                    // Замечание 1 (23.10.2026): текст замечания в таблице можно выделять/копировать.
                    ok = RemarkCellCopyOk(out detail);
                    break;
                case "assert_table_colors":
                    // Замечание 4 (23.10.2026): текущая строка и выделение мышью — по СТАНДАРТ2 §8.
                    ok = TableSelectionColorsOk(out detail);
                    break;
                case "assert_grid_copy":
                    // Замечание 14 (24.10.2026): в таблицах можно выделять несколько полей
                    // (ячеек) в разных строках и копировать выделенное.
                    ok = GridCopyEnabledOk(out detail);
                    break;
                case "assert_grid_cells_copy":
                    // Замечание 14: текст любой ячейки таблицы можно выделять и копировать.
                    ok = GridCellsCopyOk(out detail);
                    break;
                case "assert_fields_copy":
                    // Замечание 14: любой информационный текст — копируемое поле.
                    ok = FieldsCopyOk(out detail);
                    break;
                case "assert_cycle_data":
                    // Замечание id=15: блок данных недельного цикла содержит юнит,
                    // «Запуск», «Результат» и источник (cycle-state.json).
                    ok = CycleDataOk(arg.Trim(), out detail);
                    break;
                case "assert_cycle_claim":
                    // Замечание id=15: принудительный запуск цикла — занятие юнита (код 0).
                    {
                        string unit = arg.Trim();
                        string outp = RunCaptureEx(CycleClaimCommand(unit), out int code);
                        ok = code == 0 && outp.IndexOf("\"ok\": true", StringComparison.Ordinal) >= 0;
                        detail = $"запуск цикла {unit}: код {code}; {Shorten(outp)}";
                    }
                    break;
                case "assert_open_preview":
                    // Замечание id=15: md-цель открывается предпросмотром, а не Проводником.
                    ok = OpenPreviewOk(out detail);
                    break;
                case "assert_exit":
                    _expectedExit = int.Parse(arg);
                    ok = true;
                    detail = $"ожидаемый код выхода {_expectedExit}";
                    break;
                default:
                    ok = false;
                    detail = "неизвестная проверка";
                    break;
            }
            if (!ok) _autoTestFailures++;
            _trace.Add($"{(ok ? "OK" : "FAIL")} {kind} {arg} :: {detail}");
            Journal.Log(ok ? "AUTOTEST" : "ERROR", $"{(ok ? "OK" : "FAIL")} {kind}: {detail}");
        }

        private static string ControlText(object? o) => o switch
        {
            TextBlock tb => tb.Text,
            TextBox tx => tx.Text,
            ComboBox cb => cb.SelectedItem?.ToString() ?? "",
            CheckBox ch => ch.IsChecked == true ? "true" : "false",
            _ => ""
        };

        /// <summary>Поиск элемента по имени во всех открытых окнах (для проверок дочерних ДО).</summary>
        private static object? FindInAnyWindow(string name)
        {
            foreach (Window w in Application.Current.Windows)
            {
                if (w == null) continue;
                var o = w.FindName(name);
                if (o != null) return o;
            }
            return null;
        }

        private static DocViewerWindow? FindDocViewer()
        {
            foreach (Window w in Application.Current.Windows)
                if (w is DocViewerWindow dv) return dv;
            return null;
        }

        private void Next()
        {
            if (_autoTestCmdIndex < _autoTestCommands.Count)
            {
                var t = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(300) };
                t.Tick += (s, e) => { t.Stop(); RunAutoTestCommand(); };
                t.Start();
            }
            else FinishAutoTest();
        }

        private void FinishAutoTest()
        {
            Journal.Log("AUTOTEST", "all commands done");
            WriteAutoTestTrace();
            int rc = _autoTestFailures > 0 ? 1 : 0;
            if (_expectedExit >= 0 && rc != _expectedExit)
            {
                Journal.Log("ERROR", $"ожидался код выхода {_expectedExit}, получен {rc}");
                rc = 1;
            }
            if (_exitAfterAutoTest)
            {
                var t = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(500) };
                t.Tick += (s, e) => { t.Stop(); Application.Current.Shutdown(rc); };
                t.Start();
            }
        }

        private void WriteAutoTestTrace()
        {
            try
            {
                Directory.CreateDirectory(Journal.LogDir);
                string tp = Path.Combine(Journal.LogDir, "autotest_trace.json");
                var obj = new
                {
                    do_name = App.DoName,
                    journal = Journal.CurrentPath ?? "",
                    steps = _autoTestCommands.Count,
                    failed = _autoTestFailures,
                    at = DateTime.Now.ToString("s"),
                    results = _trace
                };
                File.WriteAllText(tp, JsonSerializer.Serialize(obj, JsonOpt.O));
                Journal.Log("AUTOTEST", $"trace: {tp} | failures: {_autoTestFailures}");
            }
            catch (Exception ex) { Journal.Log("ERROR", $"trace: {ex.Message}"); }
        }

        // ---------- Мои задания ----------

        private int NextId()
        {
            int m = 0;
            foreach (var t in _tasks) m = Math.Max(m, t.Id);
            foreach (var t in _archive) m = Math.Max(m, t.Id);
            return m + 1;
        }

        private void BtnAddTask_Click(object sender, RoutedEventArgs e) => Safe("btn_add_task", () =>
        {
            string text = TxtRemark.Text.Trim();
            if (string.IsNullOrEmpty(text)) return;
            var t = new TaskItem
            {
                Id = NextId(),
                Ts = DateTime.Now.ToString("yyyy-MM-dd HH:mm"),
                Text = text,
                Status = "Принято"
            };
            t.History.Add(new HistoryItem
            {
                Ts = DateTime.Now.ToString("yyyy-MM-dd HH:mm"),
                Status = "Принято"
            });
            _tasks.Add(t);
            TaskStore.Save(TaskStore.TasksFile, _tasks.ToList());
            TxtRemark.Clear();
            TxtStatus.Text = "Замечание добавлено";
            Journal.Log("INFO", $"task_added id={t.Id} text={text}");
        });

        private void BtnUpdateTask_Click(object sender, RoutedEventArgs e) => Safe("btn_update_task", () =>
        {
            // Замечание id=14: статус меняется сразу у НЕСКОЛЬКИХ выделенных заданий.
            // Выделение — ячейками (GridCopy: SelectionUnit=CellOrRowHeader) или целыми
            // строками (клик по заголовку строки); собираем уникальные задания.
            var targets = new List<TaskItem>();
            foreach (var c in GridTasks.SelectedCells)
                if (c.Item is TaskItem ti && !targets.Contains(ti)) targets.Add(ti);
            foreach (var o in GridTasks.SelectedItems)
                if (o is TaskItem ti2 && !targets.Contains(ti2)) targets.Add(ti2);
            if (targets.Count == 0 && GridTasks.SelectedItem is TaskItem cur) targets.Add(cur);
            if (targets.Count == 0)
            {
                TxtStatus.Text = "Не выбрано ни одного задания";
                return;
            }

            string? st = CmbStatus.SelectedItem as string;
            string? sv = CmbService.SelectedItem as string;
            if (st == null && sv == null)
            {
                TxtStatus.Text = "Не выбран статус или служба";
                return;
            }

            string ts = DateTime.Now.ToString("yyyy-MM-dd HH:mm");
            foreach (var t in targets)
            {
                if (sv != null) t.Service = sv;
                if (st != null)
                {
                    t.Status = st;
                    t.History.Add(new HistoryItem { Ts = ts, Status = st, Service = t.Service });
                }
            }
            TaskStore.Save(TaskStore.TasksFile, _tasks.ToList());
            GridTasks.Items.Refresh();
            TxtStatus.Text = $"Статус обновлён у заданий: {targets.Count}";
            Journal.Log("INFO",
                $"task_update ids=[{string.Join(",", targets.Select(x => x.Id))}] status={st} service={sv}");
        });

        private void BtnArchive_Click(object sender, RoutedEventArgs e) => Safe("btn_archive", () =>
        {
            var closed = _tasks.Where(t => t.Status == "Закрыто").ToList();
            foreach (var t in closed)
            {
                _tasks.Remove(t);
                _archive.Add(t);
            }
            TaskStore.Save(TaskStore.TasksFile, _tasks.ToList());
            TaskStore.Save(TaskStore.ArchiveFile, _archive.ToList());
            TxtStatus.Text = $"Архивировано: {closed.Count}";
            Journal.Log("INFO", $"tasks_archived count={closed.Count}");
        });

        /// <summary>Инвариант замечания 1 (23.10.2026): текст замечания в таблице «Мои задания»
        /// можно выделять и копировать (полностью или частично) — ячейка «Замечание» построена
        /// на поле ввода (TextBox) только для чтения, а не на текстовом столбце DataGrid.</summary>
        public bool RemarkCellCopyOk(out string detail)
        {
            foreach (var col in GridTasks.Columns)
            {
                if (col is DataGridTemplateColumn tc &&
                    string.Equals(tc.Header as string, "Замечание", StringComparison.Ordinal))
                {
                    object? content = tc.CellTemplate?.LoadContent();
                    bool ok = content is TextBox tb && tb.IsReadOnly;
                    detail = ok
                        ? "ячейка «Замечание» — поле только для чтения: текст выделяется и копируется"
                        : "ячейка «Замечание» не позволяет выделять и копировать текст";
                    return ok;
                }
            }
            detail = "колонка «Замечание» не найдена";
            return false;
        }

        /// <summary>Инвариант замечания 14 (24.10.2026): в таблицах «Мои задания» и «Архив»
        /// включено выделение нескольких полей (ячеек) в разных строках и копирование
        /// выделенного (GridCopy: SelectionUnit=CellOrRowHeader, SelectionMode=Extended).</summary>
        public bool GridCopyEnabledOk(out string detail)
        {
            bool t = GridCopy.GetEnabled(GridTasks);
            bool a = GridCopy.GetEnabled(GridArchive);
            bool unit = GridTasks.SelectionUnit == DataGridSelectionUnit.CellOrRowHeader;
            bool mode = GridTasks.SelectionMode == DataGridSelectionMode.Extended;
            bool copy = GridTasks.ClipboardCopyMode == DataGridClipboardCopyMode.ExcludeHeader;
            bool ok = t && a && unit && mode && copy;
            detail = $"GridCopy задачи={t} архив={a}; unit={GridTasks.SelectionUnit}, " +
                     $"mode={GridTasks.SelectionMode}, copy={GridTasks.ClipboardCopyMode}";
            return ok;
        }

        /// <summary>Инвариант замечания 14: текст любой текстовой ячейки таблиц можно
        /// выделять и копировать — каждой текстовой колонке проставлен ElementStyle
        /// безрамочного TextBox (заполняется в фазе Loaded таблицы).</summary>
        public bool GridCellsCopyOk(out string detail)
        {
            int total = 0, styled = 0;
            foreach (var g in new[] { GridTasks, GridArchive })
                foreach (var c in g.Columns)
                    if (c is DataGridTextColumn tc)
                    {
                        total++;
                        if (tc.ElementStyle != null) styled++;
                    }
            bool ok = total > 0 && styled == total;
            detail = $"текстовых колонок {total}, копируемых {styled}";
            return ok;
        }

        /// <summary>Инвариант замечания 14: любой информационный текст копируем —
        /// строка состояния и строка «Обработка» построены на поле только для чтения.</summary>
        public bool FieldsCopyOk(out string detail)
        {
            bool runner = TxtRunnerStatus is TextBox rb && rb.IsReadOnly;
            bool status = TxtStatus is TextBox sb && sb.IsReadOnly;
            bool ok = runner && status;
            detail = $"строка «Обработка» копируема={runner}, строка состояния копируема={status}";
            return ok;
        }

        /// <summary>Инвариант замечания 4 (23.10.2026): в таблицах GOVT текущая (выделенная)
        /// строка — светло-голубая #E3EDF7, а контекст, выделенный мышью, — чуть темнее,
        /// светло-синий #B9D5EE с тёмным текстом #1A202C (СТАНДАРТ2 §8).</summary>
        public bool TableSelectionColorsOk(out string detail)
        {
            var rowBrush = TryFindResource("TableRowSelectedBrush") as SolidColorBrush;
            var selBrush = TryFindResource("TextSelectionBrush") as SolidColorBrush;
            var rowStyle = TryFindResource(typeof(DataGridRow)) as Style;
            var cellStyle = TryFindResource(typeof(DataGridCell)) as Style;
            var textStyle = TryFindResource(typeof(TextBox)) as Style;

            bool brushesOk =
                rowBrush != null && rowBrush.Color == Color.FromRgb(0xE3, 0xED, 0xF7) &&
                selBrush != null && selBrush.Color == Color.FromRgb(0xB9, 0xD5, 0xEE);

            static bool HasSelectedBackground(Style? style, Brush? brush)
            {
                if (style == null || brush == null) return false;
                foreach (TriggerBase b in style.Triggers)
                {
                    if (b is Trigger t && t.Property != null && t.Property.Name == "IsSelected")
                    {
                        foreach (Setter s in t.Setters.OfType<Setter>())
                        {
                            if (s.Property == Control.BackgroundProperty && Equals(s.Value, brush))
                                return true;
                        }
                    }
                }
                return false;
            }

            bool textOk = textStyle != null &&
                          textStyle.Setters.OfType<Setter>()
                                   .Any(s => s.Property == TextBox.SelectionBrushProperty);

            bool ok = brushesOk &&
                      HasSelectedBackground(rowStyle, rowBrush) &&
                      HasSelectedBackground(cellStyle, rowBrush) &&
                      textOk;

            detail = ok
                ? "текущая строка #E3EDF7, выделение мышью #B9D5EE, текст #1A202C"
                : $"цвета выделения не соответствуют СТАНДАРТ2: row={rowBrush?.Color}, " +
                  $"selection={selBrush?.Color}, rowStyle={rowStyle != null}, " +
                  $"cellStyle={cellStyle != null}, textStyle={textOk}";
            return ok;
        }

        // ---------- Обработка замечаний: автообновление, ОБНОВИТЬ, ЗАПУСТИТЬ ОБРАБОТКУ ----------

        /// <summary>Перечитать tasks.json/archive.json и обновить таблицы при изменениях.</summary>
        private void RefreshTasks()
        {
            try
            {
                var freshTasks = TaskStore.Load(TaskStore.TasksFile);
                var freshArch = TaskStore.Load(TaskStore.ArchiveFile);
                if (SameTasks(_tasks, freshTasks) && SameTasks(_archive, freshArch)) return;
                _tasks.Clear();
                foreach (var t in freshTasks) _tasks.Add(t);
                _archive.Clear();
                foreach (var t in freshArch) _archive.Add(t);
                TxtStatus.Text = $"Обновлено: {_tasks.Count} активных, {_archive.Count} в архиве";
            }
            catch { }
        }

        private static bool SameTasks(ObservableCollection<TaskItem> cur, List<TaskItem> fresh)
        {
            if (cur.Count != fresh.Count) return false;
            for (int i = 0; i < cur.Count; i++)
            {
                if (cur[i].Id != fresh[i].Id) return false;
                if (cur[i].Status != fresh[i].Status) return false;
                if (cur[i].Service != fresh[i].Service) return false;
            }
            return true;
        }

        private void BtnRefresh_Click(object sender, RoutedEventArgs e) => Safe("btn_refresh", () =>
        {
            RefreshTasks();
            RefreshCycleViews();
            TxtStatus.Text = $"Обновлено вручную: {_tasks.Count} активных, {_archive.Count} в архиве";
        });

        /// <summary>Разовая обработка замечаний: запускает сессию агента (без фонового монитора).</summary>
        private void BtnStartProcessing_Click(object sender, RoutedEventArgs e) => Safe("btn_start_processing", () =>
        {
            // Модель здесь НЕ выбирается: по СТАНДАРТ-LLM-1 решение принимается только
            // в момент необходимости, по ЖИВОМУ списку моделей (это делает Runner).
            var psi = new ProcessStartInfo("cmd.exe")
            {
                UseShellExecute = true,
                WorkingDirectory = @"C:\AIS\AI",
                Arguments = "/c chcp 65001 >nul & python \"C:\\AIS\\AI\\Service\\services\\LLMBudget\\llm_runner.py\" --service GOVT --task govt_remarks --type impl --prompt \"ОБРАБОТАЙ ЗАМЕЧАНИЯ\" --dir \"C:\\AIS\\AI\""
            };
            Process.Start(psi);
            TxtStatus.Text = "Запущена обработка замечаний (Runner выбирает модель на момент запуска).";
            Journal.Log("INFO", "start_processing: runner");
        });

        // ---------- Контроль обработки: статус, журнал LLM, СТОП ----------

        private static readonly string LlmDir = @"C:\AIS\data\llm";
        private static string RunnerStatusFile => Path.Combine(LlmDir, "runner_status.json");
        private static string LlmLogFile => Path.Combine(LlmDir, "last_run.log");

        private void RefreshRunnerStatus()
        {
            try
            {
                if (!File.Exists(RunnerStatusFile))
                {
                    TxtRunnerStatus.Text = "Обработка: не запущена.";
                    return;
                }
                using var doc = JsonDocument.Parse(File.ReadAllText(RunnerStatusFile));
                string state = doc.RootElement.TryGetProperty("state", out var s) ? (s.GetString() ?? "") : "";
                string model = doc.RootElement.TryGetProperty("model", out var m) ? (m.GetString() ?? "") : "";
                string ev = doc.RootElement.TryGetProperty("event", out var e) ? (e.GetString() ?? "") : "";
                int attempt = doc.RootElement.TryGetProperty("attempt", out var a) && a.ValueKind == JsonValueKind.Number
                    ? a.GetInt32() : 0;
                string upd = doc.RootElement.TryGetProperty("updated", out var u) ? (u.GetString() ?? "") : "";
                string stateRu = state switch
                {
                    "running" => "идёт",
                    "done" => "завершено",
                    "failed" => "остановлено/ошибка",
                    _ => state
                };
                if (state == "running" &&
                    doc.RootElement.TryGetProperty("pid", out var pp) && pp.ValueKind == JsonValueKind.Number)
                {
                    try { Process.GetProcessById(pp.GetInt32()); }
                    catch { stateRu = "остановлено (процесс завершён)"; }
                }
                TxtRunnerStatus.Text =
                    $"Обработка: {stateRu} | модель: {(string.IsNullOrEmpty(model) ? "—" : model)} | попытка: {attempt} | {ev} | {upd}";
            }
            catch (Exception ex) { TxtRunnerStatus.Text = "Статус: " + ex.Message; }
        }

        private void BtnOpenLlmLog_Click(object sender, RoutedEventArgs e) => Safe("btn_llm_log", () =>
        {
            if (!File.Exists(LlmLogFile)) { TxtStatus.Text = "Журнал LLM пока пуст."; return; }
            Process.Start(new ProcessStartInfo(LlmLogFile) { UseShellExecute = true });
            TxtStatus.Text = "Открыт журнал LLM.";
        });

        private void BtnStopProcessing_Click(object sender, RoutedEventArgs e) => Safe("btn_stop_processing", () =>
        {
            if (!File.Exists(RunnerStatusFile)) { TxtStatus.Text = "Нет запущенной обработки."; return; }
            using var doc = JsonDocument.Parse(File.ReadAllText(RunnerStatusFile));
            if (doc.RootElement.TryGetProperty("pid", out var p) && p.ValueKind == JsonValueKind.Number)
            {
                int pid = p.GetInt32();
                var proc = Process.GetProcessById(pid);
                proc.Kill(true);
                TxtStatus.Text = $"Обработка остановлена (PID {pid}).";
                Journal.Log("INFO", $"stop_processing pid={pid}");
            }
            else TxtStatus.Text = "В статусе нет PID.";
        });

        // ---------- Архив ----------

        private void GridArchive_SelectionChanged(object sender, SelectionChangedEventArgs e) =>
            Safe("archive_select", () =>
        {
            if (GridArchive.SelectedItem is not TaskItem t) return;
            var sb = new StringBuilder();
            sb.AppendLine($"Замечание №{t.Id}: {t.Text}");
            sb.AppendLine($"Служба: {(string.IsNullOrEmpty(t.Service) ? "—" : t.Service)}");
            sb.AppendLine();
            sb.AppendLine("ЖУРНАЛ ВЫПОЛНЕНИЯ:");
            foreach (var h in t.History)
                sb.AppendLine($"{h.Ts} | {h.Status} | {h.Service}");
            TxtArchiveLog.Text = sb.ToString();
        });
    }
}
