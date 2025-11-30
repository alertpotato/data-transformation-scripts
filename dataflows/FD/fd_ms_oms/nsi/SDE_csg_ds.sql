/*
   Заполнение вспомогательной таблицы w_csg_ds - Измерение Справочник КСГ
   Версия: 1
   Дата: 01.08.2023
   Автор: Богословский О.
   Изменения:
      версия: 2.0 - 02.04.2024 - Богословский О. - переход на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_csg_ds;

insert into w_csg_ds
(
   id,
   business_key,
   local_flg,
   region_cd,
   koef_z,
   csg_name,
   ump_id,
   ump_name,
   start_dt,
   end_dt
)
select v23.id,
       v23.cd as business_key,
       v23.local_flg,
       v23.region_cd,
       v23.koef_z,
       v23.name as csg_name,
       v23.ump_id,
       v06.name as ump_name,
       v23.start_dt,
       v23.end_dt
  from dds.nsi_v023 as v23
       left join dds.nsi_v006 as v06 on (v06.id = v23.ump_id)
 where '{{params.cur_date_dds}}'::date between v23.start_dt and v23.end_dt
 order by v23.id;
