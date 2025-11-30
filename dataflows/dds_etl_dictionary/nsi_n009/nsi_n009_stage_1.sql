create table stage.nsi_n009_tmp as
    SELECT id_m_d b_id
        , case when ds_mrf is null then 0
                when mkb.id is null then -1
                else mkb.id end as ds_mrf_id
        , case when id_mrf is null then 0
                when n7.id is null then -1
                else n7.id end as mrf_id
        , COALESCE(datebeg,'01.01.2000') start_dt
        , case when cast(COALESCE(dateend,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
    FROM ods_nsi.nsi_n009 as n9
    LEFT JOIN (
        select id, b_id, cd from
            (select id, b_id, cd, RANK() OVER (PARTITION BY cd ORDER BY end_dt DESC) rank from dds.nsi_mkb10) mkb_rank
            where rank = 1 ) mkb
        ON mkb.cd = n9.ds_mrf
    LEFT JOIN (
        select id, b_id from
            (select id, b_id, RANK() OVER (PARTITION BY b_id ORDER BY end_dt DESC) rank from dds.nsi_n007) n07rnk
            where rank = 1 ) n7
        ON n7.b_id = n9.id_mrf
    ;