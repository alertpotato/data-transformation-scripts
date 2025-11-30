create table stage.nsi_v031_tmp as
SELECT druggroupcode cd, druggroup name
	, manindmnn man_ind_mnn_flg
	,COALESCE(datebeg,'01.01.2000') start_dt
	,case when cast(COALESCE(dateend,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_v031
;