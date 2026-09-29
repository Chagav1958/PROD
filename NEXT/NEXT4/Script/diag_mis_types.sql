SET NOCOUNT ON
SELECT obj_type, count(*) cnt FROM AS_1892_DescribeAIS_Obj WHERE obj_db = 'mis' GROUP BY obj_type ORDER BY cnt DESC
go
SELECT obj_type, count(*) cnt FROM AS_1892_DescribeAIS_Obj WHERE obj_db = 'golden' GROUP BY obj_type ORDER BY cnt DESC
go
select 'DONE'
go