create table stage.nsi_n021_tmp as
    SELECT id_zap b_id
	, case when id_lekp is null then 0
			when n20.id is null then -1
			else n20.id end as lekp_id
    , code_sh cd
	, COALESCE(datebeg,'01.01.2000') start_dt
	, case when cast(COALESCE(dateend,'01.01.2999') as date) > now()then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_n021 as n21
LEFT JOIN (
	select id, cd from
		(select id, cd, RANK() OVER (PARTITION BY cd ORDER BY end_dt DESC) rank from dds.nsi_n020) n020rnk
		where rank = 1 ) n20
	ON n20.cd = n21.id_lekp
;