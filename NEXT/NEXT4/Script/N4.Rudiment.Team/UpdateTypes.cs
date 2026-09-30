namespace N4.Rudiment.Team
{
    /// <summary>
    /// Задание обновлятору (пишет основной процесс, читает UpdateWindow-процесс).
    /// Хранится во временной папке %TEMP%\AisUpdater — вне репозитория и вне данных приложения.
    /// </summary>
    public class TaskInfo
    {
        public int MainPid { get; set; }             // PID основного процесса (ждём его закрытия)
        public string LocalDir { get; set; } = "";   // локальная папка, откуда вызвана программа
        public string ShareDir { get; set; } = "";   // сетевая папка с новым ПО
        public string MainExe { get; set; } = "";    // имя exe (N4.Rudiment.Team.exe)
        public string TempDir { get; set; } = "";    // %TEMP%\AisUpdater (маркеры, restore-файлы)
        public string ShareStamp { get; set; } = ""; // строка с датой/временем сборки на share (для отчёта)
        public bool Force { get; set; }              // пользователь настоял на обновлении
        public WorkplaceDto Workplace { get; set; } = new(); // место работы для восстановления
    }

    /// <summary>
    /// Данные восстановления, которые обновлятор передаёт обновлённой программе (--restore <файл>).
    /// </summary>
    public class RestoreInfo
    {
        public int UpdaterPid { get; set; }          // PID обновлятора — по нему именуется маркер готовности
        public string TempDir { get; set; } = "";
        public string MarkerFile { get; set; } = ""; // полный путь маркера готовности восстановления
        public WorkplaceDto Workplace { get; set; } = new();
    }
}