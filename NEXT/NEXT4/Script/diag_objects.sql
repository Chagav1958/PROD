SET NOCOUNT ON
SELECT obj_kind, obj_type, count(*) cnt FROM AS_1892_DescribeAIS_Obj GROUP BY obj_kind, obj_type ORDER BY obj_kind, obj_type
go
SELECT om_obj_id, om_approved, om_status, o.obj_name
FROM AS_1892_DescribeAIS_ObjManual om
LEFT JOIN AS_1892_DescribeAIS_Obj o ON o.obj_id = om.om_obj_id
go
select 'DONE'
go