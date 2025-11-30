create table stage.nsi_n011_tmp as
    SELECT id_r_i b_id
	, case when id_igh is null then 0
			when n10.id is null then -1
			else n10.id end as igh_id
    , kod_r_i cd
    , r_i_name name
	, COALESCE(datebeg,'01.01.2000') start_dt
	, case when cast(COALESCE(dateend,'01.01.2999') as date) > now()then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
FROM ods_nsi.nsi_n011 as n11
LEFT JOIN (
	select id, b_id from
		(select id, b_id, RANK() OVER (PARTITION BY b_id ORDER BY end_dt DESC) rank from dds.nsi_n010) n010rnk
		where rank = 1 ) n10
	ON n10.b_id = n11.id_igh
;