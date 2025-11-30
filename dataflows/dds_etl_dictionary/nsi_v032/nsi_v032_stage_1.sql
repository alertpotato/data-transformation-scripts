create table stage.nsi_v032_tmp as
SELECT schedruggrcd cd, name name
	, case when schemcode is null then 0 
			when v30.id is null then -1 
			else v30.id end as schem_id
	, case when right(v32.schedruggrcd,1) is null then 0 
			when v31.id is null then -1 
			else v31.id end as drug_group_id
	,COALESCE(datebeg,'01.01.2000') start_dt
	,case when cast(COALESCE(dateend,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_v032 v32
LEFT JOIN (
	select id, cd from 
		(select id, cd, RANK() OVER (PARTITION BY cd ORDER BY end_dt DESC) rank from dds.nsi_v030) v30rank where rank = 1 ) v30 
		ON v30.cd = v32.schemcode
LEFT JOIN (
	select id, cd from 
		(select id, cd, RANK() OVER (PARTITION BY cd ORDER BY end_dt DESC) rank from dds.nsi_v031) v31rank where rank = 1 ) v31 
	ON v31.cd = cast(right(v32.schedruggrcd,1) as numeric)
;