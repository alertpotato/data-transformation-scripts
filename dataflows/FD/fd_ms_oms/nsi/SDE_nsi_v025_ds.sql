/*
   Заполнение вспомогательной таблицы w_nsi_v025_ds — Измерение Справочник целей посещения
   Версия: 2
   Дата: 23.11.2023
   Автор: Ромашов Р.О.
   Изменения:
      версия: 3.0 - 29.01.2024 - Богословский О. - переход на инкрементальное обновление
      версия: 4.0 - 26.02.2024 - Богословский О. - добавлены start_dt и end_dt
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_v025_ds;

insert into w_nsi_v025_ds
(
   id,
   cd,
   name,
   start_dt,
   end_dt
)
select d.id,
       d.cd,
       d.name,
       d.start_dt,
       d.end_dt
  from dds.nsi_v025 as d
 where '{{params.cur_date_dds}}'::date between d.start_dt and d.end_dt
 order by d.id;
