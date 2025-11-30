/*
   Заполнение вспомогательной таблицы w_nsi_n005_ds - Измерение - Классификатор Metastasis (метостазы)
   Версия: 1
   Дата: 22.02.2024
   Автор: Богословский О.
   Изменения:
      версия: 2.0 - 02.05.2024 - Богословский О. - переход на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_n005_ds;

insert into w_nsi_n005_ds
(
   id,
   business_key,
   cd,
   metastasis_name,
   start_dt,
   end_dt
)
select id,
       b_id as business_key,
       cd,
       coalesce(name, 'Не заполнено') as metastasis_name,
       start_dt,
       end_dt
  from dds.nsi_n005
 where '{{params.cur_date_dds}}'::date between start_dt and end_dt
 order by id;
