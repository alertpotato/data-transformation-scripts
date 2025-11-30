/*
   Заполнение промежуточной таблицы w_nsi_n016_ds - Справочник Цикл лекарственной терапии
   Версия: 1
   Дата: 19.04.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_n016_ds;

insert into w_nsi_n016_ds
(
   id,
   business_key,
   name,
   start_dt,
   end_dt
)
select id,
       b_id,
       name,
       start_dt,
       end_dt
  from dds.nsi_n016
 where '{{params.cur_date_dds}}'::date between start_dt and end_dt
 order by id;
