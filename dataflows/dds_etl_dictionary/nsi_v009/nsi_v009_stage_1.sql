create table stage.nsi_v009_tmp as
SELECT idrmp b_id, rmpname name
	, case when dl_uslov is null then 0 
			when v6.id is null then -1 
			else v6.id end as dl_uslov_id
	, COALESCE(datebeg,'01.01.2000') start_dt
	, case when cast(COALESCE(dateend,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_v009 as v9
LEFT JOIN (
	select id, b_id from 
		(select id, b_id, RANK() OVER (PARTITION BY b_id ORDER BY end_dt DESC) rank from dds.nsi_v006) v6rank 
		where rank = 1 ) v6 
	ON v6.b_id = v9.dl_uslov
;