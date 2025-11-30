create table stage.nsi_n003_tmp as
SELECT id_t b_id
	, case when ds_t is null then 0
			when mkb.id is null then -1
			else mkb.id end as ds_t_id
	, kod_t cd
    , t_name name
	, COALESCE(datebeg,'01.01.2000') start_dt
	, case when cast(COALESCE(dateend,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_n003 as n3
LEFT JOIN (
	select id, cd from
		(select id, cd, RANK() OVER (PARTITION BY cd ORDER BY end_dt DESC) rank from dds.nsi_mkb10) mkb_rank
		where rank = 1 ) mkb
	ON mkb.cd = n3.ds_t
;