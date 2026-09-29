SET NOCOUNT ON
SELECT lnk_id, lnk_from_obj, lnk_to_obj, lnk_dep, lnk_ctx FROM AS_1892_DescribeAIS_Lnk WHERE lnk_to_obj = 'inserted' AND lnk_from_obj LIKE 'tu_ais_cat%'
go
select 'DONE'
go