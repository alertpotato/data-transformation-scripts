create table stage.nsi_n004_tmp as
SELECT id_n b_id
	, case when ds_n is null then 0
			when mkb.id is null then -1
			else mkb.id end as ds_n_id
	, kod_n cd
    , n_name name
	, COALESCE(datebeg,'01.01.2000') start_dt
	, case when cast(COALESCE(dateend,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_n004 as n4
LEFT JOIN (
	select id, b_id, cd from
		(select id, b_id, cd, RANK() OVER (PARTITION BY cd ORDER BY end_dt DESC) rank from dds.nsi_mkb10) mkb_rank
		where rank = 1 ) mkb
	ON mkb.cd = n4.ds_n
;