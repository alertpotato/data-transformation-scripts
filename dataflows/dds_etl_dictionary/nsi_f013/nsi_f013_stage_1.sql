create table stage.nsi_f013_tmp as
SELECT case when smocod is null then 0
			when f2.id is null then -1
			else f2.id end as smo_id,
	codpvp cd,
	address,
	phone,
    COALESCE(datebeg,'01.01.2000') start_dt,
    case when cast(COALESCE(dateend,'01.01.2999') as date)>now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_f013 as f13
LEFT JOIN (
    select id, smo_cd from
        (select id, smo_cd, RANK() OVER (PARTITION BY smo_cd ORDER BY end_dt DESC) rank from dds.nsi_f002) f2rank
        where rank = 1) f2
    ON f2.smo_cd = f13.smocod
;