/*
   Заполнение промежуточной таблицы w_nsi_f014_ds — Классификатор причин отказа в оплате медицинской помощи (санкции)
   Версия: 1
   Дата: 05.04.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_f014_ds;

insert into w_nsi_f014_ds
(
   id,
   business_key,
   name,
   reason,
   pg_cd,
   k_non_payment,
   k_penalty,
   comment,
   start_dt,
   end_dt
)
select id,
       cd,
       name,
       osn,
       pg_cd,
       k_no,
       k_sh,
       comment,
       start_dt,
       end_dt
  from dds.nsi_f014
 where '{{params.cur_date_dds}}'::date between start_dt and end_dt
 order by id;
