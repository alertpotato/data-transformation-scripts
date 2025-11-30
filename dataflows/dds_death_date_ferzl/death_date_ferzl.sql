--Написание алгоритма обновления dds.death_info из данных ФЕРЗЛ


-- п2 - Добавление в dds.death_info
-- Нужно сделать, чтобы при обработке данных ФЕРЗЛ в dds.death_info записывались все даты смерти 
-- в разрезе персоны и самой даты. (т.е. если для персоны несколько разных дат смерти, 
-- они все должны быть в dds.death_info). 
-- Одна персона это один dds.master_person.id. 
-- В поле erzl_period должно попасть значение из поля ods_erzl.oms_zl.period только уже датой, 
-- и с самым меньшим значением для этой персоны и даты.

drop table if exists erzl_oms_zl_tmp;
create temp table erzl_oms_zl_tmp as
select
    id as master_person_id,
    oip,
    period::date as erzl_period,
    cancel_date::date as death_dt
from 
    (select 
         mp.id, 
         period, 
         cancel_date,
         z.oip,
         min(z."period") over (partition by  mp.id, z.cancel_date, z."period" ) min_per,
         row_number()over (partition by  mp.id, z.cancel_date order by z.cancel_date, z."period"  ) rn
     from ods_erzl.oms_zl z 
     join dds.master_person mp on mp.oip = z.oip and mp.enp_num = trim(z.enp)
     where 
         z.cancel_date is not null 
         and z.status::int = 0  -- died
    ) s
where rn = 1
distributed by (master_person_id);



insert into dds.death_info(
    id, master_person_id, death_dt, death_src_id, region_cd, 
    insert_dttm, update_dttm, erzl_period)  
select 
    nextval('dds.death_info_id_seq'::regclass) as id,
    master_person_id,
    death_dt,
    1 as death_src_id,
    0 as region_cd,
    now() as insert_dttm,
    now() as update_dttm,
    erzl_period
from erzl_oms_zl_tmp t   
where not exists(select 1 from dds.death_info di 
                 where 
                     di.master_person_id = t.master_person_id
                     and di.death_dt = t.death_dt
                     and di.death_src_id = 1
                     and di.erzl_period = t.erzl_period
                ) 
order by master_person_id,death_dt,erzl_period;


-- п3 - В dds.death_info записывались NULL в поле death_dt
-- дата смерти из death_info где источник не ферзл
-- (из любого источника в dds.death_info по этой персоне была вычислена дата смерти)
drop table if exists death_info_tmp;
create temp table death_info_tmp as
select  
    distinct di.master_person_id, death_dt
from dds.death_info di 
where death_src_id <> 1  
    and death_dt is not null
distributed by (master_person_id);



-- данные для вставки в death_info с death_info = NULL
drop table if exists ods_erzl_ins_tmp; 
create temp table ods_erzl_ins_tmp as
select distinct
    master_person_id, 
    min(erzl_period) over(partition by master_person_id, death_info_dt) as min_erzl_period
from (select
          distinct 
          mp.id as master_person_id,
          z.oip,
          z.period::date as erzl_period,
          z.cancel_date::date as death_dt,
          t.death_dt as death_info_dt
      from ods_erzl.oms_zl z --ods_erzl_oms_zl_temp z --!! for test
      join dds.master_person mp on mp.oip = z.oip and mp.enp_num = trim(z.enp)
      join death_info_tmp t on t.master_person_id = mp.id and  z."period"::date > t.death_dt
      where 
          z.status::int = 1 
     ) s
distributed by (master_person_id);     

insert into dds.death_info(
    id, master_person_id, death_dt, death_src_id, region_cd, 
    insert_dttm, update_dttm, erzl_period)  
select 
    nextval('dds.death_info_id_seq'::regclass) as id,
    master_person_id,
    null::date as death_dt,
    1 as death_src_id,
    0 as region_cd,
    now() as insert_dttm,
    now() as update_dttm,
    min_erzl_period as erzl_period
from ods_erzl_ins_tmp t   
where not exists(select 1 from dds.death_info di 
                 where 
                      di.master_person_id = t.master_person_id
                      and di.death_dt is null 
                      and di.death_src_id = 1
                      and di.erzl_period = t.min_erzl_period
                ); 

--------------------------------------------------------------------------------------
