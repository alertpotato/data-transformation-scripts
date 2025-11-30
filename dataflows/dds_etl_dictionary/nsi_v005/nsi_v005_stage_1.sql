create table stage.nsi_v005_tmp as
SELECT idpol b_id, polname name
	, cast ('01.01.2000' as date) as start_dt
	, cast ('01.01.2999' as date) as end_dt
FROM ods_nsi.nsi_v005
;