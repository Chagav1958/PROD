SET NOCOUNT ON
SELECT obj_id, obj_name, obj_kind, obj_src, obj_lib FROM AS_1892_DescribeAIS_Obj WHERE obj_id > 7030 ORDER BY obj_id
go
select 'DONE'
go