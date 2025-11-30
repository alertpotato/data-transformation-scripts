/*
   Заполнение stage-таблицы фактов w_inv_invalid_fs - Группа инвалидности
   Версия: 1
   Дата: 26.04.2024
   Автор: Богословский О.
   Изменения:
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_inv_invalid_fs;

insert into w_inv_invalid_fs
(
   inv_record_id,
   person_id,
   inv_group,
   start_dt,
   end_dt,
   master_person_id,
   period_cd,
   region_cd
)
select id,
       person_id,
       inv_group,
       start_dt,
       end_dt,
       master_person_id,
       period_cd,
       region_cd
  from dds.person_inv
 where '{{params.cur_date_dds}}'::date = update_dttm::date;


analyze w_inv_invalid_fs;
