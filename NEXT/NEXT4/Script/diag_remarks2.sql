SET NOCOUNT ON
SELECT obj_kind, obj_db, count(*) cnt FROM AS_1892_DescribeAIS_Obj GROUP BY obj_kind, obj_db ORDER BY obj_kind, obj_db
go
SELECT count(*) mis_links FROM AS_1892_DescribeAIS_Lnk WHERE lnk_from_obj IN (SELECT obj_name FROM AS_1892_DescribeAIS_Obj WHERE obj_db = 'mis')
go
SELECT TOP 8 obj_name, obj_kind, obj_type, obj_lib, obj_db FROM AS_1892_DescribeAIS_Obj WHERE obj_db = 'mis' ORDER BY obj_name
go
SELECT TOP 5 lnk_from_obj, lnk_to_obj, lnk_dep FROM AS_1892_DescribeAIS_Lnk WHERE lnk_from_obj IN (SELECT obj_name FROM AS_1892_DescribeAIS_Obj WHERE obj_db = 'mis')
go
select 'DONE'
go