SET NOCOUNT ON
SELECT count(*) obj_total FROM AS_1892_DescribeAIS_Obj
go
SELECT obj_db, count(*) cnt FROM AS_1892_DescribeAIS_Obj GROUP BY obj_db ORDER BY obj_db
go
SELECT count(*) lnk_total FROM AS_1892_DescribeAIS_Lnk
go
SELECT count(*) mis_to_mis FROM AS_1892_DescribeAIS_Lnk WHERE lnk_from_obj IN (SELECT obj_name FROM AS_1892_DescribeAIS_Obj WHERE obj_db = 'mis') AND lnk_to_obj IN (SELECT obj_name FROM AS_1892_DescribeAIS_Obj WHERE obj_db = 'mis')
go
SELECT count(*) to_mis_tables FROM AS_1892_DescribeAIS_Lnk WHERE lnk_to_obj IN (SELECT obj_name FROM AS_1892_DescribeAIS_Obj WHERE obj_lib IN ('mis|Tables', 'mis|Views'))
go
select 'DONE'
go