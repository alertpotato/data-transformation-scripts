/*
   Заполнение вспомогательной таблицы w_nsi_cpg_ds - Измерение Классификатор клинико-профильных групп
   Версия: 2
   Дата: 29.09.2023
   Автор: Богословский О.
   Изменения:
      версия: 3.0 - 09.04.2024 - Богословский О. - переход на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_cpg_ds;

insert into w_nsi_cpg_ds
(
   id,
   business_key,
   cpg_name,
   ump_id,
   ump_name,
   koef_z,
   start_dt,
   end_dt
)
select v26.id,
       v26.cd as business_key,
       v26.name as cpg_name,
       v26.ump_id,
       v6.name as ump_name,
       v26.koef_z,
       v26.start_dt,
       v26.end_dt
  from dds.nsi_v026 as v26
       join dds.nsi_v006 as v6 on (v26.ump_id = v6.id)
 where '{{params.cur_date_dds}}'::date between v26.start_dt and v26.end_dt
 order by v26.id;
