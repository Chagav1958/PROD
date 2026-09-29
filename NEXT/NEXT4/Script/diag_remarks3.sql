SET NOCOUNT ON
SELECT count(*) to_mis FROM AS_1892_DescribeAIS_Lnk WHERE lnk_to_obj IN (SELECT obj_name FROM AS_1892_DescribeAIS_Obj WHERE obj_db = 'mis')
go
SELECT count(*) mis_to_mis FROM AS_1892_DescribeAIS_Lnk WHERE lnk_from_obj IN (SELECT obj_name FROM AS_1892_DescribeAIS_Obj WHERE obj_db = 'mis') AND lnk_to_obj IN (SELECT obj_name FROM AS_1892_DescribeAIS_Obj WHERE obj_db = 'mis')
go
SELECT count(*) golden_links FROM AS_1892_DescribeAIS_Lnk WHERE lnk_from_obj IN (SELECT obj_name FROM AS_1892_DescribeAIS_Obj WHERE obj_db = 'golden')
go
select 'DONE'
go