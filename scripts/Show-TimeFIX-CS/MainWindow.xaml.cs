using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Media;
using System.Windows.Threading;
using Microsoft.Exchange.WebServices.Data;

namespace Show_TimeFIX
{
    public partial class MainWindow : Window
    {
        [DllImport("user32.dll")] private static extern int SetWindowRgn(IntPtr hWnd, IntPtr hRgn, bool bRedraw);
        [DllImport("gdi32.dll")] private static extern IntPtr CreateRoundRectRgn(int nLeft, int nTop, int nRight, int nBottom, int nWidth, int nHeight);
        [DllImport("gdi32.dll")] private static extern bool DeleteObject(IntPtr hObject);
        private const int WM_NCHITTEST = 0x0084, HTLEFT = 10, HTRIGHT = 11, HTTOP = 12, HTTOPLEFT = 13, HTTOPRIGHT = 14, HTBOTTOM = 15, HTBOTTOMLEFT = 16, HTBOTTOMRIGHT = 17, HTCAPTION = 2;
        private const int RESIZE_MARGIN = 8;

        private static string _logPath = Path.Combine(
            Path.GetDirectoryName(System.Reflection.Assembly.GetExecutingAssembly().Location) ?? ".",
            $"tech_journal_{DateTime.Now:yyyyMMdd_HHmmss}.log");
        private static readonly object _logLock = new();
        public static void Log(string level, string msg)
        {
            string line = $"[{DateTime.Now:HH:mm:ss.fff}] [{level}] {msg}";
            lock (_logLock) { File.AppendAllText(_logPath, line + Environment.NewLine); }
            Console.WriteLine(line);
        }

        private DateTime _currentWeekStart;
        private EwsService _ews = new();
        private List<CalendarEntryEx> _events = new();
        private string _ewsError = "";
        private bool _ewsBusy;
        private HashSet<string> _confirmed = new();
        private readonly Canvas[] _dayCanvases = new Canvas[5];
        private bool _gridReady;
        private Canvas? _overlayCanvas;
        private Border? _hoverOverlay;
        private AppSettings _settings = new();
        private List<JiraIssue> _kanban = new();
        private readonly System.Collections.ObjectModel.ObservableCollection<TimeEntry> _dayRows = new();
        private readonly System.Collections.ObjectModel.ObservableCollection<MappingRule> _ruleRows = new();
        private readonly System.Collections.ObjectModel.ObservableCollection<TaskDefaultComment> _taskCommentRows = new();
        private List<int> _weekWorkIdx = new();
        /// <summary>Режим проверки разметки: создаётся окно, но пропускаются EWS/автопроверки.</summary>
        public static bool UiCheckMode = false;
        /// <summary>Не показывать авто-проверку «Дейли» при старте (для автотестов GUI).</summary>
        public static bool SkipAutoCheck = false;

        private readonly string[] _dayNames = { "Пн", "Вт", "Ср", "Чт", "Пт" };
        private readonly string[] _months = { "янв", "фев", "мар", "апр", "мая", "июн", "июл", "авг", "сен", "окт", "ноя", "дек" };
        private const int HourStart = 8, HourEnd = 19, HourHeight = 65;

        public MainWindow()
        {
            InitializeComponent();
            if (UiCheckMode) return;
            Log("INFO", "Window start");
            calGrid.SizeChanged += (s, e) => RenderEvents(false);
            LoadSettingsToUi();
            InitEntryUi();
            _currentWeekStart = GetWeekStart(DateTime.Now);
            UpdatePeriodLabel();
            // Сетку строим сразу, не дожидаясь сети. Данные календаря грузим в фоне —
            // раньше синхронный вызов EWS на потоке интерфейса «подвешивал» ДО.
            BuildGrid(false);
            ReloadEwsAsync(false, startup: true);
        }

        private DateTime GetWeekStart(DateTime dt)
        {
            int diff = (7 + (dt.DayOfWeek - DayOfWeek.Monday)) % 7;
            return dt.AddDays(-diff).Date;
        }

        private void UpdatePeriodLabel()
        {
            var end = _currentWeekStart.AddDays(4);
            txtPeriod.Text = $"{_currentWeekStart.Day} {_months[_currentWeekStart.Month - 1]} — {end.Day} {_months[end.Month - 1]} {end.Year}";
        }

        private bool LoadCalendar()
        {
            _events.Clear();
            _ewsError = "";
            if (!_ews.IsInitialized)
            {
                _ewsError = string.IsNullOrEmpty(_ews.LastError) ? "нет подключения к Exchange" : _ews.LastError;
                return false;
            }
            _events = _ews.GetCalendar(_currentWeekStart);
            _ewsError = _ews.LastError;
            int accepted = _events.Count(e => e.ResponseType == MeetingResponseType.Accept);
            Log("INFO", $"Loaded {_events.Count} events (accepted: {accepted})");
            return true;
        }

        /// <summary>
        /// Перезагрузка календаря в фоновом потоке с обновлением интерфейса через Dispatcher.
        /// Поток интерфейса не блокируется даже при недоступном сервере EWS (ДО не «зависает»).
        /// </summary>
        private void ReloadEwsAsync(bool synced, bool startup = false)
        {
            if (_ewsBusy) return;
            _ewsBusy = true;
            lblStatus.Text = "Календарь: загрузка…";
            System.Threading.Tasks.Task.Run(() =>
            {
                if (!_ews.IsInitialized) _ews.Initialize();
                LoadCalendar();
                if (startup && !SkipAutoCheck) CheckDailyAis();
                Dispatcher.Invoke(() =>
                {
                    _ewsBusy = false;
                    Rebuild();
                    UpdateStatus();
                    lblStatus.Text += (synced
                        ? $"   |   Синхр. EWS: {DateTime.Now:HH:mm:ss}"
                        : $"   |   Обновлено: {DateTime.Now:HH:mm:ss}");
                });
            });
        }

        private void BuildGrid(bool loaded)
        {
            calGrid.Children.Clear();
            calGrid.ColumnDefinitions.Clear();
            calGrid.RowDefinitions.Clear();

            calGrid.ColumnDefinitions.Add(new ColumnDefinition { Width = new GridLength(55) });
            for (int c = 0; c < 5; c++)
                calGrid.ColumnDefinitions.Add(new ColumnDefinition { Width = new GridLength(1, GridUnitType.Star) });

            calGrid.RowDefinitions.Add(new RowDefinition { Height = new GridLength(30) });

            // header row
            var corner = CreateBorder("#F5F5F5", "#DDD", "0,0,1,1", 0, 0);
            calGrid.Children.Add(corner);

            for (int c = 0; c < 5; c++)
            {
                var d = _currentWeekStart.AddDays(c);
                bool isToday = d.Date == DateTime.Today;
                var hdr = new Border
                {
                    Background = isToday ? new SolidColorBrush(Color.FromRgb(33, 150, 243)) :
                                 new SolidColorBrush(Color.FromRgb(245, 245, 245)),
                    BorderBrush = new SolidColorBrush(Color.FromRgb(221, 221, 221)),
                    BorderThickness = new Thickness(0, 0, 1, 1),
                    Child = new TextBlock
                    {
                        Text = $"{_dayNames[c]} {d.Day}.{d.Month}",
                        FontSize = 12, FontWeight = FontWeights.Bold,
                        HorizontalAlignment = HorizontalAlignment.Center,
                        VerticalAlignment = VerticalAlignment.Center,
                        Foreground = isToday ? Brushes.White : Brushes.Black
                    }
                };
                Grid.SetRow(hdr, 0); Grid.SetColumn(hdr, c + 1);
                calGrid.Children.Add(hdr);
            }

            // hour rows
            for (int h = HourStart; h <= HourEnd; h++)
            {
                int ri = h - HourStart + 1;
                calGrid.RowDefinitions.Add(new RowDefinition { Height = new GridLength(1, GridUnitType.Star) });

                var lb = new Border
                {
                    Background = new SolidColorBrush(Color.FromRgb(250, 250, 250)),
                    BorderBrush = new SolidColorBrush(Color.FromRgb(221, 221, 221)),
                    BorderThickness = new Thickness(0, 0, 1, 1),
                    Child = new TextBlock
                    {
                        Text = $"{h:00}:00", FontSize = 10, Foreground = Brushes.Gray,
                        HorizontalAlignment = HorizontalAlignment.Right,
                        VerticalAlignment = VerticalAlignment.Top, Margin = new Thickness(0, 0, 6, 0)
                    }
                };
                Grid.SetRow(lb, ri); Grid.SetColumn(lb, 0);
                calGrid.Children.Add(lb);

                for (int c = 0; c < 5; c++)
                {
                    var d = _currentWeekStart.AddDays(c);
                    bool isToday = d.Date == DateTime.Today;
                    var cell = new Border
                    {
                        Background = isToday ? new SolidColorBrush(Color.FromRgb(227, 242, 253)) : Brushes.White,
                        BorderBrush = new SolidColorBrush(Color.FromRgb(224, 224, 224)),
                        BorderThickness = new Thickness(0, 0, 1, 1),
                        Tag = $"cell_{c}_{ri}"
                    };
                    Grid.SetRow(cell, ri); Grid.SetColumn(cell, c + 1);
                    calGrid.Children.Add(cell);
                }
            }

            // Области отрисовки мероприятий — по одной на день; растягиваются вместе с окном.
            int hourRows = HourEnd - HourStart + 1;
            for (int c = 0; c < 5; c++)
            {
                var canvas = new Canvas { ClipToBounds = false };
                Grid.SetColumn(canvas, c + 1);
                Grid.SetRow(canvas, 1);
                Grid.SetRowSpan(canvas, hourRows);
                _dayCanvases[c] = canvas;
                calGrid.Children.Add(canvas);
            }
            // Слой-оверлей для увеличенного просмотра мероприятия при наведении
            // (не влияет на layout исходных блоков — без мерцания MouseEnter/Leave).
            _overlayCanvas = new Canvas { IsHitTestVisible = false, ClipToBounds = false };
            Grid.SetColumn(_overlayCanvas, 0);
            Grid.SetColumnSpan(_overlayCanvas, 6);
            Grid.SetRow(_overlayCanvas, 0);
            Grid.SetRowSpan(_overlayCanvas, hourRows + 1);
            Panel.SetZIndex(_overlayCanvas, 5000);
            calGrid.Children.Add(_overlayCanvas);
            _gridReady = true;

            // Отрисовку выполняем после раскладки, когда известны реальные размеры ячеек.
            Dispatcher.BeginInvoke(new Action(() => RenderEvents(loaded)), DispatcherPriority.Loaded);
        }

