/*
   Заполнение вспомогательной таблицы w_nsi_v012_ds - Классификатор исходов заболевания
   Версия: 1
   Дата: 15.03.2024
   Автор: Богословский О.
   Изменения:
      версия 2.0 - 17.05.2024 - Богословский О. - переход на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_v012_ds;

insert into w_nsi_v012_ds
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
  from dds.nsi_v012
 where '{{params.cur_date_dds}}'::date between start_dt and end_dt
 order by id;
