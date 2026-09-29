SET NOCOUNT ON
SELECT cl_obj_id, cl_obj_name, cl_field, cl_action, cl_old, cl_new, cl_user, cl_host, cl_at, cl_comment
FROM AS_1892_DescribeAIS_ChangeLog
ORDER BY cl_at DESC
go
SELECT om.om_obj_id, o.obj_name, om_approved, om_status, om_by, om_at, om_note
FROM AS_1892_DescribeAIS_ObjManual om
LEFT JOIN AS_1892_DescribeAIS_Obj o ON o.obj_id = om.om_obj_id
ORDER BY om.om_obj_id
go
select 'DONE'
go