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
    }
}