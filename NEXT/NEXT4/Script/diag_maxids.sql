SET NOCOUNT ON
SELECT max(obj_id) max_obj FROM AS_1892_DescribeAIS_Obj
go
SELECT max(lnk_id) max_lnk FROM AS_1892_DescribeAIS_Lnk
go
select 'DONE'
go