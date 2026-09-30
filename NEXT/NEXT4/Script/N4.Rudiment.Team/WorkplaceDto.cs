namespace N4.Rudiment.Team
{
    /// <summary>
    /// «Место работы» в ДО: активная вкладка/подвкладки, поиск/фильтры,
    /// сортировка и текущая строка активного грида. Сохраняется перед
    /// обновлением ПО и восстанавливается после перезапуска.
    /// </summary>
    public class WorkplaceDto
    {
        // Главные вкладки: 0=Все объекты, 1=Используются в АИС,
        // 2=Возможно рудименты, 3=Версионные копии, 4=Итоговый отчёт, 5=Параметры
        public int MainTab { get; set; }

        // — Все объекты —
        public int AllInner { get; set; }        // 0=Всё, 1=PB, 2=SQL
        public int AllPbInner { get; set; }      // 0=По библиотекам, 1=По типам
        public int AllPbLib { get; set; }
        public int AllPbType { get; set; }
        public int AllSqlInner { get; set; }
        public int AllSqlLib { get; set; }
        public int AllSqlType { get; set; }
        public string AllSearchField { get; set; } = "All";
        public string AllSearchText { get; set; } = "";
        public string AllFilterField { get; set; } = "All";
        public string AllFilterText { get; set; } = "";
        public int AllKindIndex { get; set; } = -1;
        public bool AllOnlyLinks { get; set; }

        // — Используются в АИС —
        public int ConfInner { get; set; }
        public int ConfPbInner { get; set; }
        public int ConfPbLib { get; set; }
        public int ConfPbType { get; set; }
        public int ConfSqlInner { get; set; }
        public int ConfSqlLib { get; set; }
        public int ConfSqlType { get; set; }
        public string ConfSearchField { get; set; } = "All";
        public string ConfSearchText { get; set; } = "";
        public string ConfFilterField { get; set; } = "All";
        public string ConfFilterText { get; set; } = "";

        // — Возможно рудименты —
        public int UnconfInner { get; set; }
        public int UnconfPbInner { get; set; }
        public int UnconfPbLib { get; set; }
        public int UnconfPbType { get; set; }
        public int UnconfSqlInner { get; set; }
        public int UnconfSqlLib { get; set; }
        public int UnconfSqlType { get; set; }
        public string UnconfSearchField { get; set; } = "All";
        public string UnconfSearchText { get; set; } = "";
        public string UnconfFilterField { get; set; } = "All";
        public string UnconfFilterText { get; set; } = "";

        // — Версионные копии —
        public string VerSearchText { get; set; } = "";

        // — Активный грид: сортировка и текущая строка —
        public string SortMember { get; set; } = "";
        public string SortDir { get; set; } = "";
        public string SelectedObj { get; set; } = "";

        // ===================== ХРАНЕНИЕ В param.ini =====================
        // Секции файла параметров (формат: [СЕКЦИЯ] и ПАРАМЕТР=ЗНАЧЕНИЕ)
        public const string SecMain = "WORKPLACE";
        public const string SecAll = "WORKPLACE_ALL";
        public const string SecConf = "WORKPLACE_CONF";
        public const string SecUnconf = "WORKPLACE_UNCONF";
        public const string SecVer = "WORKPLACE_VER";
        public const string SecGrid = "WORKPLACE_GRID";

        /// <summary>Все секции места работы — в порядке записи в файл.</summary>
        public static readonly string[] Sections = { SecMain, SecAll, SecConf, SecUnconf, SecVer, SecGrid };

        /// <summary>Параметр «дата/время» — проставляется в каждую секцию места работы.</summary>
        public const string KeyDate = "Date";

        /// <summary>Записать место работы в секции файла параметров.</summary>
        public void WriteTo(ParamIni ini, string stamp)
        {
            ini.RemoveSection(SecMain); ini.RemoveSection(SecAll); ini.RemoveSection(SecConf);
            ini.RemoveSection(SecUnconf); ini.RemoveSection(SecVer); ini.RemoveSection(SecGrid);

            // [WORKPLACE] — главная вкладка
            ini.Set(SecMain, KeyDate, stamp);
            ini.SetInt(SecMain, "MainTab", MainTab);

            // [WORKPLACE_ALL]
            ini.Set(SecAll, KeyDate, stamp);
            ini.SetInt(SecAll, "Inner", AllInner);
            ini.SetInt(SecAll, "PbInner", AllPbInner);
            ini.SetInt(SecAll, "PbLib", AllPbLib);
            ini.SetInt(SecAll, "PbType", AllPbType);
            ini.SetInt(SecAll, "SqlInner", AllSqlInner);
            ini.SetInt(SecAll, "SqlLib", AllSqlLib);
            ini.SetInt(SecAll, "SqlType", AllSqlType);
            ini.Set(SecAll, "SearchField", AllSearchField);
            ini.Set(SecAll, "SearchText", AllSearchText);
            ini.Set(SecAll, "FilterField", AllFilterField);
            ini.Set(SecAll, "FilterText", AllFilterText);
            ini.SetInt(SecAll, "KindIndex", AllKindIndex);
            ini.SetBool(SecAll, "OnlyLinks", AllOnlyLinks);

            // [WORKPLACE_CONF]
            ini.Set(SecConf, KeyDate, stamp);
            ini.SetInt(SecConf, "Inner", ConfInner);
            ini.SetInt(SecConf, "PbInner", ConfPbInner);
            ini.SetInt(SecConf, "PbLib", ConfPbLib);
            ini.SetInt(SecConf, "PbType", ConfPbType);
            ini.SetInt(SecConf, "SqlInner", ConfSqlInner);
            ini.SetInt(SecConf, "SqlLib", ConfSqlLib);
            ini.SetInt(SecConf, "SqlType", ConfSqlType);
            ini.Set(SecConf, "SearchField", ConfSearchField);
            ini.Set(SecConf, "SearchText", ConfSearchText);
            ini.Set(SecConf, "FilterField", ConfFilterField);
            ini.Set(SecConf, "FilterText", ConfFilterText);

            // [WORKPLACE_UNCONF]
            ini.Set(SecUnconf, KeyDate, stamp);
            ini.SetInt(SecUnconf, "Inner", UnconfInner);
            ini.SetInt(SecUnconf, "PbInner", UnconfPbInner);
            ini.SetInt(SecUnconf, "PbLib", UnconfPbLib);
            ini.SetInt(SecUnconf, "PbType", UnconfPbType);
            ini.SetInt(SecUnconf, "SqlInner", UnconfSqlInner);
            ini.SetInt(SecUnconf, "SqlLib", UnconfSqlLib);
            ini.SetInt(SecUnconf, "SqlType", UnconfSqlType);
            ini.Set(SecUnconf, "SearchField", UnconfSearchField);
            ini.Set(SecUnconf, "SearchText", UnconfSearchText);
            ini.Set(SecUnconf, "FilterField", UnconfFilterField);
            ini.Set(SecUnconf, "FilterText", UnconfFilterText);

            // [WORKPLACE_VER]
            ini.Set(SecVer, KeyDate, stamp);
            ini.Set(SecVer, "SearchText", VerSearchText);

            // [WORKPLACE_GRID] — сортировка и текущая строка активного списка
            ini.Set(SecGrid, KeyDate, stamp);
            ini.Set(SecGrid, "SortMember", SortMember);
            ini.Set(SecGrid, "SortDir", SortDir);
            ini.Set(SecGrid, "SelectedObj", SelectedObj);
        }

        /// <summary>Прочитать место работы из секций файла параметров (пустая секция = дефолт).</summary>
        public static WorkplaceDto ReadFrom(ParamIni ini)
        {
            var d = new WorkplaceDto();
            if (ini == null || !ini.HasParams(SecMain) && !ini.HasParams(SecGrid)
                && !ini.HasParams(SecAll) && !ini.HasParams(SecConf) && !ini.HasParams(SecUnconf))
                return d;

            d.MainTab = ini.GetInt(SecMain, "MainTab", 0);

            d.AllInner = ini.GetInt(SecAll, "Inner", 0);
            d.AllPbInner = ini.GetInt(SecAll, "PbInner", 0);
            d.AllPbLib = ini.GetInt(SecAll, "PbLib", 0);
            d.AllPbType = ini.GetInt(SecAll, "PbType", 0);
            d.AllSqlInner = ini.GetInt(SecAll, "SqlInner", 0);
            d.AllSqlLib = ini.GetInt(SecAll, "SqlLib", 0);
            d.AllSqlType = ini.GetInt(SecAll, "SqlType", 0);
            d.AllSearchField = ini.Get(SecAll, "SearchField", "All");
            d.AllSearchText = ini.Get(SecAll, "SearchText", "");
            d.AllFilterField = ini.Get(SecAll, "FilterField", "All");
            d.AllFilterText = ini.Get(SecAll, "FilterText", "");
            d.AllKindIndex = ini.GetInt(SecAll, "KindIndex", -1);
            d.AllOnlyLinks = ini.GetBool(SecAll, "OnlyLinks", false);

            d.ConfInner = ini.GetInt(SecConf, "Inner", 0);
            d.ConfPbInner = ini.GetInt(SecConf, "PbInner", 0);
            d.ConfPbLib = ini.GetInt(SecConf, "PbLib", 0);
            d.ConfPbType = ini.GetInt(SecConf, "PbType", 0);
            d.ConfSqlInner = ini.GetInt(SecConf, "SqlInner", 0);
            d.ConfSqlLib = ini.GetInt(SecConf, "SqlLib", 0);
            d.ConfSqlType = ini.GetInt(SecConf, "SqlType", 0);
            d.ConfSearchField = ini.Get(SecConf, "SearchField", "All");
            d.ConfSearchText = ini.Get(SecConf, "SearchText", "");
            d.ConfFilterField = ini.Get(SecConf, "FilterField", "All");
            d.ConfFilterText = ini.Get(SecConf, "FilterText", "");

            d.UnconfInner = ini.GetInt(SecUnconf, "Inner", 0);
            d.UnconfPbInner = ini.GetInt(SecUnconf, "PbInner", 0);
            d.UnconfPbLib = ini.GetInt(SecUnconf, "PbLib", 0);
            d.UnconfPbType = ini.GetInt(SecUnconf, "PbType", 0);
            d.UnconfSqlInner = ini.GetInt(SecUnconf, "SqlInner", 0);
            d.UnconfSqlLib = ini.GetInt(SecUnconf, "SqlLib", 0);
            d.UnconfSqlType = ini.GetInt(SecUnconf, "SqlType", 0);
            d.UnconfSearchField = ini.Get(SecUnconf, "SearchField", "All");
            d.UnconfSearchText = ini.Get(SecUnconf, "SearchText", "");
            d.UnconfFilterField = ini.Get(SecUnconf, "FilterField", "All");
            d.UnconfFilterText = ini.Get(SecUnconf, "FilterText", "");

            d.VerSearchText = ini.Get(SecVer, "SearchText", "");

            d.SortMember = ini.Get(SecGrid, "SortMember", "");
            d.SortDir = ini.Get(SecGrid, "SortDir", "");
            d.SelectedObj = ini.Get(SecGrid, "SelectedObj", "");
            return d;
        }
    }
}