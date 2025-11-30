/*
   Витрина Характеристики персоны пациента
   Версия: 2
   Дата: 19.10.2023
   Автор: Богословский О.
   Изменение:
      версия: 3.0 - 19.01.2024 - Борисенко Ю. - KMP-2518 вставить периоды от дат -> 01.06.2023 -> 01.11.2023
      версия: 4.0 - 26.02.2024 - Богословский О. - отмена задачи KMP-2518
*/

-- select localtimestamp;

set search_path to dma_oms, dma_pre_oms, dma_calc;


--- Пока - полный пересчет
truncate table w_inv_dop_mcare_dm;


insert into w_inv_dop_mcare_dm
(
   day_dt,
   master_person_id,
   death_dt,
   region_cd,
   region_name,
   pol,
   age_y,
   smp90_flg,
   hosp180_flg,
   datasource
)
select '2023-01-01'::date,          -- dn.day_dt,
       dn.master_person_id,
       dn.death_dt,
       dn.smo_region_cd,
       dn.region_name,
       dn.gender,
       dn.age_y,
       max(coalesce(dm2.qty, 0)) as qty_smp_90,
       max(coalesce(dm3.qty, 0)) as qty_hosp_180,
       'w_inv_mcare_f,w_inv_dop_f'
  from w_dop_mcare_dm_1 as dn
       left join w_dop_mcare_dm_2 as dm2 on (dm2.master_person_id = dn.master_person_id AND dn.day_dt = dm2.day_dt)
       left join w_dop_mcare_dm_3 as dm3 on (dm3.master_person_id = dn.master_person_id AND dn.day_dt = dm3.day_dt)
  group by '2023-01-01'::date,      -- dn.day_dt,
           dn.master_person_id,
           dn.death_dt,
           dn.smo_region_cd,
           dn.region_name,
           dn.gender,
           dn.age_y;


analyze w_inv_dop_mcare_dm;
