create table stage.nsi_med_usl_tmp as
SELECT id b_id, s_code cd, name name
	, '01.01.2000' start_dt
	, case when cast(COALESCE(dateout,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(dateout,'01.01.2999') end as end_dt
FROM ods_nsi.rmz_med_serv_1070  
;