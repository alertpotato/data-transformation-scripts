create table stage.nsi_n017_tmp as
SELECT id_tluch b_id, tluch_name name
	, COALESCE(datebeg,'01.01.2000') start_dt
	, case when cast(COALESCE(dateend,'01.01.2999') as date)>now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_n017
;