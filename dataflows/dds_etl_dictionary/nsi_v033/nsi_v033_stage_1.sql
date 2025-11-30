create table stage.nsi_v033_tmp as
SELECT schedruggrcd cd
	, case when v33.schedruggrcd is null then 0 
			when v32.id is null then -1 
			else v32.id end as schem_drug_group_id
	, drugcode drug_cd
	,COALESCE(datebeg,'01.01.2000') start_dt
	,case when cast(COALESCE(dateend,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_v033 as v33
LEFT JOIN (
	select id, cd from 
		(select id, cd, RANK() OVER (PARTITION BY cd ORDER BY end_dt DESC) rank from dds.nsi_v032) v31rank where rank = 1 ) v32
	ON v32.cd = v33.schedruggrcd
;