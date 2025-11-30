create table stage.nsi_v019_tmp as
SELECT idhm b_id, hmname name, diag diag, hvid hvid_cd, hgr hgr_num
	, case when idmodp is null then null 
			when v22.id is null then -1 
			else v22.id end as modp_id
	, COALESCE(datebeg,'01.01.2000') start_dt
	, case when cast(COALESCE(dateend,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_v019 as v19
LEFT JOIN (
	select id, b_id from 
		(select id, b_id, row_number() OVER (PARTITION BY b_id ORDER BY end_dt DESC) nbr from dds.nsi_v022) v22rank 
		where nbr = 1 ) v22 
	ON v22.b_id = v19.idmodp
;