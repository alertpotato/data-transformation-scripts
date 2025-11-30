/*
   Заполнение таблицы dma.dn_check_incl
   Версия: 2
   Дата: 29.01.2024
   Автор: Каменев Д.В.
*/


insert into dma.dn_check_incl
(
    master_person_id,
    sl_id,
    usl_ok_id,
    usl_ok_cd,
    ds_id,
    ds_cd,
    ds_v_cd,
    ds_pr_flg,
    out_dt,
    lpu_id,
    mo_cd,
    c_zab_id,
    c_zab_cd,
    region_cd,
    period_cd,
    insert_dttm,
    update_dttm,
    z_sl_id
)
with nsi_ds as 
(
    select ds.ds_id
    from dds.dma_nsi_ds_group as ds
    where ds.group_rh_id in (1,2,3,4,5,6,7,8,9,10,11,12,18,19)
),
min_out_dt as
(
    select 
        sl.master_person_id                      as master_person_id,
        sl.id                                    as sl_id,
        sl.z_sl_id                               as z_sl_id,
        coalesce(zsl.usl_ok_u_id, zsl.usl_ok_id) as usl_ok_id,
        ds.ds_id                                 as ds_id,
        ds.ds_v_cd                               as ds_v_cd,
        ds.ds_pr_flg                             as ds_pr_flg,
        sl.out_dt                                as out_dt,
        zsl.lpu_id                               as lpu_id,
        sl.c_zab_id                              as c_zab_id,
        sl.region_cd                             as region_cd,
        sl.period_cd                             as period_cd,
        rank() over(partition by sl.master_person_id, ds.ds_id, zsl.lpu_id order by sl.out_dt asc) as "rank",
        extract (year from age(sl.out_dt, mp.birth_dt)) as "age"
    from dds.sl as sl
    join dds.z_sl as zsl
    on zsl.id = sl.z_sl_id
        and sl.period_cd = {{ params.period_cd }}
    join dds.sl_ds as ds 
    on ds.sl_id = sl.id 
        and ds.ds_v_cd = 1
    join nsi_ds as nd on nd.ds_id = ds.ds_id
    join dds.master_person as mp on mp.id = sl.master_person_id
    where 1 = 1
        and (zsl.usl_ok_id <> 4 or zsl.usl_ok_u_id <> 4)
        and mp.id != 0
        and mp.id is not null
        and (ds.ds_pr_flg = 1 or sl.c_zab_id = 2)
)
select
    master_person_id,
    sl_id,
    usl_ok_id,
    v006.b_id as usl_ok_cd,
    ds_id,
    mkb10.cd as ds_cd,
    ds_v_cd,
    ds_pr_flg,
    out_dt,
    lpu_id,
    f003.nam_mok as mo_cd,
    c_zab_id,
    v027.b_id as c_zab_cd,
    region_cd,
    period_cd,
    current_timestamp as insert_dttm,
    current_timestamp as update_dttm,
    z_sl_id
from min_out_dt
join dds.nsi_v006      as v006  on v006.id = usl_ok_id
join dds.nsi_mkb10     as mkb10 on mkb10.id = ds_id
join dds.nsi_f003      as f003  on f003.id = lpu_id
left join dds.nsi_v027 as v027  on v027.id = c_zab_id
where "age" >= 18
    and "rank" = 1;