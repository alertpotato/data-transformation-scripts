create table stage.nsi_v036_tmp as
SELECT case --when usl_id is null then 0 
			when med_usl.id is null then -1 
			else med_usl.id end as usl_id
	, s_code cd, parameter parameter_cd, comment comment
	, COALESCE(datebeg,'01.01.2000') start_dt
	, case when cast(COALESCE(dateend,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_v036 as v36
LEFT JOIN (
	select id, cd from 
		(select id, cd, RANK() OVER (PARTITION BY cd ORDER BY end_dt DESC) rank from dds.nsi_med_usl) mu_rank 
		where rank = 1 ) med_usl 
	ON med_usl.cd = v36.s_code
;