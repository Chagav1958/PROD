SET NOCOUNT ON
SELECT cl_obj_id, cl_obj_name, cl_field, cl_action, cl_old, cl_new, cl_comment,
       convert(varchar(19), cl_at) cl_at
FROM AS_1892_DescribeAIS_ChangeLog
ORDER BY cl_at
go
select 'DONE'
go