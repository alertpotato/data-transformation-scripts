create table stage.nsi_treatment_vmp_tmp as
SELECT id b_id, treatment name
	, COALESCE(date_begin,'01.01.2000') start_dt
	, case when cast(COALESCE(date_end,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(date_end,'01.01.2999') end as end_dt
FROM ods_nsi.rmz_treatment_vmp_620
;