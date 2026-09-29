SET NOCOUNT ON
SELECT 'ChangeLog_count' k, count(*) v FROM AS_1892_DescribeAIS_ChangeLog
UNION ALL SELECT 'ObjManual_count', count(*) FROM AS_1892_DescribeAIS_ObjManual
go
SELECT TOP 5 cl_obj_id, cl_field, cl_action, cl_old, cl_new, cl_user, convert(varchar(19), cl_at, 120) cl_at
FROM AS_1892_DescribeAIS_ChangeLog ORDER BY cl_at DESC
go
SELECT om_obj_id, om_approved, om_status FROM AS_1892_DescribeAIS_ObjManual ORDER BY om_obj_id
go
select 'DONE'
go