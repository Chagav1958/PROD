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
        public string TempDir { get; set; } = "";    // %TEMP%\AisUpdater (файл задания)
        public string ShareStamp { get; set; } = ""; // дата/время сборки на сетевом диске
        public string ShareSha { get; set; } = "";   // SHA256 exe на сетевом диске
        public bool Force { get; set; }              // пользователь настоял на обновлении

        // Место работы обновлятору не передаётся: файл param.ini при обновлении НЕ заменяется,
        // в нём меняется только дата обновления. Место работы (секции WORKPLACE*) сохраняется
        // программой при закрытии, а восстанавливается ею же при следующем открытии.
    }

    /// <summary>
    /// Дата версии ПО и параметры сервиса обновления в файле param.ini.
    /// Заполняются при выкладке сборки на сетевой диск (эталон) и уточняются
    /// программой участника при обновлении ПО.
    /// </summary>
    public static class VersionInfo
    {
        public const string SecVersion = "VERSION";  // дата и состав установленной версии
        public const string SecUpdate = "UPDATE";    // параметры сервиса «Обновить ПО»

        public const string KeyDate = "Date";        // дата версии
        public const string KeyExe = "Exe";
        public const string KeySha = "Sha256";
        public const string KeyInstalled = "Installed";   // когда участник установил эту версию
        public const string KeyShareDir = "ShareDir";     // откуда берём обновление
        public const string KeyShareExe = "ShareExe";
        public const string KeyWaitExit = "WaitExitSec";  // ожидание закрытия программы, с
        public const string KeyWaitStart = "WaitStartSec";// ожидание появления окна программы, с

        public const int DefaultWaitExit = 60;
        public const int DefaultWaitStart = 6;

        /// <summary>Записать дату версии и параметры сервиса в секции [VERSION] и [UPDATE].</summary>
        public static void Write(ParamIni ini, string versionDate, string exeName, string sha,
                                 string shareDir, string installedAt = "")
        {
            ini.Set(SecVersion, KeyDate, versionDate ?? "");
            ini.Set(SecVersion, KeyExe, exeName ?? "");
            ini.Set(SecVersion, KeySha, sha ?? "");
            if (!string.IsNullOrEmpty(installedAt)) ini.Set(SecVersion, KeyInstalled, installedAt);

            ini.Set(SecUpdate, KeyDate, versionDate ?? "");
            ini.Set(SecUpdate, KeyShareDir, shareDir ?? "");
            ini.Set(SecUpdate, KeyShareExe, exeName ?? "");
            if (!ini.HasParams(SecUpdate) || string.IsNullOrEmpty(ini.Get(SecUpdate, KeyWaitExit)))
                ini.SetInt(SecUpdate, KeyWaitExit, DefaultWaitExit);
            if (!ini.HasParams(SecUpdate) || string.IsNullOrEmpty(ini.Get(SecUpdate, KeyWaitStart)))
                ini.SetInt(SecUpdate, KeyWaitStart, DefaultWaitStart);
        }

        /// <summary>Дата версии, записанная в param.ini (пусто, если нет).</summary>
        public static string DateOf(ParamIni ini) => ini?.Get(SecVersion, KeyDate, "") ?? "";

        /// <summary>Папка с обновлениями из секции [UPDATE] (пусто, если не задана).</summary>
        public static string ShareDirOf(ParamIni ini) => ini?.Get(SecUpdate, KeyShareDir, "") ?? "";
    }
}
