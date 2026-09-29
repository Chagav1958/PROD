SET NOCOUNT ON
SELECT obj_db, count(*) cnt FROM AS_1892_DescribeAIS_Obj GROUP BY obj_db
go
SELECT TOP 10 obj_lib, count(*) cnt FROM AS_1892_DescribeAIS_Obj WHERE obj_kind = 'SQL' GROUP BY obj_lib ORDER BY cnt DESC
go
SELECT TOP 10 obj_lib, count(*) cnt FROM AS_1892_DescribeAIS_Obj WHERE obj_kind = 'PB' GROUP BY obj_lib ORDER BY cnt DESC
go
SELECT count(*) lnk_cnt FROM AS_1892_DescribeAIS_Lnk
go
SELECT count(*) q_cnt FROM AS_1892_DescribeAIS_Queue
go
SELECT sl_code, sl_title FROM AS_1892_DescribeAIS_StatusList ORDER BY sl_order
go
SELECT obj_db, count(*) cnt FROM AS_1892_DescribeAIS_Obj WHERE obj_name LIKE '%mis%' OR obj_lib LIKE '%mis%' GROUP BY obj_db
go
select 'DONE'
go