/*
   Заполнение промежуточной таблицы w_nsi_f006_ds — Классификатор вида контроля оплат случаев (санкции)
   Версия: 1
   Дата: 04.04.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_f006_ds;

insert into w_nsi_f006_ds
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
  from dds.nsi_f006
 where '{{params.cur_date_dds}}'::date between start_dt and end_dt
 order by id;
