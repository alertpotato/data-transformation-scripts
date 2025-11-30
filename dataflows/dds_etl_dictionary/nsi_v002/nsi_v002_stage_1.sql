create table stage.nsi_v002_tmp as
SELECT idpr b_id, prname name
	,COALESCE(datebeg,'01.01.2000') start_dt
	,case when cast(COALESCE(dateend,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_v002
;