create table stage.nsi_v037_tmp as
SELECT case --when usl_id is null then 0 
			when method_vmp.id is null then -1 
			else method_vmp.id end as method_vmp_id
	, code cd, parameter parameter_cd, comment comment
	, COALESCE(datebeg,'01.01.2000') start_dt
	, case when cast(COALESCE(dateend,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_v037 as v37
LEFT JOIN (
	select id, b_id from 
		(select id, b_id, RANK() OVER (PARTITION BY b_id ORDER BY end_dt DESC) rank from dds.nsi_method_vmp) m_rank 
		where rank = 1 ) method_vmp 
	ON method_vmp.b_id = v37.code
;