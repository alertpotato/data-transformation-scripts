create table stage.nsi_v016_dtrule_tmp as --172 rows
SELECT ods_dt_id dt_id
	, case when rule is null then 0 
			when v17.id is null then -1 
			else v17.id end as dr_id
	, v16.iddt as v16_kod
	, coalesce(v16.datebeg,'01.01.2000') as v16_d_beg
	, coalesce(v16.dateend,'01.01.2999') as v16_d_end
	, '01.01.2000' as start_dt
	, '01.01.2999' as end_dt
FROM ods_nsi.nsi_v016_dtrule as v16dtr
left join ods_nsi.nsi_v016 as v16 ON v16.ods_id = v16dtr.ods_dt_id
LEFT JOIN (
	select id, b_id from 
		(select id, b_id, RANK() OVER (PARTITION BY b_id ORDER BY end_dt DESC) rank from dds.nsi_v017) v17rank 
		where rank = 1 ) v17 
	ON v17.b_id = cast(v16dtr.rule as numeric)
;