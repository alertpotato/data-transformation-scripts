--Написание алгоритма обновления dds.death_info из данных по счетам ФОМС и данных ФМО.

-- 1. Добавление. 
-- По всем персонам для которых есть не нулевая death_dt в dds.person, 
-- все варианты region_cd и death_dt должны быть в dds.death_info. 
-- И ничего лишнего быть не должно.
-- region_cd Филова подтянет в dds.person

insert into dds.death_info(id, master_person_id, death_dt, region_cd, death_src_id, insert_dttm, update_dttm) 
select 
    nextval('dds.death_info_id_seq'::regclass) as id,
    master_person_id,
    death_dt,
    region_cd,
    death_src_id,
    now() as insert_dttm,
    now() as update_dttm
from(select distinct 
         p.master_person_id,
         p.death_dt,
         p.region_cd,
         4 as death_src_id
     from dds.person p 
     where p.death_dt is not null 
         and p.master_person_id <> 0
         and not exists(select 1 from dds.death_info di -- то чего нет - ничего лишнего
                            where di.master_person_id = p.master_person_id 
                                and di.death_src_id = 4 
                                and di.region_cd = p.region_cd 
                                and di.death_dt = p.death_dt 
                       )
    ) t;                  


-- 2. обновление - обновления данных в таблице dds.person происходит через удаление из dds.person
   
-- 3. удаление 
-- 1 способ - ввести в dds.death_info поле person_id и сравнивать есть ли person_id в dds.person и 
--            если нет в dds.person то удалять из dds.death_info
-- (? если в таблице dds.person есть несколько записей с одинаковым набором master_person_id, death_dt, region_cd)   
--      какой person_id записывать в dds.death_info ? наверно можно любой ?, 
--      так как в случае обновления dds.person по одному счету удаляются и вновь записываются все записи   
-- 2 способ - сравнивать таблицу dds.death_info и dds.person по полям master_person_id, death_dt, region_cd
--            если в dds.death_info с death_src_id = 4 есть записи, 
--            а в dds.person по полям master_person_id, death_dt, region_cd нет записей
--            то из dds.death_info с death_src_id = 4 удаляем записи по условию отсутствия в dds.person                     
-- пока реализация 2 способа
drop table if exists death_info_tmp;
create temp table death_info_tmp as
select distinct 
    master_person_id,
    death_dt,
    region_cd,
    death_src_id
from dds.death_info di
where 
    not exists(select 1 from dds.person p 
                   where p.death_dt is not null 
                       and p.master_person_id <> 0
                       and p.master_person_id = di.master_person_id 
                       and di.master_person_id = p.master_person_id 
                       and di.region_cd = p.region_cd 
                       and di.death_dt = p.death_dt
              )
    and di.death_src_id = 4;
   
-- удаляем
delete from dds.death_info p
using death_info_tmp t
where p.master_person_id = t.master_person_id
    and p.death_dt = t.death_dt
    and p.region_cd = t.region_cd 
    and p.death_src_id = 4;


-- 3. обновление dds.master_person       
-- обновляем dds.master_person по дате смерти в случае если dds.master_person.id нет в death_info.master_person_id...
-- ... И в dds.death_info нет иных источников кроме счетов  death_src_id = 4 !!! 

-- отбираем из dds.death_info записи где единственный источник счета death_src_id = 4       
drop table if exists death_info_schet_tmp;
create temp table death_info_schet_tmp as  
select 
    master_person_id, 
    max(death_dt) as max_death_dt_info  -- если несколько дат в death_info у одного mpi при условии death_src_id = 4  
from dds.death_info di --!!! если только из счетов
where 
    death_src_id = 4
    and not exists (select 1 from dds.death_info -- чтобы не было других источников в death_info у одного mpi
                        where death_src_id <> 4
                            and master_person_id = di.master_person_id
    )
group by master_person_id
distributed by (master_person_id);

       
update dds.master_person mp
set death_dt = t.max_death_dt_info, update_dttm = now() 
from death_info_schet_tmp t
where 
    mp.id = t.master_person_id 
    and mp.death_dt <> max_death_dt_info;


-- 4 обновление dds.master_person
-- удаляем дату смерти у тех персон у которых не осталось никаких записей в dds.death_info
update dds.master_person
set death_dt = null, update_dttm = now() 
where 
    death_dt is not null 
    and id not in (select master_person_id from dds.death_info where death_dt is not null);


