/*
Заполнение промежуточной таблицы w_nsi_n001_ds — Классификатор противопоказаний и отказов
   Версия: 1
   Дата: 16.04.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_n001_ds;

insert into w_nsi_n001_ds
(
   id,
   business_key,
   name,
   start_dt,
   end_dt
)
select id,
       b_id as business_key,
       name,
       start_dt,
       end_dt
  from dds.nsi_n001
 where '{{params.cur_date_dds}}'::date between start_dt and end_dt
 order by id;
