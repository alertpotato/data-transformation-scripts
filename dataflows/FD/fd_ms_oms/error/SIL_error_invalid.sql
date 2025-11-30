/*
   Заполнение таблицы ошибок загрузки фактов err_inv_invalid_fs
   Версия: 1
   Дата: 26.04.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;


insert into err_inv_invalid_fs
(
   inv_record_id,
   person_id,
   inv_group,
   start_dt,
   end_dt,
   master_person_id,
   period_cd,
   region_cd,
   insert_dttm,
   update_dttm
)
select s.inv_record_id,
       s.person_id,
       s.inv_group,
       s.start_dt,
       s.end_dt,
       s.master_person_id,
       s.period_cd,
       s.region_cd,
       s.insert_dttm,
       s.update_dttm
  from w_inv_invalid_fs as s
 where not exists (select 1
                     from w_inv_invalid_fs as inv
                          join w_day_d as dt on (dt.day_dt = inv.start_dt)
                    where inv.inv_record_id = s.inv_record_id)
;
