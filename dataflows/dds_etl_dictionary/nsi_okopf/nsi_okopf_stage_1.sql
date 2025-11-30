create table stage.nsi_okopf_tmp as
SELECT  code cd
	, name name
	, '01.01.2000' start_dt
	, '01.01.2999' end_dt
FROM ods_nsi.rst_okopf 
;