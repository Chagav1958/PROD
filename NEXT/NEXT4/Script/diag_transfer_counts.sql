SET NOCOUNT ON
SELECT count(*) new_lnk FROM AS_1892_DescribeAIS_Lnk WHERE lnk_id > 547516
go
SELECT count(*) total_lnk FROM AS_1892_DescribeAIS_Lnk
go
SELECT count(*) total_obj FROM AS_1892_DescribeAIS_Obj
go
select 'DONE'
go