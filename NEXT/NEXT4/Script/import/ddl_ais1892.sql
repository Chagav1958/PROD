/*
 * DDL для коллективного варианта N4.Rudiment.Team (AS-1892)
 * Создаёт 8 таблиц в galaxy.golden с префиксом AS_1892_DescribeAIS_*
 * 
 * Кодировка: Windows-1251 (CP1251), БЕЗ BOM, переводы строк CRLF.
 * Выполнение: isql -S galaxy -U <login> -P <pwd> -D golden -i ddl_ais1892.sql
 * 
 * Версия ASE: 15.5 (подтверждена 28.09.2026).
 * max varchar ? 16384 (в golden есть колонки длиной 16384).
 * 
 * Имена таблиц: AS_1892_DescribeAIS_Obj, Lnk, Queue, Session, ObjManual,
 *               ChangeLog, StatusList, AppUsers.
 * Префиксы колонок: obj_, lnk_, q_, ses_, om_, cl_, sl_, au_.
 * Без FOREIGN KEY — ведущий переимпортирует объекты целиком.
 */

GO

/* ======================================================================
 * 1. AS_1892_DescribeAIS_Obj — справочник объектов (7 030 строк)
 * ====================================================================== */
CREATE TABLE AS_1892_DescribeAIS_Obj
(
    obj_id           int            NOT NULL,
    obj_name         varchar(64)    NOT NULL,
    obj_kind         varchar(4)     NOT NULL,
    obj_type         varchar(16)    NOT NULL,
    obj_lib          varchar(32)    NOT NULL,
    obj_src          varchar(8)     NOT NULL,
    obj_db           varchar(8)     NULL,
    obj_path         varchar(128)   NOT NULL,
    obj_size         int            NOT NULL,
    obj_sha          varchar(32)    NOT NULL,
    obj_title        varchar(64)    NULL,
    obj_describe     text           NULL,
    obj_status       varchar(16)    NOT NULL,
    obj_priority     int            NOT NULL,
    obj_created      datetime       NOT NULL,
    obj_processed    datetime       NULL,
    obj_by           varchar(32)    NULL,
    PRIMARY KEY (obj_id)
)
GO

CREATE UNIQUE INDEX IX_AS1892_Obj_UQ
    ON AS_1892_DescribeAIS_Obj (obj_name, obj_kind, obj_src, obj_lib)
GO

CREATE INDEX IX_AS1892_Obj_KindStatus
    ON AS_1892_DescribeAIS_Obj (obj_kind, obj_status)
GO


/* ======================================================================
 * 2. AS_1892_DescribeAIS_Lnk — связи (23 107 строк)
 * ====================================================================== */
CREATE TABLE AS_1892_DescribeAIS_Lnk
(
    lnk_id           int            NOT NULL,
    lnk_from_id      int            NULL,
    lnk_from_obj     varchar(64)    NOT NULL,
    lnk_from_kind    varchar(4)     NOT NULL,
    lnk_to_id        int            NULL,
    lnk_to_obj       varchar(64)    NOT NULL,
    lnk_to_kind      varchar(4)     NOT NULL,
    lnk_dep          varchar(16)    NOT NULL,
    lnk_ctx          varchar(32)    NOT NULL,
    lnk_loc          varchar(128)   NOT NULL,
    lnk_note         varchar(255)   NULL,
    lnk_src          varchar(8)     NOT NULL,
    lnk_conf         varchar(8)     NOT NULL,
    lnk_created      datetime       NOT NULL,
    PRIMARY KEY (lnk_id)
)
GO

CREATE UNIQUE INDEX IX_AS1892_Lnk_UQ
    ON AS_1892_DescribeAIS_Lnk
        (lnk_from_obj, lnk_from_kind, lnk_to_obj, lnk_to_kind, lnk_dep, lnk_ctx)
GO

CREATE INDEX IX_AS1892_Lnk_From
    ON AS_1892_DescribeAIS_Lnk (lnk_from_obj, lnk_from_kind)
GO

CREATE INDEX IX_AS1892_Lnk_To
    ON AS_1892_DescribeAIS_Lnk (lnk_to_obj, lnk_to_kind)
GO


/* ======================================================================
 * 3. AS_1892_DescribeAIS_Queue — очередь обхода (2 416 строк)
 * ====================================================================== */
CREATE TABLE AS_1892_DescribeAIS_Queue
(
    q_id             int            NOT NULL,
    q_obj_id         int            NOT NULL,
    q_parent         varchar(64)    NOT NULL,
    q_cycle          varchar(64)    NOT NULL,
    q_status         varchar(12)    NOT NULL,
    q_priority       int            NOT NULL,
    q_session        varchar(32)    NOT NULL,
    q_updated        datetime       NOT NULL,
    PRIMARY KEY (q_id)
)
GO

CREATE INDEX IX_AS1892_Queue_Obj
    ON AS_1892_DescribeAIS_Queue (q_obj_id)
GO


/* ======================================================================
 * 4. AS_1892_DescribeAIS_Session — сессии обработки (сейчас 0 строк)
 * ====================================================================== */
CREATE TABLE AS_1892_DescribeAIS_Session
(
    ses_id           int            NOT NULL,
    ses_name         varchar(64)    NOT NULL,
    ses_started      datetime       NOT NULL,
    ses_ended        datetime       NULL,
    ses_processed    int            NOT NULL,
    ses_notes        varchar(255)   NULL,
    PRIMARY KEY (ses_id)
)
GO


/* ======================================================================
 * 5. AS_1892_DescribeAIS_ObjManual — ручной слой (УТВЕРЖДЕНО, СТАТУС)
 *    1 строка на объект, NULL = вручную не задано
 * ====================================================================== */