        /// <summary>
        /// Отрисовывает мероприятия по дням недели в реальных размерах областей (Canvas).
        /// Пересекающиеся по времени мероприятия показываются «бок о бок» (несколько
        /// колонок внутри дня). Canceled-мероприятие скрывается, если совпадает по времени
        /// с обычным, иначе показывается светло-серым с надписью «Canceled».
        /// Вызывается после раскладки и при изменении размера окна.
        /// </summary>
        private void RenderEvents(bool log = false)
        {
            if (!_gridReady) return;
            HideHover();
            int hourRows = HourEnd - HourStart + 1;

            for (int dayIdx = 0; dayIdx < 5; dayIdx++)
            {
                var canvas = _dayCanvases[dayIdx];
                if (canvas == null) continue;
                canvas.Children.Clear();

                double dayWidth = canvas.ActualWidth;
                double dayHeight = canvas.ActualHeight;
                if (dayWidth <= 0 || dayHeight <= 0) continue;
                double hourHeight = dayHeight / hourRows;

                var dayDate = _currentWeekStart.AddDays(dayIdx).Date;
                var dayEvents = _events.Where(e => e.Start.Date == dayDate).ToList();
                if (dayEvents.Count == 0) continue;

                var active = dayEvents.Where(e => !e.IsCanceled).ToList();
                var toRender = new List<CalendarEntryEx>(active);
                foreach (var c in dayEvents.Where(e => e.IsCanceled))
                {
                    bool overlapsActive = active.Any(a => a.Start < c.End && a.End > c.Start);
                    if (!overlapsActive) toRender.Add(c);
                }
                if (toRender.Count == 0) continue;

                if (log)
                {
                    int hiddenCanceled = dayEvents.Count(e => e.IsCanceled) - toRender.Count(e => e.IsCanceled);
                    Log("GRID", $"{dayDate:dd.MM}: событий {dayEvents.Count}, к отрисовке {toRender.Count} (Canceled показано {toRender.Count(e => e.IsCanceled)}, скрыто {hiddenCanceled})");
                }

                toRender.Sort((x, y) => x.Start.CompareTo(y.Start));

                // Раскладка пересекающихся мероприятий «бок о бок» (логика — в LayoutUtil, покрыта тестами).
                var placed = LayoutUtil.AssignColumns(toRender.Select(x => (x.Start, x.End)).ToList());
                var colOf = new Dictionary<CalendarEntryEx, int>();
                var colsOf = new Dictionary<CalendarEntryEx, int>();
                for (int k = 0; k < toRender.Count; k++)
                {
                    colOf[toRender[k]] = placed[k].Col;
                    colsOf[toRender[k]] = placed[k].Cols;
                }

                foreach (var evt in toRender)
                {
                    double startMin = evt.Start.Hour * 60 + evt.Start.Minute;
                    double endMin = evt.End.Hour * 60 + evt.End.Minute;
                    if (evt.End.Date > evt.Start.Date) endMin = (HourEnd + 1) * 60;
                    double gridStart = startMin - HourStart * 60;
                    double gridEnd = endMin - HourStart * 60;
                    if (gridStart < 0) gridStart = 0;
                    if (gridEnd > hourRows * 60) gridEnd = hourRows * 60;
                    if (gridEnd <= gridStart) gridEnd = gridStart + 15;

                    double top = gridStart / 60 * hourHeight;
                    double height = Math.Max(16, (gridEnd - gridStart) / 60 * hourHeight);

                    int cols = colsOf[evt];
                    int col = colOf[evt];
                    double left = col * (dayWidth / cols);
                    double width = dayWidth / cols;

                    var block = CreateEventBlock(evt, width, height, canvas);
                    Canvas.SetLeft(block, left + 2);
                    Canvas.SetTop(block, top + 1);
                    canvas.Children.Add(block);
                }
            }
        }

        private Border CreateEventBlock(CalendarEntryEx evt, double width, double height, Canvas canvas)
        {
            string key = $"{evt.Start.Ticks}_{evt.Subject}";
            bool canceled = evt.IsCanceled;
            bool cf = !canceled && (_confirmed.Contains(key) || evt.ResponseType == MeetingResponseType.Accept);

            Color bg, brd, fg = Colors.Black;
            if (canceled)
            {
                bg = Color.FromRgb(238, 238, 238); brd = Color.FromRgb(189, 189, 189); fg = Color.FromRgb(120, 120, 120);
            }
            else if (cf)
            {
                bg = Color.FromRgb(200, 230, 201); brd = Color.FromRgb(76, 175, 80);
            }
            else
            {
                bg = Color.FromRgb(255, 243, 224); brd = Color.FromRgb(255, 152, 0);
            }

            var block = new Border
            {
                CornerRadius = new CornerRadius(4), Padding = new Thickness(4, 2, 4, 2),
                Background = new SolidColorBrush(bg), BorderBrush = new SolidColorBrush(brd),
                BorderThickness = new Thickness(1), Tag = key,
                Width = Math.Max(30, width - 4), Height = Math.Max(16, height - 2)
            };

            var inner = new StackPanel();
            var topLine = new DockPanel();
            if (!canceled)
            {
                var chk = new CheckBox
                {
                    IsChecked = cf, Margin = new Thickness(0, 0, 3, 0),
                    VerticalAlignment = VerticalAlignment.Center, Tag = key
                };
                chk.Checked += (s, e) => { _confirmed.Add(key); Rebuild(); };
                chk.Unchecked += (s, e) => { _confirmed.Remove(key); Rebuild(); };
                DockPanel.SetDock(chk, Dock.Left);
                topLine.Children.Add(chk);
            }

            var timeTb = new TextBlock
            {
                Text = $"{evt.Start:HH:mm}-{evt.End:HH:mm} ({evt.Duration})",
                FontSize = 9, Foreground = new SolidColorBrush(fg)
            };
            topLine.Children.Add(timeTb);

            if (canceled)
            {
                var tag = new TextBlock
                {
                    Text = "Canceled", FontSize = 9, FontWeight = FontWeights.Bold,
                    Foreground = new SolidColorBrush(Color.FromRgb(150, 150, 150)), Margin = new Thickness(4, 0, 0, 0)
                };
                topLine.Children.Add(tag);
            }
            inner.Children.Add(topLine);

            var subjTb = new TextBlock
            {
                Text = evt.Subject, FontSize = 11, TextWrapping = TextWrapping.Wrap,
                Margin = new Thickness(canceled ? 0 : 18, 0, 0, 0),
                Foreground = new SolidColorBrush(fg),
                TextTrimming = TextTrimming.CharacterEllipsis
            };
            inner.Children.Add(subjTb);

            block.Child = inner;

            // Наведение: поверх блока показывается увеличенная карточка со всей информацией
            // (на отдельном слое-оверлее, поэтому layout исходного блока не меняется и
            // мерцание MouseEnter/MouseLeave не возникает).
            block.MouseEnter += (s, e) => ShowHover(block, evt);
            block.MouseLeave += (s, e) => HideHover();

            return block;
        }

        private void ShowHover(Border source, CalendarEntryEx evt)
        {
            if (_overlayCanvas == null) return;
            HideHover();

            bool canceled = evt.IsCanceled;
            Color bg, brd, fg = Colors.Black;
            if (canceled)
            {
                bg = Color.FromRgb(245, 245, 245); brd = Color.FromRgb(158, 158, 158); fg = Color.FromRgb(90, 90, 90);
            }
            else if (evt.ResponseType == MeetingResponseType.Accept || _confirmed.Contains($"{evt.Start.Ticks}_{evt.Subject}"))
            {
                bg = Color.FromRgb(232, 245, 233); brd = Color.FromRgb(76, 175, 80);
            }
            else
            {
                bg = Color.FromRgb(255, 248, 235); brd = Color.FromRgb(255, 152, 0);
            }

            double w = Math.Max(source.Width, 420);
            var pos = source.TranslatePoint(new Point(0, 0), _overlayCanvas);
            if (pos.X + w > _overlayCanvas.ActualWidth)
                w = Math.Max(source.Width, _overlayCanvas.ActualWidth - pos.X - 6);

            var card = new Border
            {
                Width = w, CornerRadius = new CornerRadius(6), Padding = new Thickness(8, 6, 8, 6),
                Background = new SolidColorBrush(bg), BorderBrush = new SolidColorBrush(brd),
                BorderThickness = new Thickness(2), IsHitTestVisible = false,
                Effect = new System.Windows.Media.Effects.DropShadowEffect
                { Color = Colors.Black, BlurRadius = 14, ShadowDepth = 3, Opacity = 0.5 }
            };

            var sp = new StackPanel();
            var head = new TextBlock
            {
                Text = $"{evt.Start:dd.MM.yyyy HH:mm}-{evt.End:HH:mm}   ({evt.Duration})",
                FontSize = 10, FontWeight = FontWeights.Bold, Foreground = new SolidColorBrush(fg)
            };
            sp.Children.Add(head);
            sp.Children.Add(new TextBlock
            {
                Text = evt.Subject, FontSize = 13, FontWeight = FontWeights.Bold,
                TextWrapping = TextWrapping.Wrap, Foreground = new SolidColorBrush(fg), Margin = new Thickness(0, 2, 0, 0)
            });
            if (!string.IsNullOrEmpty(evt.Location))
                sp.Children.Add(new TextBlock
                {
                    Text = "Место: " + evt.Location, FontSize = 11,
                    TextWrapping = TextWrapping.Wrap, Foreground = new SolidColorBrush(fg), Margin = new Thickness(0, 2, 0, 0)
                });
            string status = canceled ? "Canceled (отменено)"
                : (evt.ResponseType == MeetingResponseType.Accept ? "Подтверждено (принято)"
                : (evt.ResponseType == MeetingResponseType.Tentative ? "Под вопросом (tentative)"
                : (evt.ResponseType == MeetingResponseType.Organizer ? "Вы организатор" : "Не подтверждено")));
            sp.Children.Add(new TextBlock
            {
                Text = "Статус: " + status, FontSize = 10, TextWrapping = TextWrapping.Wrap,
                Foreground = new SolidColorBrush(fg), Margin = new Thickness(0, 3, 0, 0)
            });
            card.Child = sp;

            Canvas.SetLeft(card, pos.X);
            Canvas.SetTop(card, pos.Y);
            _overlayCanvas.Children.Add(card);
            _hoverOverlay = card;
        }

        private void HideHover()
        {
            if (_hoverOverlay != null && _overlayCanvas != null)
                _overlayCanvas.Children.Remove(_hoverOverlay);
            _hoverOverlay = null;
        }

        private void Rebuild() { BuildGrid(true); }

        private Border CreateBorder(string bgHex, string borderHex, string thickness, int row, int col)
        {
            var b = new Border
            {
                Background = (Brush)new BrushConverter().ConvertFrom(bgHex)!,
                BorderBrush = (Brush)new BrushConverter().ConvertFrom(borderHex)!,
                BorderThickness = (Thickness)new ThicknessConverter().ConvertFrom(thickness)!
            };
            Grid.SetRow(b, row); Grid.SetColumn(b, col);
            return b;
        }

