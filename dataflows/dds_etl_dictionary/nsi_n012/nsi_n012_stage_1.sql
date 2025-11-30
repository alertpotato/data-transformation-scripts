create table stage.nsi_n012_tmp as
    SELECT id_i_d b_id
        , case when ds_igh is null then 0
                when mkb.id is null then -1
                else mkb.id end as ds_igh_id
        , case when id_igh is null then 0
                when n010.id is null then -1
                else n010.id end as igh_id
        , COALESCE(datebeg,'01.01.2000') start_dt
        , case when cast(COALESCE(dateend,'01.01.2999') as date) > now() then '01.01.2999' else COALESCE(dateend,'01.01.2999') end as end_dt
    FROM ods_nsi.nsi_n012 as n12
    LEFT JOIN (
        select id, b_id, cd from
            (select id, b_id, cd, RANK() OVER (PARTITION BY cd ORDER BY end_dt DESC) rank from dds.nsi_mkb10) mkb_rank
            where rank = 1 ) mkb
        ON mkb.cd = n12.ds_igh
    LEFT JOIN (
        select id, b_id from
            (select id, b_id, RANK() OVER (PARTITION BY b_id ORDER BY end_dt DESC) rank from dds.nsi_n010) n10rnk
            where rank = 1 ) n010
        ON n010.b_id = n12.id_igh
    ;