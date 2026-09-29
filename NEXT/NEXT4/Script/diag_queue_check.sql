SET NOCOUNT ON
SELECT count(*) q_cnt FROM AS_1892_DescribeAIS_Queue
go
SELECT TOP 5 q_obj_id, q_parent, q_status FROM AS_1892_DescribeAIS_Queue WHERE q_parent NOT LIKE 'ENTRY%' AND q_parent NOT LIKE 'auto:%'
go
select 'DONE'
go