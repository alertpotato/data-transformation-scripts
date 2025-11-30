/*
   Заполнение вспомогательной таблицы w_nsi_v017_ds - Классификатор результатов диспансеризации
   Версия: 1
   Дата: 17.10.2023
   Автор: Богословский О.
   Изменения:
      версия: 2.0 - 05.04.2024 - Богословский О. - перевод на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_v017_ds;

insert into w_nsi_v017_ds
(
   id,
   business_key,
   result_dispans_name,
   start_dt,
   end_dt
)
select id,
       b_id,
       name,
       start_dt,
       end_dt
  from dds.nsi_v017
 where '{{params.cur_date_dds}}'::date between start_dt and end_dt
 order by id;
