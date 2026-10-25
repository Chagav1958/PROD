using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text.Json;
using System.Threading.Tasks;
using System.Windows;

namespace N4.Rudiment.Team
{
    /// <summary>
    /// Окно-прогресс сервиса «Обновить ПО». Запускается подписью --updater как ОТДЕЛЬНЫЙ процесс
    /// (копия exe во временной папке), поэтому переживает закрытие основного окна и может
    /// обновлять файлы в папке, откуда вызвана программа.
    /// Шаги: ожидание закрытия программы → копирование файлов (param.ini не заменяется) →
    /// изменение даты обновления в param.ini → запуск обновлённой программы → передача фокуса.
    /// Место работы программа восстанавливает сама при открытии (секции WORKPLACE* файла param.ini).
    /// </summary>
    public partial class UpdateWindow : Window
    {
        readonly string _taskFile;
        readonly ObservableCollection<StepItem> _steps = new();

        public UpdateWindow(string taskFile)
        {
            InitializeComponent();
            // СТАНДАРТ2 §4.1: овальные края безрамочного НЕпрозрачного окна —
            // CreateRoundRectRgn + SetWindowRgn (регион окна) и отключение рамки DWM
            // (DWMWA_NCRENDERING_POLICY = DWMNCRP_DISABLED). Повторный вызов безопасен.
            N4.Standard2.Std2Chrome.Apply(this);

            _taskFile = taskFile;
            StepsList.ItemsSource = _steps;
            Loaded += async (s, e) => await RunAsync();
        }

        async Task RunAsync()
        {
            TaskInfo task;
            try
            {
                task = JsonSerializer.Deserialize<TaskInfo>(File.ReadAllText(_taskFile)) ?? new TaskInfo();
            }
            catch (Exception ex)
            {
                SetStatus("Ошибка чтения задания обновления", ex.Message);
                MessageBox.Show($"Не удалось прочитать задание обновления:\n{ex.Message}",
                    "Обновление ПО", MessageBoxButton.OK, MessageBoxImage.Error);
                Close();
                return;
            }

            // Шаг 0. Проверка сетевой папки
            SetStatus("Проверка сетевой папки с обновлением...", $"Источник: {task.ShareDir}");
            string shareExe = Path.Combine(task.ShareDir, task.MainExe);
            if (!Directory.Exists(task.ShareDir) || !File.Exists(shareExe))
            {
                SetStatus("Сетевая папка недоступна", task.ShareDir);
                MessageBox.Show(
                    $"Сетевая папка с обновлением недоступна:\n{task.ShareDir}\n\n" +
                    "Проверьте доступ к серверу и повторите позже.",
                    "Обновление ПО", MessageBoxButton.OK, MessageBoxImage.Warning);
                Close();
                return;
            }

            // Шаг 0a. Проверка: программа вызвана из сетевого диска
            if (IsNetworkPath(task.LocalDir) || IsNetworkPath(Environment.CurrentDirectory))
            {
                SetStatus("Программа запущена из сетевого диска", task.LocalDir);
                MessageBox.Show(
                    "Программа запущена из сетевого диска — обновление невозможно.\n\n" +
                    "Скопируйте папку программы на локальный диск (например C:\\AIS\\Tools\\N4.Rudiment.Team) " +
                    "и запускайте обновление оттуда.",
                    "Обновление ПО", MessageBoxButton.OK, MessageBoxImage.Warning);
                Close();
                return;
            }

            // Шаг 1. Ожидание закрытия основного окна
            SetStatus("Ожидание завершения текущей программы...", "Не закрывайте диалог обновления");
            StepBanner("1. Ожидание завершения программы", true);
            if (!await WaitMainExitAsync(task))
            {
                SetStatus("Текущая программа не завершилась", "Прервано: файлы заняты");
                MessageBox.Show(
                    "Не удалось дождаться завершения текущей программы.\n" +
                    "Обновление отменено, файлы не изменены.",
                    "Обновление ПО", MessageBoxButton.OK, MessageBoxImage.Warning);
                Close();
                return;
            }

            // Шаг 2. Копирование файлов из сетевой папки (param.ini НЕ копируем — он не заменяется)
            SetStatus("Копирование файлов обновления...", $"{task.ShareDir} → {task.LocalDir}");
            StepBanner("2. Копирование файлов (param.ini не заменяется)", false);
            var (copied, failed) = CopyFiles(task, 0, 100);
            if (failed > 0)
                SetStatus($"Скопировано: {copied}, ошибок: {failed}", "Часть файлов занята другим процессом");

            // Шаг 2a. В локальном param.ini меняем ТОЛЬКО дату обновления
            string stampResult = UpdateParamIniDate(task);
            if (stampResult == null)
                SetStatus("Не удалось обновить дату в param.ini", "Место работы сохранится, но дата версии может быть старой");
            else if (stampResult.Length > 0)
                SetStatus($"Дата обновления в param.ini: {stampResult}", "");

            // Шаг 3. Запуск обновлённой программы (место работы она восстановит сама из param.ini)
            SetStatus("Запуск обновлённой программы...", "Место работы восстановится при открытии");
            StepBanner("3. Запуск обновлённой программы", true);
            var proc = LaunchMain(task);
            if (proc == null)
            {
                MessageBox.Show("Не удалось запустить обновлённую программу. Запустите её вручную.",
                    "Обновление ПО", MessageBoxButton.OK, MessageBoxImage.Error);
                Close();
                return;
            }

            // Завершение: дождаться окна программы, передать фокус и закрыть окно прогресса.
            // Восстановления места работы здесь нет — это делает сама программа при открытии.
            var handle = FindMainHandle(proc);
            try
            {
                if (handle != IntPtr.Zero)
                {
                    ShowWindow(handle, 9 /*SW_RESTORE*/);
                    SetForegroundWindow(handle);
                }
            }
            catch { }
            Close();
        }

