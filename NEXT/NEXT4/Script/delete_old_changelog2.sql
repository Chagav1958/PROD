SET NOCOUNT ON
DELETE FROM AS_1892_DescribeAIS_ChangeLog
WHERE cl_obj_id = 2627
  AND cl_field = 'approved'
  AND cl_action IN ('set','clear')
  AND cl_old = cl_new  -- артефакт: значение не менялось
go
SELECT 'Deleted:', @@ROWCOUNT
go
SELECT cl_obj_id, cl_obj_name, cl_field, cl_action, cl_old, cl_new, cl_comment, cl_at
FROM AS_1892_DescribeAIS_ChangeLog
ORDER BY cl_at DESC
go
select 'DONE'
go