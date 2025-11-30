create table stage.nsi_n008_tmp as
SELECT id_r_m b_id
	, case when id_mrf is null then 0 
			when n7.id is null then -1 
			else n7.id end as mrf_id
	, r_m_name name
	, COALESCE(datebeg,'01.01.2000') start_dt
	, case when cast(COALESCE(dateend,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_n008 as n8
LEFT JOIN (
	select id, b_id from 
		(select id, b_id, RANK() OVER (PARTITION BY b_id ORDER BY end_dt DESC) rank from dds.nsi_n007) n7_rank 
		where rank = 1 ) n7 
	ON n7.b_id = cast(n8.id_mrf as numeric)
;