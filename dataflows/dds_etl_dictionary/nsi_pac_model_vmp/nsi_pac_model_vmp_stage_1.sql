create table stage.nsi_pac_model_vmp_tmp as
SELECT id b_id, model name, razdel razdel_cd
	, COALESCE(date_begin,'01.01.2000') start_dt
	, case when cast(COALESCE(date_end,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(date_end,'01.01.2999') end as end_dt
FROM ods_nsi.rmz_pac_model_vmp_360
;