/*
   Заполнение таблицы dma.dn_placement_info 
   Версия: 2
   Дата: 29.01.2024
   Автор: Каменев Д.В.
*/

drop table if exists dn_placement_info_tmp1;

create temporary table dn_placement_info_tmp1 as 
select ds.ds_id
from dds.dma_nsi_ds_group as ds
where ds.group_rh_id in (1,2,3,4,5,6,7,8,9,10,11,12,18,19);

drop table if exists dn_placement_info_tmp2;

create temporary table dn_placement_info_tmp2 as
select 
    sl.master_person_id as master_person_id,
    sl.id               as sl_id,
    ds.ds_id            as ds_id,
    ds.ds_v_cd          as ds_v_cd,
    sl.dn_id            as dn_id,
    sl.in_dt            as in_dt,
    sl.region_cd        as region_cd,
    sl.period_cd        as period_cd,
    sl.out_dt           as out_dt,
    sl.z_sl_id          as z_sl_id
from dds.sl_ds as ds
join dds.sl as sl on ds.sl_id = sl.id
where sl.dn_id = 2
    and sl.period_cd = {{ params.period_cd }}; 

drop table if exists dn_placement_info_tmp3;

create temporary table dn_placement_info_tmp3 as
select 
    ds.master_person_id,
    ds.sl_id,
    ds.z_sl_id,
    coalesce(zsl.usl_ok_u_id, zsl.usl_ok_id) as usl_ok_id,
    ds.ds_id,
    ds.ds_v_cd,
    ds.dn_id,
    ds.in_dt,
    zsl.lpu_id,
    ds.region_cd,
    ds.period_cd,
    extract(year from age(ds.out_dt, mp.birth_dt)) as "age"
from dn_placement_info_tmp2 as ds
join dn_placement_info_tmp1 as nd on nd.ds_id = ds.ds_id 
join dds.z_sl as zsl on zsl.id = ds.z_sl_id
join dds.master_person as mp on mp.id = ds.master_person_id
where 1 = 1 
    and mp.id != 0 
    and mp.id is not null;


insert into dma.dn_placement_info 
(
    master_person_id,
    sl_id,
    usl_ok_id,
    usl_ok_cd,
    ds_id,
    ds_cd,
    ds_v_cd,
    dn_id,
    in_dt,
    lpu_id,
    mo_cd,
    region_cd,
    period_cd,
    update_dttm,
    insert_dttm,
    z_sl_id
)
select 
    t.master_person_id,
    t.sl_id,
    t.usl_ok_id,
    v006.b_id as usl_ok_cd,
    t.ds_id,
    mkb10.id as ds_cd,
    t.ds_v_cd,
    t.dn_id,
    t.in_dt,
    t.lpu_id,
    f003.nam_mok as mo_cd,
    t.region_cd,
    t.period_cd,
    current_timestamp as insert_dttm,
    current_timestamp as update_dttm,
    t.z_sl_id
from dn_placement_info_tmp3 as t
join dds.nsi_v006 as v006 on v006.id = t.usl_ok_id
join dds.nsi_mkb10 as mkb10 on mkb10.id = t.ds_id 
join dds.nsi_f003 as f003 on f003.id = t.lpu_id
where "age" >= 18;