        private void CheckDailyAis()
        {
            try
            {
                var now = DateTime.Now;
                if (now.DayOfWeek == DayOfWeek.Saturday || now.DayOfWeek == DayOfWeek.Sunday) return;
                if (!_ews.IsInitialized) return;
                bool found = _ews.HasEventToday("дейли") || _ews.HasEventToday("Daily") || _ews.HasEventToday("AIS");
                if (found) { Log("AUTO", "Daily AIS уже есть"); return; }
                var r = Dispatcher.Invoke(() => MessageBox.Show("Сегодня нет 'Daily AIS'. Создать?", "Авто-проверка",
                    MessageBoxButton.YesNo, MessageBoxImage.Question));
                if (r == MessageBoxResult.Yes)
                {
                    var dt = new DateTime(now.Year, now.Month, now.Day, 9, 30, 0);
                    _ews.CreateAppointment("Дейли AIS", dt, 30);
                    Log("AUTO", "Daily AIS создан");
                }
            }
            catch (Exception ex) { Log("AUTO", $"Err: {ex.Message}"); }
        }

        private void BtnRefresh_Click(object sender, RoutedEventArgs e)
        {
            Log("CLICK", "refresh");
            ReloadEwsAsync(false);
        }

        private void BtnSync_Click(object sender, RoutedEventArgs e)
        {
            Log("CLICK", "sync");
            ReloadEwsAsync(true);
        }

        private void BtnRunTests_Click(object sender, RoutedEventArgs e)
        {
            Log("CLICK", "run tests");
            lblTestsContext.Text = SelfTestRunner.Context();
            var items = SelfTestRunner.RunAll(includeInput: false);
            dgTests.ItemsSource = items;
            int ok = items.Count(i => i.Status == "OK");
            int fail = items.Count(i => i.Status == "ОШИБКА");
            int skip = items.Count(i => i.Status == "ПРОПУЩЕН");
            lblTestsSummary.Text = $"Всего: {items.Count}, OK: {ok}, ошибок: {fail}, пропущено (нужен ввод): {skip}";
            Log("TESTS", lblTestsSummary.Text);
        }

        private void BtnExportTests_Click(object sender, RoutedEventArgs e)
        {
            var items = SelfTestRunner.RunAll(includeInput: false);
            var dir = Path.GetDirectoryName(System.Reflection.Assembly.GetExecutingAssembly().Location) ?? ".";
            var path = SelfTestRunner.WriteReport(dir, items);
            Log("TESTS", "report: " + path);
            MessageBox.Show("Отчёт сохранён:\n" + path, "Тесты", MessageBoxButton.OK, MessageBoxImage.Information);
        }

        private void LoadSettingsToUi()
        {
            var s = SettingsStore.Load();
            _settings = s;
            tbJiraUrl.Text = s.JiraUrl;
            tbKanbanJql.Text = s.KanbanJql;
            tbDailySubject.Text = s.DailySubject;
            tbDailyTask.Text = s.DailyTaskKey;
            tbWorkStart.Text = s.WorkDayStart;
            tbWorkEnd.Text = s.WorkDayEnd;
            tbDefaultMeetingTask.Text = s.DefaultMeetingTask;
            tbSuprtLimit.Text = s.SuprtSoftLimitMinutes.ToString();
            tbTz.Text = s.TimeZoneOffset;
            cbAskUnconfirmed.IsChecked = s.AskUnconfirmedEvents;
            tbFixedTasks.Text = string.Join(Environment.NewLine, s.FixedTaskKeys);
            tbRules.Text = string.Join(Environment.NewLine, s.EventTaskRules.Select(r => $"{r.Pattern}={r.TaskKey}"));
            lblSettingsPath.Text = "Файл настроек: " + SettingsStore.DefaultPath;
            lblSettingsStatus.Text = "";
            ShowFixedTasks(force: true);
            tbNonWorking.Text = string.Join(Environment.NewLine, s.NonWorkingDates);
            tbWorking.Text = string.Join(Environment.NewLine, s.WorkingDates);
            tbCalYear.Text = DateTime.Today.Year.ToString();
            _ruleRows.Clear();
            foreach (var r in s.EventTaskRules)
                _ruleRows.Add(new MappingRule { Pattern = r.Pattern, TaskKey = r.TaskKey, TaskName = r.TaskName, WorklogComment = r.WorklogComment });
            _taskCommentRows.Clear();
            foreach (var t in s.TaskComments)
                _taskCommentRows.Add(new TaskDefaultComment { TaskKey = t.TaskKey, Comment = t.Comment });
        }

        private void InitEntryUi()
        {
            dgRules.ItemsSource = _ruleRows;
            dgTaskComments.ItemsSource = _taskCommentRows;
            var def = DefaultDay();
            dpDay.SelectedDate = def;
            dpFrom.SelectedDate = def;
            dpTo.SelectedDate = def;
            var monday = DateTime.Today.AddDays(-(((int)DateTime.Today.DayOfWeek + 6) % 7));
            dpWeek2.SelectedDate = monday;
            dpDash.SelectedDate = def;          // Дашборд открывается сразу на дне по умолчанию
            dpJFrom.SelectedDate = def.AddDays(-7);
            dpJTo.SelectedDate = def;
            dpTestDate.SelectedDate = def;      // дата проверки в тестах — по умолчанию рабочий день
            InitDayUi();
            try { lblTestsContext.Text = SelfTestRunner.Context(); } catch { /* файл настроек ещё недоступен */ }
            _tabLoaded.Add("Календарь");
            _tabLoaded.Add("Параметры");
            mainTabs.SelectionChanged += MainTabs_SelectionChanged;
        }

        private readonly HashSet<string> _tabLoaded = new();

        private void MainTabs_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            if (mainTabs?.SelectedItem is not TabItem t) return;
            var name = t.Header as string ?? "";
            if (name.Length == 0) return;

            // Вкладки, которые ОБНОВЛЯЮТСЯ при каждом открытии — без ручного «Обновить».
            if (name == "Дашборд")
            {
                try { LoadDashDay(); Log("TAB", "refresh: Дашборд"); }
                catch (Exception ex) { Log("TAB", "dash err " + ex.Message); }
                return;
            }
            if (name == "Мои задачи")
            {
                try { ShowFixedTasks(fetch: true); Log("TAB", "refresh: Мои задачи"); }
                catch (Exception ex) { Log("TAB", "fixed err " + ex.Message); }
                return;
            }
            if (name == "Соответствия")
            {
                try { FillRuleTaskNames(); Log("TAB", "refresh: Соответствия"); }
                catch (Exception ex) { Log("TAB", "rules err " + ex.Message); }
                return;
            }
            if (name == "Тесты")
            {
                try { lblTestsContext.Text = SelfTestRunner.Context(); } catch { /* без сети и файла — не критично */ }
                return;
            }

            if (_tabLoaded.Contains(name)) return;
            _tabLoaded.Add(name);
            try
            {
                switch (name)
                {
                    case "Календарь": ReloadEwsAsync(false); break;
                    case "План недели": LoadWeek(); break;
                    case "День": OnDayTabOpened(); break;
                    case "Kanban": RefreshKanban(); break;
                    case "Параметры": LoadSettingsToUi(); break;
                }
                Log("TAB", "auto-refresh: " + name);
            }
            catch (Exception ex) { Log("TAB", $"refresh {name} err: {ex.Message}"); }
        }

        /// <summary>День по умолчанию: до порога (утро) — предыдущий рабочий день, иначе текущий.</summary>
        private DateTime DefaultDay()
        {
            var now = DateTime.Now;
            var d = now.Date;
            if (now.Hour < _settings.MorningThresholdHour) d = d.AddDays(-1);
            while (!_settings.IsWorkingDay(d)) d = d.AddDays(-1);
            return d;
        }

