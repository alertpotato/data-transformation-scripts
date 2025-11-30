create table stage.nsi_v024_tmp as
SELECT 0 as local_flg, 0 as region_cd, iddkk cd, dkkname name
	,COALESCE(datebeg,'01.01.2000') start_dt
	,case when cast(COALESCE(dateend,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_v024
;