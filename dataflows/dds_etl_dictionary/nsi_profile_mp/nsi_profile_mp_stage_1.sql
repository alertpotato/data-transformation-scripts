create table stage.nsi_profile_mp_tmp as
SELECT id b_id, profile name
	, '01.01.2000' start_dt
	, '01.01.2999' end_dt
FROM ods_nsi.rmz_profile_mp_1119
;