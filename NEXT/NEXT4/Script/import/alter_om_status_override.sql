-- AS-1892-N4-7 Э9: колонка ручного перекрытия расчётного статуса использования.
-- Допустимые значения: NULL/'' = по расчёту, 'Используется в АИС', 'Не используется'.
-- Запуск: isql -S dev_golden -U vchaga -P <pwd> -D golden -i alter_om_status_override.sql
IF COL_LENGTH('AS_1892_DescribeAIS_ObjManual','om_status_override') IS NULL
    EXEC('ALTER TABLE AS_1892_DescribeAIS_ObjManual ADD om_status_override varchar(30) NULL')
GO