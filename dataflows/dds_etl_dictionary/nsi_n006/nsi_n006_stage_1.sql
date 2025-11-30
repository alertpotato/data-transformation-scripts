create table stage.nsi_n006_tmp as
    SELECT id_gr b_id
        , case when ds_gr is null then 0
                when mkb.id is null then -1
                else mkb.id end as ds_gr_id
        , case when id_st is null then 0
                when n2.id is null then -1
                else n2.id end as st_id
        , case when id_t is null then 0
                when n3.id is null then -1
                else n3.id end as t_id
        , case when id_n is null then 0
                when n4.id is null then -1
                else n4.id end as n_id
		, case when id_m is null then 0
                when n5.id is null then -1
                else n5.id end as m_id
        , COALESCE(datebeg,'01.01.2000') start_dt
        , case when cast(COALESCE(dateend,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
    FROM ods_nsi.nsi_n006 as n6
    LEFT JOIN (
        select id, b_id, cd from
            (select id, b_id, cd, RANK() OVER (PARTITION BY cd ORDER BY end_dt DESC) rank from dds.nsi_mkb10) mkb_rank
            where rank = 1 ) mkb
        ON mkb.cd = n6.ds_gr
    LEFT JOIN (
        select id, b_id from
            (select id, b_id, RANK() OVER (PARTITION BY b_id ORDER BY end_dt DESC) rank from dds.nsi_n002) n2rnk
            where rank = 1 ) n2
        ON n2.b_id = n6.id_st
    LEFT JOIN (
        select id, b_id from
            (select id, b_id, RANK() OVER (PARTITION BY b_id ORDER BY end_dt DESC) rank from dds.nsi_n003) n3rnk
            where rank = 1 ) n3
        ON n3.b_id = n6.id_t
	LEFT JOIN (
        select id, b_id from
            (select id, b_id, RANK() OVER (PARTITION BY b_id ORDER BY end_dt DESC) rank from dds.nsi_n004) n4rnk
            where rank = 1 ) n4
        ON n4.b_id = n6.id_n
	LEFT JOIN (
        select id, b_id from
            (select id, b_id, RANK() OVER (PARTITION BY b_id ORDER BY end_dt DESC) rank from dds.nsi_n005) n5rnk
            where rank = 1 ) n5
        ON n5.b_id = n6.id_m
;