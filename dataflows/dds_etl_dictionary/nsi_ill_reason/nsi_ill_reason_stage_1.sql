create table stage.nsi_ill_reason_tmp as
SELECT id b_id, name name
	, '01.01.2000' start_dt
	, '01.01.2999' end_dt
FROM ods_nsi.nsi_ill_reason
;