CREATE TABLE AS_1892_DescribeAIS_ObjManual
(
    om_obj_id        int            NOT NULL,
    om_approved      int            NULL,
    om_status        varchar(16)    NULL,
    om_status_override varchar(30)   NULL,
    om_by            varchar(32)    NOT NULL,
    om_at            datetime       NOT NULL,
    om_note          varchar(255)   NULL,
    PRIMARY KEY (om_obj_id)
)
GO

CREATE INDEX IX_AS1892_Om_Approved
    ON AS_1892_DescribeAIS_ObjManual (om_approved)
GO


/* ======================================================================
 * 6. AS_1892_DescribeAIS_ChangeLog — журнал ручных изменений
 *    IDENTITY ключ, флаги NULL для старого/нового значения
 * ====================================================================== */
CREATE TABLE AS_1892_DescribeAIS_ChangeLog
(
    cl_id            numeric(18,0) IDENTITY NOT NULL,
    cl_at            datetime       NOT NULL,
    cl_user          varchar(32)    NOT NULL,
    cl_host          varchar(64)    NOT NULL,
    cl_table         varchar(32)    NOT NULL,
    cl_obj_id        int            NULL,
    cl_obj_name      varchar(64)    NOT NULL,
    cl_field         varchar(32)    NOT NULL,
    cl_row_key       varchar(128)   NOT NULL,
    cl_old           varchar(255)   NULL,
    cl_old_is_null   int            NOT NULL,
    cl_new           varchar(255)   NULL,
    cl_new_is_null   int            NOT NULL,
    cl_action        varchar(12)    NOT NULL,
    cl_comment       varchar(255)   NULL,
    PRIMARY KEY (cl_id)
)
GO

CREATE INDEX IX_AS1892_Cl_UserAt
    ON AS_1892_DescribeAIS_ChangeLog (cl_user, cl_at)
GO

CREATE INDEX IX_AS1892_Cl_ObjField
    ON AS_1892_DescribeAIS_ChangeLog (cl_obj_id, cl_field, cl_at)
GO


/* ======================================================================
 * 7. AS_1892_DescribeAIS_StatusList — фиксированный перечень статусов
 * ====================================================================== */
CREATE TABLE AS_1892_DescribeAIS_StatusList
(
    sl_id            numeric(18,0) IDENTITY NOT NULL,
    sl_code          varchar(16)    NOT NULL,
    sl_title         varchar(64)    NOT NULL,
    sl_order         int            NOT NULL,
    sl_enabled       int            NOT NULL,
    PRIMARY KEY (sl_id)
)
GO

CREATE UNIQUE INDEX IX_AS1892_Sl_Code
    ON AS_1892_DescribeAIS_StatusList (sl_code)
GO


/* ======================================================================
 * 8. AS_1892_DescribeAIS_AppUsers — кто работает (логин, ПК, режим)
 * ====================================================================== */
CREATE TABLE AS_1892_DescribeAIS_AppUsers
(
    au_id            numeric(18,0) IDENTITY NOT NULL,
    au_login         varchar(32)    NOT NULL,
    au_host          varchar(64)    NOT NULL,
    au_role          varchar(12)    NOT NULL,
    au_last_seen     datetime       NOT NULL,
    au_active        int            NOT NULL,
    PRIMARY KEY (au_id)
)
GO

CREATE UNIQUE INDEX IX_AS1892_Au_LoginHost
    ON AS_1892_DescribeAIS_AppUsers (au_login, au_host)
GO


/* ======================================================================
 * ПРОВЕРКА: объекты созданы
 * ====================================================================== */
SELECT name, type, crdate
FROM sysobjects
WHERE name LIKE 'AS_1892_DescribeAIS_%'
ORDER BY name
GO
GO


/* ======================================================================
 * ГРАНТЫ: права для PUBLIC (чтение, запись, обновление)
 * Выполняются ПОСЛЕ создания таблиц.
 * ====================================================================== */

/* 1. AS_1892_DescribeAIS_Obj */
GRANT SELECT, INSERT, UPDATE ON AS_1892_DescribeAIS_Obj TO public
GO

/* 2. AS_1892_DescribeAIS_Lnk */
GRANT SELECT, INSERT, UPDATE ON AS_1892_DescribeAIS_Lnk TO public
GO

/* 3. AS_1892_DescribeAIS_Queue */
GRANT SELECT, INSERT, UPDATE ON AS_1892_DescribeAIS_Queue TO public
GO

/* 4. AS_1892_DescribeAIS_Session */
GRANT SELECT, INSERT, UPDATE ON AS_1892_DescribeAIS_Session TO public
GO

/* 5. AS_1892_DescribeAIS_ObjManual */
GRANT SELECT, INSERT, UPDATE ON AS_1892_DescribeAIS_ObjManual TO public
GO

/* 6. AS_1892_DescribeAIS_ChangeLog */
GRANT SELECT, INSERT, UPDATE ON AS_1892_DescribeAIS_ChangeLog TO public
GO

/* 7. AS_1892_DescribeAIS_StatusList */
GRANT SELECT, INSERT, UPDATE ON AS_1892_DescribeAIS_StatusList TO public
GO

/* 8. AS_1892_DescribeAIS_AppUsers */
GRANT SELECT, INSERT, UPDATE ON AS_1892_DescribeAIS_AppUsers TO public
GO


/* ======================================================================
 * ПРОВЕРКА грантов
 * ====================================================================== */
SELECT u.name AS grantee, o.name AS object, p.name AS permission
FROM sysprotects p
JOIN sysusers u ON u.uid = p.uid
JOIN sysobjects o ON o.id = p.id
WHERE o.name LIKE 'AS_1892_DescribeAIS_%'
ORDER BY o.name, u.name
GO