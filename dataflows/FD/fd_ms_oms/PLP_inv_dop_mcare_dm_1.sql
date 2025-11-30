/*
   Показатели 1 для Характеристики персоны пациента
   Версия: 1
   Дата: 19.10.2023
   Автор: Богословский О.
   Изменение:
      версия: 2.0 - 19.01.2024 - Борисенко Ю. - KMP-2518 вставить периоды от дат -> 01.06.2023 -> 01.11.2023
      версия: 3.0 - 26.02.2024 - Богословский О. - отмена задачи KMP-2518
*/

-- select localtimestamp;

set search_path to dma_oms, dma_pre_oms, dma_calc;

truncate table w_dop_mcare_dm_1;


insert into w_dop_mcare_dm_1
(
  master_person_id,
  birth_dt,
  death_dt,
  gender,
  day_dt,
  smo_region_cd,
  region_name,
  age_y
)
select distinct
       dop.master_person_id,
       mp.birth_dt,
       mp.death_dt,
       mp.gender,
       dop.day_dt,
       dop.smo_region_cd,
       smo.region_name,
       extract(year from age(coalesce(mp.death_dt, dop.day_dt), mp.birth_dt)) as age_y -- Возраст пациента
  from w_inv_dop_f as dop
       join w_smo_d as smo on (smo.smo_id = dop.smo_id)
       left join w_mperson_d as mp on (mp.mperson_id = dop.master_person_id);


analyze w_dop_mcare_dm_1;
