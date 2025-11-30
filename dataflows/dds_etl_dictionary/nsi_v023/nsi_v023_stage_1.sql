create table stage.nsi_v023_tmp as
SELECT 0 as local_flg, 0 as region_cd
	, case when idump is null then 0 
			when v6.id is null then -1 
			else v6.id end as ump_id
	, k_ksg cd, n_ksg name, koef_z koef_z
	, COALESCE(datebeg,'01.01.2000') start_dt
	, case when cast(COALESCE(dateend,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_v023 as v23
LEFT JOIN (
	select id, b_id from 
		(select id, b_id, RANK() OVER (PARTITION BY b_id ORDER BY end_dt DESC) rank from dds.nsi_v006) v6rank 
		where rank = 1 ) v6 
	ON v6.b_id = v23.idump
;