        /// <summary>
        /// В файле param.ini обновляем ТОЛЬКО дату обновления (на дату обновляемой версии).
        /// Сам файл при обновлении не заменяется, поэтому сохранённое место работы
        /// (секции WORKPLACE*) и остальные параметры остаются нетронутыми.
        /// </summary>
        /// <returns>Записанная дата (пусто, если нечего было менять) либо null при ошибке записи.</returns>
        string? UpdateParamIniDate(TaskInfo task)
        {
            try
            {
                var ini = ParamStore.Load();
                if (string.IsNullOrEmpty(task.ShareStamp)) return "";
                VersionInfo.Write(ini,
                    task.ShareStamp,
                    task.MainExe,
                    string.IsNullOrEmpty(task.ShareSha) ? ini.Get(VersionInfo.SecVersion, VersionInfo.KeySha) : task.ShareSha,
                    string.IsNullOrEmpty(task.ShareDir) ? ini.Get(VersionInfo.SecUpdate, VersionInfo.KeyShareDir) : task.ShareDir,
                    DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"));
                if (!ParamStore.Save(ini, ParamStore.Header()))
                {
                    // Папка программы может быть только для чтения — пробуем создать param.ini заново
                    var fresh = new ParamIni();
                    VersionInfo.Write(fresh, task.ShareStamp, task.MainExe, task.ShareSha, task.ShareDir,
                        DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"));
                    if (fresh.Save(ParamStore.FallbackPath, ParamStore.Header())) return task.ShareStamp;
                    return null;
                }
                return task.ShareStamp;
            }
            catch (Exception ex)
            {
                SetStatus("Ошибка обновления param.ini", ex.Message);
                return null;
            }
        }

        async Task<bool> WaitMainExitAsync(TaskInfo task)
        {
            int waitSec = int.TryParse(ParamStore.Load().Get(VersionInfo.SecUpdate, VersionInfo.KeyWaitExit), out var w)
                ? w : VersionInfo.DefaultWaitExit;
            var sw = Stopwatch.StartNew();
            while (sw.Elapsed.TotalSeconds < waitSec)
            {
                try
                {
                    var p = Process.GetProcessById(task.MainPid);
                    if (p == null) return true;
                    if (p.HasExited) return true;
                }
                catch (ArgumentException) { return true; }
                await Task.Delay(300);
            }
            return false;
        }

        Process? LaunchMain(TaskInfo task)
        {
            string exe = Path.Combine(task.LocalDir, task.MainExe);
            if (!File.Exists(exe)) return null;
            try
            {
                // Без аргументов: место работы программа восстанавливает сама из param.ini
                var psi = new ProcessStartInfo(exe)
                {
                    WorkingDirectory = task.LocalDir,
                    UseShellExecute = false,
                };
                return Process.Start(psi);
            }
            catch (Exception ex)
            {
                SetStatus("Ошибка запуска обновлённой программы", ex.Message);
                return null;
            }
        }

        // Копирование всех файлов верхнего уровня из сетевой папки в локальную.
        // Исключения: param.ini (не заменяется — в нём меняется только дата обновления),
        // thumbs.db, task-файлы обновлятора.
        (int copied, int failed) CopyFiles(TaskInfo task, double p0, double p1)
        {
            int copied = 0, failed = 0;
            try
            {
                if (!Directory.Exists(task.ShareDir)) { StepSet(0); return (0, 1); }
                var files = Directory.GetFiles(task.ShareDir)
                    .Where(f =>
                    {
                        var n = Path.GetFileName(f);
                        return !n.StartsWith("thumbs.db", StringComparison.OrdinalIgnoreCase)
                            && !n.StartsWith("task_", StringComparison.OrdinalIgnoreCase)
                            && !n.StartsWith("restore_", StringComparison.OrdinalIgnoreCase)
                            && !string.Equals(n, ParamStore.FileName, StringComparison.OrdinalIgnoreCase);
                    })
                    .ToArray();
                Directory.CreateDirectory(task.LocalDir);
                for (int i = 0; i < files.Length; i++)
                {
                    string name = Path.GetFileName(files[i]);
                    string dst = Path.Combine(task.LocalDir, name);
                    bool ok = false;
                    for (int attempt = 0; attempt < 5 && !ok; attempt++)
                    {
                        try { File.Copy(files[i], dst, true); ok = true; }
                        catch (IOException) { await_safe(attempt); }
                        catch (UnauthorizedAccessException) { break; }
                    }
                    if (ok) copied++; else failed++;
                    StepSet(100.0 * (i + 1) / files.Length * (p1 - p0) / 100.0 + p0);
                }
                StepSet(p1);
            }
            catch (Exception ex)
            {
                SetStatus("Ошибка копирования", ex.Message);
                failed++;
            }
            return (copied, failed);
        }

        static void await_safe(int attempt)
        {
            System.Threading.Thread.Sleep(200 * (attempt + 1));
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

        // ---------- UI: шаги ----------
        void StepBanner(string label, bool busy)
        {
            Dispatcher.Invoke(() => _steps.Add(new StepItem { Label = label, Busy = busy }));
        }

        void StepSet(double progress)
        {
            Dispatcher.Invoke(() =>
            {
                var last = _steps.LastOrDefault(s => !s.Busy);
                if (last != null) last.Progress = Math.Max(0, Math.Min(100, progress));
            });
        }

        void SetStatus(string text, string detail)
        {
            Dispatcher.Invoke(() =>
            {
                StatusText.Text = text;
                DetailText.Text = detail ?? "";
            });
        }

        // Поиск главного окна обновлённой программы (максимум ~6 с)
        IntPtr FindMainHandle(Process proc)
        {
            for (int i = 0; i < 30; i++)
            {
                try
                {
                    proc.Refresh();
                    if (proc.MainWindowHandle != IntPtr.Zero) return proc.MainWindowHandle;
                }
                catch { }
                System.Threading.Thread.Sleep(200);
            }
            return IntPtr.Zero;
        }

        void Window_Closing(object sender, CancelEventArgs e)
        {
            // Ничего не делаем: окно закрывается только после завершения сценария обновления.
        }

        [DllImport("user32.dll")]
        static extern bool SetForegroundWindow(IntPtr hWnd);
        [DllImport("user32.dll")]
        static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
    }

    /// <summary>Элемент списка шагов: подпись + прогресс (Busy — индетерминированный).</summary>
    public class StepItem : INotifyPropertyChanged
    {
        string _label = "";
        double _progress;
        bool _busy = true;

        public string Label { get => _label; set { _label = value; Raise(nameof(Label)); } }
        public double Progress { get => _progress; set { _progress = value; Raise(nameof(Progress)); } }
        public bool Busy { get => _busy; set { _busy = value; Raise(nameof(Busy)); } }

        public event PropertyChangedEventHandler? PropertyChanged;
        void Raise(string n) => PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(n));
    }
}