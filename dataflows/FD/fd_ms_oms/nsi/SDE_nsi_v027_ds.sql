/*
   Заполнение вспомогательной таблицы w_nsi_v027_ds - Классификатор характера заболевания
   Версия: 2
   Дата: 29.09.2023
   Автор: Богословский О.
   Изменения:
      версия: 3.0 - 23.04.2024 - Богословский О. - переход на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_v027_ds;

insert into w_nsi_v027_ds
(
   id,
   business_key,
   name,
   start_dt,
   end_dt
)
select id,
       cd,
       name,
       start_dt,
       end_dt
  from dds.nsi_v027
 where '{{params.cur_date_dds}}'::date between start_dt and end_dt
 order by id;
