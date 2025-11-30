/*
   Заполнение вспомогательной таблицы w_nsi_n004_ds - Измерение - Классификатор Nodus (узлы)
   Версия: 1
   Дата: 02.05.2024
   Автор: Богословский О.
   Изменения:
      версия: 2.0 - 02.05.2024 - Богословский О. - переход на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_n004_ds;

insert into w_nsi_n004_ds
(
   id,
   business_key,
   cd,
   nodus_name,
   start_dt,
   end_dt
)
select id,
       b_id as business_key,
       cd,
       coalesce(name, 'Не заполнено') as nodus_name,
       start_dt,
       end_dt
  from dds.nsi_n004
 where '{{params.cur_date_dds}}'::date between start_dt and end_dt
 order by id;
