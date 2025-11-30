create table stage.nsi_n010_tmp as
SELECT id_igh b_id, kod_igh cd, igh_name name
	,COALESCE(datebeg,'01.01.2000') start_dt
	,case when cast(COALESCE(datebeg,'01.01.2999') as date)>now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_n010
;