        private void BtnSaveSettings_Click(object sender, RoutedEventArgs e)
        {
            try
            {
                var s = SettingsStore.Load();
                s.JiraUrl = tbJiraUrl.Text.Trim();
                s.KanbanJql = tbKanbanJql.Text.Trim();
                s.DailySubject = tbDailySubject.Text.Trim();
                s.DailyTaskKey = tbDailyTask.Text.Trim();
                s.WorkDayStart = tbWorkStart.Text.Trim();
                s.WorkDayEnd = tbWorkEnd.Text.Trim();
                s.DefaultMeetingTask = tbDefaultMeetingTask.Text.Trim();
                if (int.TryParse(tbSuprtLimit.Text.Trim(), out var lim)) s.SuprtSoftLimitMinutes = lim;
                s.TimeZoneOffset = tbTz.Text.Trim();
                s.AskUnconfirmedEvents = cbAskUnconfirmed.IsChecked == true;
                s.FixedTaskKeys = tbFixedTasks.Text.Split(new[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries)
                    .Select(x => x.Trim()).Where(x => x.Length > 0).ToList();
                s.NonWorkingDates = tbNonWorking.Text.Split(new[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries)
                    .Select(x => x.Trim()).Where(x => x.Length > 0).ToList();
                s.WorkingDates = tbWorking.Text.Split(new[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries)
                    .Select(x => x.Trim()).Where(x => x.Length > 0).ToList();
                s.EventTaskRules = tbRules.Text.Split(new[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries)
                    .Select(line => line.Split('='))
                    .Where(p => p.Length >= 2)
                    .Select(p =>
                    {
                        // Название и комментарий списания в текстовом поле не выражаются —
                        // сохраняем их из текущих правил по совпадению «подстрока+задача».
                        var pat = p[0].Trim(); var key = p[1].Trim();
                        var old = _settings.EventTaskRules.FirstOrDefault(r =>
                            string.Equals((r.Pattern ?? "").Trim(), pat, StringComparison.OrdinalIgnoreCase) &&
                            string.Equals((r.TaskKey ?? "").Trim(), key, StringComparison.OrdinalIgnoreCase));
                        return new MappingRule
                        {
                            Pattern = pat, TaskKey = key,
                            TaskName = old?.TaskName ?? "",
                            WorklogComment = old?.WorklogComment ?? ""
                        };
                    })
                    .ToList();
                SettingsStore.Save(s);
                lblSettingsStatus.Text = "Сохранено: " + DateTime.Now.ToString("HH:mm:ss");
                Log("SETTINGS", "saved " + SettingsStore.DefaultPath);
            }
            catch (Exception ex)
            {
                lblSettingsStatus.Text = "Ошибка: " + ex.Message;
                Log("SETTINGS", "save error: " + ex.Message);
            }
        }

        private void BtnReloadSettings_Click(object sender, RoutedEventArgs e)
        {
            LoadSettingsToUi();
            lblSettingsStatus.Text = "Прочитано: " + DateTime.Now.ToString("HH:mm:ss");
        }

        private void BtnLoadCalendar_Click(object sender, RoutedEventArgs e)
        {
            int year = int.TryParse(tbCalYear.Text.Trim(), out var y) ? y : DateTime.Today.Year;
            try
            {
                var (nw, w) = ProductionCalendar.Fetch(year);
                foreach (var d in nw) if (!_settings.NonWorkingDates.Contains(d)) _settings.NonWorkingDates.Add(d);
                foreach (var d in w) if (!_settings.WorkingDates.Contains(d)) _settings.WorkingDates.Add(d);
                _settings.NonWorkingDates.Sort();
                _settings.WorkingDates.Sort();
                SettingsStore.Save(_settings);
                tbNonWorking.Text = string.Join(Environment.NewLine, _settings.NonWorkingDates);
                tbWorking.Text = string.Join(Environment.NewLine, _settings.WorkingDates);
                lblSettingsStatus.Text = $"Календарь {year}: нерабочих +{nw.Count}, рабочих +{w.Count}; всего {_settings.NonWorkingDates.Count}/{_settings.WorkingDates.Count}";
                Log("CALENDAR", lblSettingsStatus.Text);
            }
            catch (Exception ex)
            {
                lblSettingsStatus.Text = "Ошибка загрузки: " + ex.Message;
                Log("CALENDAR", "err " + ex.Message);
            }
        }

        // ================= Вкладка «День» =================
        /// <summary>Что показано на доске: «Предлагаемое» (Предложить) или «Текущее (Jira)» (Обновить).</summary>
        private void SetDayMode(string mode)
        {
            if (lblDayMode != null) lblDayMode.Text = "Режим: " + mode;
        }

        private void BtnPropose_Click(object sender, RoutedEventArgs e)
        {
            var date = (dpDay.SelectedDate ?? DateTime.Today).Date;
            if (_kanban.Count == 0) RefreshKanban();
            var evs = GetDayEvents(date);
            var day = FillEngine.Propose(date, evs, _kanban, _settings.FixedTaskKeys, _settings, TaskNamesMap());
            _dayRows.Clear();
            foreach (var x in day) _dayRows.Add(x);
            SetDayMode("Предлагаемое");
            UpdateDayViews();
            Log("DAY", $"propose {date:yyyy-MM-dd}: rows={day.Count}, events={evs.Count}, kanban={_kanban.Count}");
        }

        /// <summary>
        /// Смена даты: сразу обновляем доску и панели — как по кнопке «Обновить»
        /// (запрос пользователя 08.10.2026). Раньше здесь только менялась надпись режима,
        /// и на экране оставался прежний день.
        /// </summary>
        private void DpDay_SelectedDateChanged(object sender, SelectionChangedEventArgs e)
        {
            if (!_dayUiReady) return;                       // инициализация — доска ещё не готова
            var date = (dpDay.SelectedDate ?? DateTime.Today).Date;
            LoadDayActual(date);
            RefreshResourcePanels();
            Log("DAY", $"смена даты -> {date:yyyy-MM-dd}: строк {_dayRows.Count}");
        }

        private void BtnLoadDay_Click(object sender, RoutedEventArgs e)
        {
            var date = (dpDay.SelectedDate ?? DateTime.Today).Date;
            LoadDayActual(date);
            Log("DAY", $"load {date:yyyy-MM-dd}: rows={_dayRows.Count}");
        }

        /// <summary>Показать ТЕКУЩЕЕ списание дня из Jira.</summary>
        private void LoadDayActual(DateTime date)
        {
            var rows = ReadDayWorklogs(date);
            _dayRows.Clear();
            foreach (var r in rows) _dayRows.Add(r);
            SetDayMode("Текущее (Jira)");
            UpdateDayViews();
        }

        private void BtnSaveDay_Click(object sender, RoutedEventArgs e)
        {
            var date = (dpDay.SelectedDate ?? DateTime.Today).Date;
            var issues = DayValidation.Validate(_dayRows.Select(x => (x.Start, x.End)).ToList());
            issues.AddRange(MeetingValidation.Validate(_dayRows));
            if (issues.Count > 0)
            {
                var r = MessageBox.Show("Есть замечания:\n" + string.Join("\n", issues) + "\n\nВсё равно сохранить?",
                    "Проверка дня", MessageBoxButton.YesNo, MessageBoxImage.Warning);
                if (r != MessageBoxResult.Yes) return;
            }
            int ok = 0, fail = 0;
            var jira = JiraService.FromSettings(_settings);
            foreach (var row in _dayRows.Where(x => !x.IsExisting))
            {
                if (string.IsNullOrEmpty(row.TaskKey)) { fail++; continue; }
                row.Comment = WorklogCommentOf(row);
                var id = jira.AddWorklog(row.TaskKey, row.Start, row.Minutes * 60, row.Comment);
                if (id != null)
                {
                    ok++; row.IsExisting = true; row.WorklogId = id;
                    WorklogJournal.Append("add", row.TaskKey, id, row.Start, row.Minutes * 60, row.Comment);
                }
                else { fail++; Log("SAVE", $"add fail {row.TaskKey}: {jira.LastError}"); }
            }
            UpdateDayViews();
            MessageBox.Show($"Добавлено в Jira: {ok}, ошибок: {fail}.\n" +
                "Ничего не удалено и не изменено — для приведения Jira к экрану используйте «Перезаписать день».",
                "Сохранение", MessageBoxButton.OK, fail == 0 ? MessageBoxImage.Information : MessageBoxImage.Warning);
        }

        /// <summary>Diff-синхронизация: совпадающее оставить, лишнее удалить, недостающее создать.</summary>
        private void BtnRewriteDay_Click(object sender, RoutedEventArgs e)
        {
            var date = (dpDay.SelectedDate ?? DateTime.Today).Date;
            var existing = ReadDayWorklogs(date);
            var actions = DaySync.ComputeDiff(existing, _dayRows);
            int keep = actions.Count(a => a.Kind == SyncActionKind.Keep);
            int add = actions.Count(a => a.Kind == SyncActionKind.Add);
            int upd = actions.Count(a => a.Kind == SyncActionKind.Update);
            int del = actions.Count(a => a.Kind == SyncActionKind.Delete);

            if (add + upd + del == 0)
            {
                MessageBox.Show(keep > 0
                    ? $"Изменений нет: все {keep} записей Jira за {date:dd.MM.yyyy} уже совпадают с экраном."
                    : $"Нет ни записей Jira, ни строк на экране за {date:dd.MM.yyyy}.",
                    "Перезаписать день", MessageBoxButton.OK, MessageBoxImage.Information);
                return;
            }
            if (!ConfirmSync(date, actions, add, upd, del, keep)) { Log("SYNC", $"{date:yyyy-MM-dd}: отменено"); return; }

            var jira = JiraService.FromSettings(_settings);
            int okAdd = 0, okUpd = 0, okDel = 0, fail = 0;

            // 1) добавить (не теряем данные, если что-то пойдёт не так)
            foreach (var a in actions.Where(x => x.Kind == SyncActionKind.Add))
            {
                var row = a.Screen!;
                if (string.IsNullOrEmpty(row.TaskKey)) { fail++; Log("SYNC", "add: нет задачи"); continue; }
                row.Comment = WorklogCommentOf(row);
                var id = jira.AddWorklog(row.TaskKey, row.Start, row.Minutes * 60, row.Comment);
                if (id != null)
                {
                    okAdd++; row.IsExisting = true; row.WorklogId = id;
                    WorklogJournal.Append("add", row.TaskKey, id, row.Start, row.Minutes * 60, row.Comment);
                }
                else { fail++; Log("SYNC", $"add fail {row.TaskKey}: {jira.LastError}"); }
            }
            // 2) изменить (PUT — id сохраняется)
            foreach (var a in actions.Where(x => x.Kind == SyncActionKind.Update))
            {
                var old = a.Existing!; var nw = a.Screen!;
                nw.Comment = WorklogCommentOf(nw);
                if (jira.UpdateWorklog(nw.TaskKey, old.WorklogId, nw.Start, nw.Minutes * 60, nw.Comment))
                {
                    okUpd++; nw.IsExisting = true; nw.WorklogId = old.WorklogId;
                    WorklogJournal.Append("update", nw.TaskKey, old.WorklogId, nw.Start, nw.Minutes * 60, nw.Comment);
                }
                else { fail++; Log("SYNC", $"update fail {nw.TaskKey}/{old.WorklogId}: {jira.LastError}"); }
            }
            // 3) удалить лишнее
            foreach (var a in actions.Where(x => x.Kind == SyncActionKind.Delete))
            {
                var old = a.Existing!;
                if (jira.DeleteWorklog(old.TaskKey, old.WorklogId))
                {
                    okDel++;
                    WorklogJournal.Append("delete", old.TaskKey, old.WorklogId, old.Start, old.Minutes * 60, old.Comment);
                }
                else { fail++; Log("SYNC", $"delete fail {old.TaskKey}/{old.WorklogId}: {jira.LastError}"); }
            }

            LoadDayActual(date);   // показать ФАКТИЧЕСКОЕ состояние из Jira
            Log("SYNC", $"{date:yyyy-MM-dd}: add={okAdd} upd={okUpd} del={okDel} keep={keep} fail={fail}");
            MessageBox.Show(
                $"Создано: {okAdd}, изменено: {okUpd}, удалено: {okDel}, без изменений: {keep}, ошибок: {fail}.\n" +
                "Доска перечитана из Jira — показано фактическое состояние.",
                "Перезаписать день", MessageBoxButton.OK,
                fail == 0 ? MessageBoxImage.Information : MessageBoxImage.Warning);
        }

        /// <summary>Диалог-предпросмотр diff: что именно будет оставлено/добавлено/изменено/удалено.</summary>
        private bool ConfirmSync(DateTime date, List<SyncAction> actions, int add, int upd, int del, int keep)
        {
            var sb = new System.Text.StringBuilder();
            sb.AppendLine($"День {date:dd.MM.yyyy} (первoисточник — System Dashboard):");
            sb.AppendLine($"  изменить {upd} · добавить {add} · удалить {del} · оставить (совпадает) {keep}");
            sb.AppendLine();
            var titles = new List<(SyncActionKind, string)>
            {
                (SyncActionKind.Update, $"~ ИЗМЕНИТЬ ({upd})"),
                (SyncActionKind.Add,    $"+ ДОБАВИТЬ ({add})"),
                (SyncActionKind.Delete, $"- УДАЛИТЬ ({del})"),
                (SyncActionKind.Keep,   $"= ОСТАВИТЬ, совпадает ({keep})")
            };
            foreach (var (kind, title) in titles)
            {
                var list = actions.Where(a => a.Kind == kind).ToList();
                if (list.Count == 0) continue;
                sb.AppendLine(title);
                foreach (var a in list) sb.AppendLine("    " + a.Detail);
                sb.AppendLine();
            }
            sb.AppendLine("Совпадающие записи НЕ пересоздаются — их id в Jira сохраняются.");

            var tb = new TextBox
            {
                Text = sb.ToString(), IsReadOnly = true, FontFamily = new FontFamily("Consolas"),
                FontSize = 12, AcceptsReturn = true, TextWrapping = TextWrapping.Wrap,
                VerticalScrollBarVisibility = ScrollBarVisibility.Auto, Margin = new Thickness(10)
            };
            var ok = new Button { Content = "Применить", Width = 150, Height = 30, FontWeight = FontWeights.Bold, IsDefault = true, Margin = new Thickness(0, 0, 8, 0) };
            var cancel = new Button { Content = "Отмена", Width = 100, Height = 30, IsCancel = true };
            var sp = new StackPanel { Orientation = Orientation.Horizontal, HorizontalAlignment = HorizontalAlignment.Right, Margin = new Thickness(0, 0, 10, 10) };
            sp.Children.Add(ok); sp.Children.Add(cancel);
            var grid = new Grid();
            grid.RowDefinitions.Add(new RowDefinition { Height = new GridLength(1, GridUnitType.Star) });
            grid.RowDefinitions.Add(new RowDefinition { Height = GridLength.Auto });
            Grid.SetRow(tb, 0); Grid.SetRow(sp, 1);
            grid.Children.Add(tb); grid.Children.Add(sp);
            var win = new Window
            {
                Title = $"Перезаписать день — {date:dd.MM.yyyy}", Width = 780, Height = 540,
                WindowStartupLocation = WindowStartupLocation.CenterOwner, Owner = this, Content = grid
            };
            ok.Click += (s, a) => win.DialogResult = true;
            cancel.Click += (s, a) => win.DialogResult = false;
            return win.ShowDialog() == true;
        }

        private void BtnFillRange_Click(object sender, RoutedEventArgs e)
        {
            var from = (dpFrom.SelectedDate ?? DateTime.Today).Date;
            var to = (dpTo.SelectedDate ?? from).Date;
            if (to < from) { MessageBox.Show("Конец диапазона раньше начала."); return; }
            if (MessageBox.Show($"Заполнить и сохранить рабочие дни {from:dd.MM.yyyy} – {to:dd.MM.yyyy}?",
                "Диапазон", MessageBoxButton.YesNo, MessageBoxImage.Question) != MessageBoxResult.Yes) return;
            if (_kanban.Count == 0) RefreshKanban();
            var jira = JiraService.FromSettings(_settings);
            int days = 0, ok = 0, fail = 0;
            for (var d = from; d <= to; d = d.AddDays(1))
            {
                if (!_settings.IsWorkingDay(d)) continue;
                var evs = GetDayEvents(d);
                var day = FillEngine.Propose(d, evs, _kanban, _settings.FixedTaskKeys, _settings, TaskNamesMap());
                foreach (var row in day)
                {
                    if (string.IsNullOrEmpty(row.TaskKey)) continue;
                    row.Comment = WorklogCommentOf(row);
                    var id = jira.AddWorklog(row.TaskKey, row.Start, row.Minutes * 60, row.Comment);
                    if (id != null) { ok++; WorklogJournal.Append("add", row.TaskKey, id, row.Start, row.Minutes * 60, row.Comment); }
                    else fail++;
                }
                days++;
            }
            MessageBox.Show($"Обработано дней: {days}, записей создано: {ok}, ошибок: {fail}", "Диапазон",
                MessageBoxButton.OK, fail == 0 ? MessageBoxImage.Information : MessageBoxImage.Warning);
        }

        private List<CalendarEntryEx> GetDayEvents(DateTime date)
        {
            date = date.Date;
            // Быстрый путь: события этой недели уже загружены вкладкой «Календарь».
            // Раньше здесь всегда был синхронный вызов EWS на потоке интерфейса —
            // при недоступном/медленном Exchange вкладка «День» подвешивала окно.
            if (_events.Count > 0 &&
                date >= _currentWeekStart.Date && date < _currentWeekStart.Date.AddDays(7))
                return _events.Where(e => e.Start.Date == date && !e.IsCanceled).ToList();
            try
            {
                if (!_ews.IsInitialized) _ews.Initialize();
                return _ews.GetCalendar(date).Where(e => e.Start.Date == date.Date && !e.IsCanceled).ToList();
            }
            catch (Exception ex) { Log("DAY", "events error: " + ex.Message); return new List<CalendarEntryEx>(); }
        }

        private void SetDaySummary(DateTime date)
        {
            int total = _dayRows.Sum(x => x.Minutes);
            var issues = DayValidation.Validate(_dayRows.Select(x => (x.Start, x.End)).ToList());
            issues.AddRange(MeetingValidation.Validate(_dayRows));
            lblDaySummary.Text = $"{date:dd.MM.yyyy}: строк {_dayRows.Count}, итог {total} мин ({total / 60.0:F1} ч)" +
                (issues.Count == 0 ? "  —  ок (8 ч)" : "  —  замечания: " + string.Join("; ", issues));
        }

        /// <summary>
        /// Имена задач для движка заполнения: нужны, чтобы распознавать задачи, в описании
        /// которых есть «встреч» (такие предлагаются только при наличии встречи в календаре).
        /// </summary>
        private Dictionary<string, string> TaskNamesMap()
        {
            var d = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
            foreach (var k in _kanban)
                if (!string.IsNullOrWhiteSpace(k?.Key) && !string.IsNullOrWhiteSpace(k.Summary)) d[k.Key] = k.Summary;
            foreach (var k in _settings.FixedTaskKeys)
            {
                var n = TaskNameOf(k);
                if (!string.IsNullOrWhiteSpace(n)) d[k] = n;
            }
            return d;
        }

        private List<TimeEntry> ReadDayWorklogs(DateTime date)
        {
            var res = new List<TimeEntry>();
            try
            {
                var jira = JiraService.FromSettings(_settings);
                var jql = $"worklogAuthor = currentUser() AND worklogDate = \"{date:yyyy-MM-dd}\"";
                foreach (var iss in jira.SearchIssues(jql, 100))
                    foreach (var w in jira.GetMyWorklogs(iss.Key))
                    {
                        if (!TryParseJiraDate(w.Started, out var st) || st.Date != date.Date) continue;
                        res.Add(new TimeEntry { Start = st, End = st.AddSeconds(w.Seconds), TaskKey = iss.Key,
                            Comment = w.Comment, IsExisting = true, WorklogId = w.Id });
                    }
            }
            catch (Exception ex) { Log("DAY", "worklogs error: " + ex.Message); }
            return res.OrderBy(x => x.Start).ToList();
        }

        private static bool TryParseJiraDate(string s, out DateTime dt)
        {
            dt = default;
            if (string.IsNullOrEmpty(s)) return false;
            var t = s.Trim();
            if (t.Length >= 19 && DateTime.TryParse(t.Substring(0, 19),
                    System.Globalization.CultureInfo.InvariantCulture,
                    System.Globalization.DateTimeStyles.None, out dt)) return true;
            return DateTime.TryParse(t, out dt);
        }

        // ================= Названия задач (кэш Jira + редактируемые имена правил) =================

        private readonly Dictionary<string, string> _taskNames = new(StringComparer.OrdinalIgnoreCase);

        /// <summary>Запомнить названия задач из любого списка, полученного из Jira.</summary>
        private void RememberTasks(IEnumerable<JiraIssue> list)
        {
            foreach (var i in list)
                if (i != null && !string.IsNullOrWhiteSpace(i.Key) && !string.IsNullOrWhiteSpace(i.Summary))
                    _taskNames[i.Key.Trim()] = i.Summary.Trim();
        }

        /// <summary>
        /// Название задачи для отображения: сначала редактируемое имя из правила
        /// (вкладка «Соответствия», можно сокращать), затем названия из Jira, затем пусто.
        /// </summary>
        private string TaskNameOf(string key)
        {
            if (string.IsNullOrWhiteSpace(key)) return "";
            var k = key.Trim();
            foreach (var r in _settings.EventTaskRules)
                if (!string.IsNullOrWhiteSpace(r.TaskName) &&
                    string.Equals((r.TaskKey ?? "").Trim(), k, StringComparison.OrdinalIgnoreCase))
                    return r.TaskName.Trim();
            return _taskNames.TryGetValue(k, out var n) ? n : "";
        }

        /// <summary>Дотянуть названия задач из Jira для ключей, которых ещё нет в кэше (сеть, тихо при ошибке).</summary>
        private void EnsureTaskNames(IEnumerable<string> keys)
        {
            var missing = keys.Where(k => !string.IsNullOrWhiteSpace(k))
                .Select(k => k.Trim())
                .Where(k => !_taskNames.ContainsKey(k))
                .Distinct(StringComparer.OrdinalIgnoreCase).ToList();
            if (missing.Count == 0) return;
            try
            {
                var jira = JiraService.FromSettings(_settings);
                foreach (var k in missing)
                {
                    var iss = jira.GetIssue(k);
                    if (iss != null && !string.IsNullOrWhiteSpace(iss.Summary)) _taskNames[k] = iss.Summary.Trim();
                }
            }
            catch (Exception ex) { Log("TASKNAME", "fetch err " + ex.Message); }
        }

        /// <summary>Строка «AS-428  Sybase - Импортозамещение…» для списков и панелей.</summary>
        private string DescribeTask(string key)
        {
            var n = TaskNameOf(key);
            return string.IsNullOrWhiteSpace(n) ? (key ?? "") : $"{key}  {n}";
        }

        private string RenderFixedLine(string key) => DescribeTask(key);

        /// <summary>Ключ из строки перечня: первое слово (название после ключа игнорируется).</summary>
        private static string KeyFromLine(string line)
        {
            var t = (line ?? "").Trim();
            int i = t.IndexOfAny(new[] { ' ', '\t' });
            return i < 0 ? t : t.Substring(0, i);
        }

        private string? _fixedRendered;

        /// <summary>
        /// Показать перечень «Мои задачи» строками «KEY Название» (название — из правил/Jira).
        /// Не затирает текст, который пользователь начал править вручную (если не force).
        /// </summary>
        private void ShowFixedTasks(bool force = false, bool fetch = false)
        {
            if (!force && _fixedRendered != null && tbFixedTasks2.Text != _fixedRendered) return;
            if (fetch) EnsureTaskNames(_settings.FixedTaskKeys);
            var text = string.Join(Environment.NewLine, _settings.FixedTaskKeys.Select(RenderFixedLine));
            tbFixedTasks2.Text = text;
            _fixedRendered = text;
        }

        private bool _ruleNamesFilled;

        /// <summary>Заполнить пустые «Название задачи» в правилах (один раз за сессию) — чтобы можно было редактировать/сокращать.</summary>
        private void FillRuleTaskNames()
        {
            if (_ruleNamesFilled) return;
            var empty = _ruleRows.Where(r => !string.IsNullOrWhiteSpace(r.TaskKey) &&
                                             string.IsNullOrWhiteSpace(r.TaskName)).ToList();
            if (empty.Count == 0) { _ruleNamesFilled = true; return; }
            EnsureTaskNames(empty.Select(r => r.TaskKey));
            bool changed = false;
            foreach (var r in empty)
            {
                var k = r.TaskKey.Trim();
                if (_taskNames.TryGetValue(k, out var n) && !string.IsNullOrWhiteSpace(n))
                { r.TaskName = n; changed = true; }
            }
            if (changed) ReloadRuleRows();   // пересборка коллекции — иначе ячейки сетки не обновятся
            _ruleNamesFilled = true;
        }

        /// <summary>Пересобрать сетку правил из сохранённых настроек (обновление привязок).</summary>
        private void ReloadRuleRows()
        {
            var current = _ruleRows.ToList();
            _ruleRows.Clear();
            foreach (var r in current) _ruleRows.Add(r);
        }

        // ================= Kanban / Мои задачи / Дашборд / Соответствия =================
        private void BtnLoadKanban_Click(object sender, RoutedEventArgs e) => RefreshKanban();

        private void RefreshKanban()
        {
            try
            {
                var jira = JiraService.FromSettings(_settings);
                _kanban = jira.SearchIssues(_settings.KanbanJql, 50);
                RememberTasks(_kanban);
                dgKanban.ItemsSource = _kanban;
                // Панель «Задачи Kanban» во вкладке «День» была привязана к ПРЕЖНЕМУ списку:
                // после замены _kanban биндинг «замерзал» и панель оставалась пустой (дефект 08.10.2026).
                if (lbKanban != null) { lbKanban.ItemsSource = null; lbKanban.ItemsSource = _kanban; }
                lblKanbanSummary.Text = $"Задач: {_kanban.Count}" +
                    (string.IsNullOrEmpty(jira.LastError) ? "" : "  (" + jira.LastError + ")");
                Log("KANBAN", $"loaded {_kanban.Count}");
            }
            catch (Exception ex) { lblKanbanSummary.Text = "Ошибка: " + ex.Message; Log("KANBAN", "err " + ex.Message); }
        }

        private void BtnSaveFixed_Click(object sender, RoutedEventArgs e)
        {
            // Строка вида «AS-428 Sybase - Импортозамещение…» → в настройки уходит только ключ.
            _settings.FixedTaskKeys = tbFixedTasks2.Text
                .Split(new[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries)
                .Select(KeyFromLine)
                .Select(x => x.Trim())
                .Where(x => x.Length > 0)
                .Distinct(StringComparer.OrdinalIgnoreCase)
                .ToList();
            SettingsStore.Save(_settings);
            tbFixedTasks.Text = string.Join(Environment.NewLine, _settings.FixedTaskKeys);
            ShowFixedTasks(force: true, fetch: true);
            lblFixedStatus.Text = $"Сохранено: {DateTime.Now:HH:mm:ss} — задач: {_settings.FixedTaskKeys.Count}";
        }

        private void BtnLoadDash_Click(object sender, RoutedEventArgs e) => LoadDashDay();

        /// <summary>
        /// Склейка одинаковых строк (та же дата/задача/начало/длительность) и добавление
        /// названия задачи к комментарию — см. <see cref="DashboardMerge"/> (чистая функция, покрыта автотестом).
        /// </summary>
        private List<DashboardRow> NormalizeDashRows(List<DashboardRow> rows)
            => DashboardMerge.Merge(rows, TaskNameOf);

        private void LoadDashDay()
        {
            var date = (dpDash.SelectedDate ?? DateTime.Today).Date;
            var rows = new List<DashboardRow>();
            try
            {
                var jira = JiraService.FromSettings(_settings);
                var jql = $"worklogAuthor = currentUser() AND worklogDate = \"{date:yyyy-MM-dd}\"";
                foreach (var iss in jira.SearchIssues(jql, 200))
                {
                    RememberTasks(new[] { iss });
                    foreach (var w in jira.GetMyWorklogs(iss.Key))
                    {
                        if (!TryParseJiraDate(w.Started, out var st) || st.Date != date.Date) continue;
                        rows.Add(new DashboardRow
                        {
                            DateText = st.ToString("dd.MM.yyyy"), TaskKey = iss.Key, Name = iss.Summary, Started = st,
                            StartedText = st.ToString("HH:mm"), Minutes = (int)(w.Seconds / 60), Comment = w.Comment, WorklogId = w.Id
                        });
                    }
                }
            }
            catch (Exception ex) { lblDashSummary.Text = "Ошибка: " + ex.Message; }

            rows = NormalizeDashRows(rows);

            // Свод по задачам — как «Учет времени» в System Dashboard
            var summary = rows.GroupBy(r => r.TaskKey)
                .Select(g => new TaskSummaryRow
                { TaskKey = g.Key, Name = g.Select(x => x.Name).FirstOrDefault(x => !string.IsNullOrEmpty(x)) ?? "", Minutes = g.Sum(x => x.Minutes) })
                .OrderBy(x => x.TaskKey).ToList();
            dgDashSummary.ItemsSource = summary;
            int total = rows.Sum(r => r.Minutes);
            lblDashTotal.Text = $"Итого: {summary.Count} задач — {total / 60} ч {total % 60} мин  ({TimeFormat.Hours(total)})";

            dgDashboard.ItemsSource = rows;
            string mark = total == 480 ? "ок (8 ч)" : (total < 480 ? "недобор" : "перебор");
            int source = rows.Sum(r => r.Count);

            // Проверка сетки :00/:30 и пересечений (запрос пользователя 08.10.2026):
            // проблемные строки подсвечиваются светло-красным через DataTrigger.
            DayCheck.Mark(rows);
            var (bad, off, ov) = DayCheck.Count(rows);
            lblDashSummary.Text = $"{date:dd.MM.yyyy}: списано {total / 60} ч {total % 60} мин — {mark}; " +
                                  $"строк {rows.Count} (из {source} записей Jira)";
            if (bad > 0) lblDashSummary.Text += $"; проблемных строк: {bad} (не по сетке {off}, пересечений {ov})";
            Log("DASH", $"{date:yyyy-MM-dd}: {rows.Count} строк / {source} записей, {total} мин; проблемных {bad}");
        }

        /// <summary>
        /// «Предложить исправление»: привести начало каждой записи к сетке :00/:30 и убрать пересечения
        /// (записи укладываются подряд). Показывает план «было → стало» и только после согласия
        /// меняет начало в Jira через PUT worklog (длительности и комментарии не трогаем).
        /// </summary>
        private void BtnFixDay_Click(object sender, RoutedEventArgs e)
        {
            var rows = (dgDashboard.ItemsSource as System.Collections.IEnumerable)?
                .Cast<DashboardRow>().ToList() ?? new List<DashboardRow>();
            var (fixes, warns) = DayNormalize.Propose(rows, DayCheck.GridMinutes, DayStartMin, DayEndMin);
            if (fixes.Count == 0)
            {
                MessageBox.Show(warns.Count > 0 ? string.Join("\n", warns) : "Нет записей за день.");
                return;
            }
            if (fixes.All(f => !f.Changed))
            {
                MessageBox.Show("Все начала уже на сетке :00/:30 и пересечений нет — исправлять нечего.");
                return;
            }

            var sb = new System.Text.StringBuilder();
            sb.AppendLine($"Исправление за {rows[0].DateText}: начало → сетка :00/:30, записи подряд без наложений.");
            sb.AppendLine(new string('-', 62));
            foreach (var f in fixes)
                sb.AppendLine(f.Changed
                    ? $"  {f.OldStarted:HH:mm} → {f.NewStarted:HH:mm}  ({f.Minutes} мин)  {f.TaskKey}  {Trunc(f.Comment, 40)}"
                    : $"  {f.OldStarted:HH:mm}   без изменений        ({f.Minutes} мин)  {f.TaskKey}");
            sb.AppendLine(new string('-', 62));
            foreach (var w in warns) sb.AppendLine("  " + w);
            sb.AppendLine($"\nИзменится начало у {fixes.Count(f => f.Changed)} записей. Длительности и комментарии не меняются.");
            if (MessageBox.Show(sb.ToString(), "Предложить исправление",
                    MessageBoxButton.YesNo, MessageBoxImage.Question) != MessageBoxResult.Yes) return;

            var jira = JiraService.FromSettings(_settings);
            int ok = 0, fail = 0;
            foreach (var f in fixes)
            {
                if (!f.Changed) continue;
                if (jira.UpdateWorklog(f.TaskKey, f.WorklogId, f.NewStarted, f.Minutes * 60, f.Comment))
                { ok++; WorklogJournal.Append("fix", f.TaskKey, f.WorklogId, f.NewStarted, f.Minutes * 60, f.Comment); }
                else fail++;
            }
            LoadDashDay();
            MessageBox.Show($"Исправлено: {ok}, ошибок: {fail}" + (fail > 0 ? "\n" + jira.LastError : ""),
                "Предложить исправление", MessageBoxButton.OK,
                fail == 0 ? MessageBoxImage.Information : MessageBoxImage.Warning);
        }

        private static string Trunc(string s, int n)
            => string.IsNullOrEmpty(s) ? "" : (s.Length <= n ? s : s.Substring(0, n) + "…");

        /// <summary>
        /// «Проверить дату» — прогон тестов на УКАЗАННУЮ пользователем дату (вместо одной зашитой),
        /// в дополнение к живой сверке списаний в Jira.
        /// </summary>
        private void BtnCheckDate_Click(object sender, RoutedEventArgs e)
        {
            var date = (dpTestDate.SelectedDate ?? DefaultDay()).Date;
            lblTestsContext.Text = SelfTestRunner.Context() + $"Дата проверки: {date:dd.MM.yyyy} ({SelfTestRunner.RunDateCheck(date).Count} проверок).";
            var items = SelfTestRunner.RunDateCheck(date, _settings);
            dgTests.ItemsSource = items;
            int ok = items.Count(i => i.Status == "OK");
            int fail = items.Count(i => i.Status == "ОШИБКА");
            lblTestsSummary.Text = $"Дата {date:dd.MM.yyyy}: проверок {items.Count}, OK {ok}, ошибок {fail}";
            Log("TESTS", lblTestsSummary.Text);
        }

        /// <summary>Живая сверка списанений в Jira за указанную дату (только чтение).</summary>
        private void BtnCheckDateLive_Click(object sender, RoutedEventArgs e)
        {
            var date = (dpTestDate.SelectedDate ?? DefaultDay()).Date;
            try
            {
                var jira = JiraService.FromSettings(_settings);
                var jql = $"worklogAuthor = currentUser() AND worklogDate = \"{date:yyyy-MM-dd}\"";
                var rows = new List<DashboardRow>();
                foreach (var iss in jira.SearchIssues(jql, 200))
                {
                    RememberTasks(new[] { iss });
                    foreach (var w in jira.GetMyWorklogs(iss.Key))
                        if (TryParseJiraDate(w.Started, out var st) && st.Date == date.Date)
                            rows.Add(new DashboardRow
                            {
                                DateText = st.ToString("dd.MM.yyyy"), TaskKey = iss.Key, Name = iss.Summary,
                                Started = st, StartedText = st.ToString("HH:mm"),
                                Minutes = (int)(w.Seconds / 60), Comment = w.Comment, WorklogId = w.Id
                            });
                }
                var norm = NormalizeDashRows(rows);
                DayCheck.Mark(norm);
                int total = norm.Sum(r => r.Minutes);
                var (bad, off, ov) = DayCheck.Count(norm);
                string mark = total == 480 ? "ок (8 ч)" : (total < 480 ? "недобор" : "перебор");
                MessageBox.Show(
                    $"{date:dd.MM.yyyy}: списано {total / 60} ч {total % 60} мин — {mark}\n" +
                    $"строк {norm.Count} (из {rows.Count} записей Jira)\n" +
                    $"проблемных строк: {bad} — не по сетке {off}, пересечений {ov}",
                    "Сверка с Jira за дату", MessageBoxButton.OK,
                    bad == 0 ? MessageBoxImage.Information : MessageBoxImage.Warning);
            }
            catch (Exception ex) { MessageBox.Show("Ошибка: " + ex.Message); }
        }

        private void BtnRollbackSelected_Click(object sender, RoutedEventArgs e)
        {
            var rows = (dgDashboard.ItemsSource as System.Collections.IEnumerable)?
                .Cast<DashboardRow>().Where(r => r.Selected).ToList() ?? new List<DashboardRow>();
            if (rows.Count == 0) { MessageBox.Show("Отметьте записи для отката (колонка «Откат»)."); return; }
            var plan = rows.Select(r => new
            {
                Row = r,
                Ids = (r.WorklogIds != null && r.WorklogIds.Count > 0) ? r.WorklogIds
                    : (string.IsNullOrEmpty(r.WorklogId) ? new List<string>() : new List<string> { r.WorklogId })
            }).ToList();
            int totalIds = plan.Sum(p => p.Ids.Count);
            if (totalIds == 0) { MessageBox.Show("У отмеченных строк нет id worklog'ов — удалять нечего."); return; }
            if (MessageBox.Show($"Удалить из Jira {totalIds} записей (строк: {rows.Count})?", "Откат",
                    MessageBoxButton.YesNo, MessageBoxImage.Warning) != MessageBoxResult.Yes) return;
            var jira = JiraService.FromSettings(_settings);
            int ok = 0, fail = 0;
            foreach (var p in plan)
                foreach (var id in p.Ids)
                {
                    if (jira.DeleteWorklog(p.Row.TaskKey, id))
                    { ok++; WorklogJournal.Append("rollback", p.Row.TaskKey, id, p.Row.Started, p.Row.Minutes * 60, p.Row.Comment); }
                    else fail++;
                }
            LoadDashDay();
            MessageBox.Show($"Удалено: {ok}, ошибок: {fail}", "Откат",
                MessageBoxButton.OK, fail == 0 ? MessageBoxImage.Information : MessageBoxImage.Warning);
        }

        private void BtnRollbackDay_Click(object sender, RoutedEventArgs e)
        {
            var date = (dpDash.SelectedDate ?? DateTime.Today).Date;
            var list = ReadDayWorklogs(date);
            if (list.Count == 0) { MessageBox.Show("За этот день списаний нет."); return; }
            if (MessageBox.Show($"Удалить ВСЕ мои списания за {date:dd.MM.yyyy} ({list.Count} записей)?", "Откат дня",
                    MessageBoxButton.YesNo, MessageBoxImage.Warning) != MessageBoxResult.Yes) return;
            var jira = JiraService.FromSettings(_settings);
            int ok = 0, fail = 0;
            foreach (var w in list)
            {
                if (jira.DeleteWorklog(w.TaskKey, w.WorklogId))
                { ok++; WorklogJournal.Append("rollback", w.TaskKey, w.WorklogId, w.Start, w.Minutes * 60, w.Comment); }
                else fail++;
            }
            LoadDashDay();
            MessageBox.Show($"Удалено: {ok}, ошибок: {fail}", "Откат дня",
                MessageBoxButton.OK, fail == 0 ? MessageBoxImage.Information : MessageBoxImage.Warning);
        }

        private void BtnLoadJournal_Click(object sender, RoutedEventArgs e)
        {
            var from = (dpJFrom.SelectedDate ?? DateTime.Today.AddDays(-7)).Date;
            var to = (dpJTo.SelectedDate ?? DateTime.Today).Date;
            if (to < from) { MessageBox.Show("Конец периода раньше начала."); return; }
            var rows = new List<DashboardRow>();
            try
            {
                var jira = JiraService.FromSettings(_settings);
                var jql = $"worklogAuthor = currentUser() AND worklogDate >= \"{from:yyyy-MM-dd}\" AND worklogDate <= \"{to:yyyy-MM-dd}\"";
                foreach (var iss in jira.SearchIssues(jql, 200))
                {
                    RememberTasks(new[] { iss });
                    foreach (var w in jira.GetMyWorklogs(iss.Key))
                    {
                        if (!TryParseJiraDate(w.Started, out var st) || st.Date < from || st.Date > to) continue;
                        rows.Add(new DashboardRow
                        {
                            DateText = st.ToString("dd.MM.yyyy"), TaskKey = iss.Key, Name = iss.Summary, Started = st,
                            StartedText = st.ToString("HH:mm"), Minutes = (int)(w.Seconds / 60), Comment = w.Comment, WorklogId = w.Id
                        });
                    }
                }
            }
            catch (Exception ex) { lblJournalSummary.Text = "Ошибка: " + ex.Message; }
            rows = NormalizeDashRows(rows);
            // Проверка сетки :00/:30 и пересечений — по каждой дате периода отдельно.
            foreach (var d in rows.Select(r => r.DateText).Distinct())
                DayCheck.Mark(rows.Where(r => r.DateText == d).ToList());
            dgJournal.ItemsSource = rows;
            int tm = rows.Sum(r => r.Minutes);
            int source = rows.Sum(r => r.Count);
            int jBad = rows.Count(r => r.HasIssue);
            lblJournalSummary.Text = $"{from:dd.MM.yyyy}–{to:dd.MM.yyyy}: строк {rows.Count} (из {source} записей), всего {tm / 60} ч {tm % 60} мин" +
                                     (jBad > 0 ? $"; проблемных строк: {jBad}" : "");
            Log("JOURNAL", lblJournalSummary.Text);
        }

        private void BtnAddRule_Click(object sender, RoutedEventArgs e) => _ruleRows.Add(new MappingRule { Pattern = "", TaskKey = "" });

        private void BtnAddTaskComment_Click(object sender, RoutedEventArgs e) =>
            _taskCommentRows.Add(new TaskDefaultComment { TaskKey = "", Comment = "" });

        private void BtnDelTaskComment_Click(object sender, RoutedEventArgs e)
        {
            if (dgTaskComments.SelectedItem is TaskDefaultComment t) _taskCommentRows.Remove(t);
        }

        private void BtnDelRule_Click(object sender, RoutedEventArgs e)
        {
            if (dgRules.SelectedItem is MappingRule r) _ruleRows.Remove(r);
        }

        private void BtnSaveRules_Click(object sender, RoutedEventArgs e)
        {
            _settings.EventTaskRules = _ruleRows
                .Where(r => !string.IsNullOrWhiteSpace(r.Pattern) && !string.IsNullOrWhiteSpace(r.TaskKey))
                .Select(r => new MappingRule
                {
                    Pattern = r.Pattern.Trim(),
                    TaskKey = r.TaskKey.Trim(),
                    TaskName = (r.TaskName ?? "").Trim(),
                    WorklogComment = (r.WorklogComment ?? "").Trim()
                }).ToList();
            _settings.TaskComments = _taskCommentRows
                .Where(t => !string.IsNullOrWhiteSpace(t.TaskKey))
                .Select(t => new TaskDefaultComment
                {
                    TaskKey = t.TaskKey.Trim(),
                    Comment = (t.Comment ?? "").Trim()
                }).ToList();
            SettingsStore.Save(_settings);
            tbRules.Text = string.Join(Environment.NewLine, _settings.EventTaskRules.Select(r => $"{r.Pattern}={r.TaskKey}"));
            lblRulesStatus.Text = $"Сохранено: {DateTime.Now:HH:mm:ss} — правил: {_settings.EventTaskRules.Count}, комментариев: {_settings.TaskComments.Count}";
        }

        /// <summary>
        /// Комментарий для записи в журнал работ Jira (запрос пользователя 09.10.2026):
        /// время мероприятия — наименование мероприятия; иначе — комментарий списания
        /// по умолчанию для задачи (вкладка «Соответствия»); иначе — что уже указано в строке.
        /// </summary>
        private string WorklogCommentOf(TimeEntry row)
        {
            if (row == null) return "";
            if (row.Kind == "EV" || row.IsMeeting) return row.Comment ?? "";
            if (!string.IsNullOrWhiteSpace(row.Comment)) return row.Comment;
            return _settings.ResolveDefaultComment(row.TaskKey);
        }

        // ================= Вкладка «План недели» =================
        private void BtnLoadWeek_Click(object sender, RoutedEventArgs e) => LoadWeek();

        private static DateTime MondayOf(DateTime d) => d.Date.AddDays(-(((int)d.Date.DayOfWeek + 6) % 7));

        private void LoadWeek()
        {
            var ws = MondayOf(dpWeek2.SelectedDate ?? DateTime.Today);
            _weekWorkIdx = Enumerable.Range(0, 7).Where(i => _settings.IsWorkingDay(ws.AddDays(i))).ToList();
            var map = new Dictionary<string, WeekRow>();
            try
            {
                var jira = JiraService.FromSettings(_settings);
                var to = ws.AddDays(6);
                var jql = $"worklogAuthor = currentUser() AND worklogDate >= \"{ws:yyyy-MM-dd}\" AND worklogDate <= \"{to:yyyy-MM-dd}\"";
                foreach (var iss in jira.SearchIssues(jql, 200))
                    foreach (var w in jira.GetMyWorklogs(iss.Key))
                    {
                        if (!TryParseJiraDate(w.Started, out var st) || st.Date < ws || st.Date > to) continue;
                        if (!map.TryGetValue(iss.Key, out var row))
                        { row = new WeekRow { TaskKey = iss.Key, Summary = iss.Summary }; map[iss.Key] = row; }
                        int idx = (int)(st.Date - ws).TotalDays;
                        double h = w.Seconds / 3600.0;
                        switch (idx)
                        {
                            case 0: row.D0 += h; break; case 1: row.D1 += h; break; case 2: row.D2 += h; break;
                            case 3: row.D3 += h; break; case 4: row.D4 += h; break; case 5: row.D5 += h; break;
                            case 6: row.D6 += h; break;
                        }
                    }
            }
            catch (Exception ex) { lblWeekSummary.Text = "Ошибка: " + ex.Message; }
            var rows = map.Values.OrderBy(r => r.TaskKey).ToList();
            BuildWeekColumns(ws, _weekWorkIdx);
            dgWeek.ItemsSource = rows;

            var names = new[] { "Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс" };
            var parts = new List<string>();
            foreach (var i in _weekWorkIdx)
            {
                double t = rows.Sum(r => i == 0 ? r.D0 : i == 1 ? r.D1 : i == 2 ? r.D2 : i == 3 ? r.D3 : i == 4 ? r.D4 : i == 5 ? r.D5 : r.D6);
                string mark = Math.Abs(t - 8.0) < 0.01 ? "ок" : (t < 8 ? "недобор" : "перебор");
                parts.Add($"{names[i]} {ws.AddDays(i):dd.MM} {t:F1}ч ({mark})");
            }
            lblWeekSummary.Text = $"Рабочих дней: {_weekWorkIdx.Count}.   " + string.Join("    ", parts);
        }

        private void BuildWeekColumns(DateTime ws, List<int> workIdx)
        {
            dgWeek.Columns.Clear();
            dgWeek.Columns.Add(new DataGridTextColumn { Header = "Задача", Binding = new Binding("TaskKey"), Width = 120 });
            var names = new[] { "Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс" };
            foreach (var i in workIdx)
                dgWeek.Columns.Add(new DataGridTextColumn
                {
                    Header = $"{names[i]} {ws.AddDays(i):dd.MM}",
                    Binding = new Binding("D" + i) { StringFormat = "F1" },
                    Width = 70
                });
            dgWeek.Columns.Add(new DataGridTextColumn { Header = "Итог", Binding = new Binding("Total") { StringFormat = "F1" }, Width = 70 });
            dgWeek.Columns.Add(new DataGridTextColumn { Header = "Название", Binding = new Binding("Summary"), Width = new DataGridLength(1, DataGridLengthUnitType.Star) });
        }

        private void BtnProposeWeek_Click(object sender, RoutedEventArgs e)
        {
            var ws = MondayOf(dpWeek2.SelectedDate ?? DateTime.Today);
            if (MessageBox.Show($"Заполнить и сохранить рабочие дни недели с {ws:dd.MM.yyyy} (пн–пт)?",
                "Предложить неделю", MessageBoxButton.YesNo, MessageBoxImage.Question) != MessageBoxResult.Yes) return;
            if (_kanban.Count == 0) RefreshKanban();
            var jira = JiraService.FromSettings(_settings);
            int days = 0, ok = 0, fail = 0, skipped = 0;
            for (int i = 0; i < 7; i++)
            {
                var d = ws.AddDays(i);
                if (!_settings.IsWorkingDay(d)) continue;
                if (ExistingDayMinutes(d) >= 480) { skipped++; continue; }
                var evs = GetDayEvents(d);
                var day = FillEngine.Propose(d, evs, _kanban, _settings.FixedTaskKeys, _settings, TaskNamesMap());
                foreach (var row in day)
                {
                    if (string.IsNullOrEmpty(row.TaskKey)) continue;
                    row.Comment = WorklogCommentOf(row);
                    var id = jira.AddWorklog(row.TaskKey, row.Start, row.Minutes * 60, row.Comment);
                    if (id != null) { ok++; WorklogJournal.Append("add", row.TaskKey, id, row.Start, row.Minutes * 60, row.Comment); }
                    else fail++;
                }
                days++;
            }
            LoadWeek();
            MessageBox.Show($"Дней обработано: {days}, пропущено (уже 8ч): {skipped}, записей создано: {ok}, ошибок: {fail}",
                "Предложить неделю", MessageBoxButton.OK, fail == 0 ? MessageBoxImage.Information : MessageBoxImage.Warning);
        }

        private int ExistingDayMinutes(DateTime date)
            => ReadDayWorklogs(date).Sum(x => x.Minutes);

        private void DgWeek_MouseDoubleClick(object sender, MouseButtonEventArgs e)
        {
            if (!dgWeek.CurrentCell.IsValid || dgWeek.CurrentCell.Column == null) return;
            int col = dgWeek.CurrentCell.Column.DisplayIndex;
            if (col < 1 || col > _weekWorkIdx.Count) return;
            var ws = MondayOf(dpWeek2.SelectedDate ?? DateTime.Today);
            dpDay.SelectedDate = ws.AddDays(_weekWorkIdx[col - 1]);
            foreach (var obj in mainTabs.Items)
                if (obj is TabItem t && (t.Header as string) == "День") { mainTabs.SelectedItem = t; break; }
        }

        private void BtnConfirm_Click(object sender, RoutedEventArgs e)
        {
            Log("CLICK", "confirm");
            if (!_ews.IsInitialized)
            {
                MessageBox.Show("Нет подключения к Exchange. Проверьте настройки EWS.",
                    "Подтверждение", MessageBoxButton.OK, MessageBoxImage.Warning);
                return;
            }

            var targets = _events
                .Where(ev => _confirmed.Contains($"{ev.Start.Ticks}_{ev.Subject}"))
                .ToList();

            if (targets.Count == 0)
            {
                MessageBox.Show("Не выбрано ни одного мероприятия. Поставьте галочку у нужных мероприятий.",
                    "Подтверждение", MessageBoxButton.OK, MessageBoxImage.Information);
                return;
            }

            int ok = 0;
            var errors = new List<string>();
            foreach (var ev in targets)
            {
                if (_ews.ConfirmMeeting(ev, out var err)) ok++;
                else errors.Add($"{ev.Subject}: {err}");
            }

            var msg = $"Подтверждено в Outlook: {ok} из {targets.Count}";
            if (errors.Count > 0)
                msg += "\n\nНе удалось подтвердить:\n" + string.Join("\n", errors.Take(5));

            Log("CONFIRM", $"ok={ok}/{targets.Count}");
            MessageBox.Show(msg, "Подтверждение", MessageBoxButton.OK,
                errors.Count > 0 ? MessageBoxImage.Warning : MessageBoxImage.Information);

            // Перечитать календарь, чтобы отразить новые статусы подтверждения.
            ReloadEwsAsync(false);
        }

        private void BtnToday_Click(object sender, RoutedEventArgs e) { _currentWeekStart = GetWeekStart(DateTime.Now); UpdatePeriodLabel(); ReloadEwsAsync(false); }
        private void BtnPrev_Click(object sender, RoutedEventArgs e) { _currentWeekStart = _currentWeekStart.AddDays(-7); UpdatePeriodLabel(); ReloadEwsAsync(false); }
        private void BtnNext_Click(object sender, RoutedEventArgs e) { _currentWeekStart = _currentWeekStart.AddDays(7); UpdatePeriodLabel(); ReloadEwsAsync(false); }

        private void UpdateStatus()
        {
            var end = _currentWeekStart.AddDays(4);
            lblStatus.Text = $"Календарь: {_currentWeekStart.Day}.{_currentWeekStart.Month} — {end.Day}.{end.Month}, событий: {_events.Count}";
            if (!string.IsNullOrEmpty(_ewsError))
                lblStatus.Text += $"   |   EWS: {_ewsError}";
        }

        private void Window_Loaded(object sender, RoutedEventArgs e) { Log("INFO", "Window loaded"); ApplyRoundedRegion(); UpdateStatus(); }
        private void Window_SizeChanged(object sender, SizeChangedEventArgs e) { ApplyRoundedRegion(); }
        protected override void OnSourceInitialized(EventArgs e) { base.OnSourceInitialized(e); if (PresentationSource.FromVisual(this) is HwndSource hs) hs.AddHook(WndProc); }

        private IntPtr WndProc(IntPtr hwnd, int msg, IntPtr wParam, IntPtr lParam, ref bool handled)
        {
            if (msg == WM_NCHITTEST)
            {
                int x = (int)(lParam.ToInt64() & 0xFFFF), y = (int)((lParam.ToInt64() >> 16) & 0xFFFF);
                var p = PointFromScreen(new Point(x, y)); double w = ActualWidth, h = ActualHeight; int m = RESIZE_MARGIN;
                if (p.Y < 42 && !(p.X < m) && !(p.X > w - 160) && !(p.Y < m)) { handled = true; return (IntPtr)HTCAPTION; }
                if (p.X < m && p.Y < m) { handled = true; return (IntPtr)HTTOPLEFT; }
                if (p.X > w - m && p.Y < m) { handled = true; return (IntPtr)HTTOPRIGHT; }
                if (p.X < m && p.Y > h - m) { handled = true; return (IntPtr)HTBOTTOMLEFT; }
                if (p.X > w - m && p.Y > h - m) { handled = true; return (IntPtr)HTBOTTOMRIGHT; }
                if (p.X < m) { handled = true; return (IntPtr)HTLEFT; }
                if (p.X > w - m) { handled = true; return (IntPtr)HTRIGHT; }
                if (p.Y < m) { handled = true; return (IntPtr)HTTOP; }
                if (p.Y > h - m) { handled = true; return (IntPtr)HTBOTTOM; }
            }
            return IntPtr.Zero;
        }

        private void ApplyRoundedRegion()
        {
            try
            {
                var hWnd = new WindowInteropHelper(this).Handle;
                if (hWnd == IntPtr.Zero) return;
                int w = (int)ActualWidth, h = (int)ActualHeight;
                if (w <= 0 || h <= 0) { w = 1100; h = 720; }
                var rgn = CreateRoundRectRgn(0, 0, w + 1, h + 1, 36, 36);
                SetWindowRgn(hWnd, rgn, true); DeleteObject(rgn);
            }
            catch { }
        }

        private void TitleBar_MouseLeftButtonDown(object sender, MouseButtonEventArgs e) { if (HasButtonParent(e.OriginalSource as DependencyObject)) return; if (e.ClickCount == 2) { ToggleMaximize(); return; } try { DragMove(); } catch { } }
        private static bool HasButtonParent(DependencyObject? d) { while (d != null) { if (d is Button) return true; d = VisualTreeHelper.GetParent(d); } return false; }
        private void ToggleMaximize() { WindowState = WindowState == WindowState.Maximized ? WindowState.Normal : WindowState.Maximized; }
        private void BtnMinimize_Click(object sender, RoutedEventArgs e) { WindowState = WindowState.Minimized; }
        private void BtnMaximize_Click(object sender, RoutedEventArgs e) { ToggleMaximize(); }
        private void BtnClose_Click(object sender, RoutedEventArgs e) { Close(); }
        private void Window_KeyDown(object sender, KeyEventArgs e) { if (e.Key == Key.Escape) Close(); }
    }
}
