-- ============================================================================
-- AS-1892 (N4.Rudiment.Team) | Рабочая таблица отчёта по таблицам БД Golden
-- ----------------------------------------------------------------------------
-- Назначение: приёмная таблица для выгрузки информации, аналогичной
-- содержимому T:\Chaga\Wiki.xlsx (лист export, 22 колонки, 406 записей).
--
-- Правила типизации (по ТЗ):
--   поле с датой  -> datetime
--   число         -> integer
--   текст         -> varchar
--
-- Уникальный ключ:
--   PK  -> report_id (int identity)                - внутренний уникальный ключ строк
--   UQ  -> obj_name (имя таблицы уникально в отчёте)
--
-- Примечания:
--   * «Перенесено в PostgreSQL (DDL)» (moved_postgres_ddl) объявлен datetime:
--     колонка обозначает ДАТУ переноса DDL. Если по факту туда планируется
--     текст (имя файла/флаг) - заменить тип на varchar.
--   * Счётчики чтений/строк (reads_cnt, rows_cnt) в исходнике достигают
--     1.75e9 / 9.2e8 - пока влезают в integer (макс 2 147 483 647), но при
--     росте значений возможно переполнение: тогда заменить на bigint.
--   * Заголовок xlsx « База данных» имеет ведущий пробел (опечатка файла) -
--     колонка названа base_db.
-- ============================================================================

if exists (select 1 from sysobjects where name = 'AS_1892_DescribeAIS_Report' and type = 'U')
begin
    print 'Таблица AS_1892_DescribeAIS_Report уже существует - создание пропущено.'
    return
end
go

create table AS_1892_DescribeAIS_Report
(
    report_id          int          identity,                 -- PK: уникальный ключ (суррогат, автоинкремент)
    obj_num            int          not null,                 -- №№ (номер строки в отчёте)
    obj_name           varchar(128) not null,                 -- ИМЯ ТАБЛИЦЫ
    described_earlier  varchar(10)  null,                     -- УЖЕ ОПИСАНА РАНЕЕ ('YES'/NULL)
    obj_desc           varchar(500) null,                     -- ОПИСАНИЕ
    fields_cnt         int          null,                     -- КОЛИЧЕСТВО ПОЛЕЙ
    indexes_cnt        int          null,                     -- КОЛИЧЕСТВО ИНДЕКСОВ
    reads_cnt          int          null,                     -- КОЛИЧЕСТВО ЧТЕНИЙ
    size_kb            int          null,                     -- РАЗМЕР ТАБЛИЦЫ (KB)
    rows_cnt           int          null,                     -- КОЛ.СТРОК В ТАБЛИЦЕ
    crud_read_only     varchar(20)  null,                     -- CRUD/ONLY READ
    master_system      varchar(128) null,                     -- Мастер система
    to_postgres        varchar(20)  null,                     -- Что переносить в PostgreSQL
    moved_postgres_ddl datetime     null,                     -- Перенесено в PostgreSQL (DDL) - дата переноса
    replication_flag        varchar(20)  null,                     -- Репликация
    data_sync          varchar(20)  null,                     -- Синхронизация данных
    load_time_min      int          null,                     -- Время выгрузки/загрузки/построение индексов (мин.)
    is_proxy           varchar(10)  null,                     -- ПРИЗНАК PROXY ('YES'/NULL)
    proxy_target       varchar(255) null,                     -- КУДА СМОТРИТ PROXY
    base_db            varchar(128) null,                     -- База данных (в xlsx заголовок « База данных» - с пробелом)
    is_rudiment        varchar(10)  null,                     -- Рудимент ('YES'/NULL)
    changed_dt         datetime     null,                     -- Дата изменений о таблице
    changed_by         varchar(128) null,                     -- Кто изменил
    constraint pk_AS_1892_DescribeAIS_Report
        primary key (report_id),
    constraint uq_AS_1892_DescribeAIS_Report_name
        unique (obj_name)
)
go

print 'Таблица AS_1892_DescribeAIS_Report создана.'
go