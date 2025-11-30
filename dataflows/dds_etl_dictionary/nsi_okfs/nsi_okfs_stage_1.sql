create table stage.nsi_okfs_tmp as
SELECT name name
	, code cd 
	, '01.01.2000' start_dt
	, '01.01.2999' end_dt
FROM ods_nsi.rst_okfs as ods
;