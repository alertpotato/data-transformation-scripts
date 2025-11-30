/*
   Заполнение вспомогательной таблицы w_nsi_v006_ds — Справочник условий оказания медицинской помощи
   Версия: 3
   Дата: 12.01.2024
   Автор: Ромашов Р.О.
   Изменения:
      версия: 4.0 - 30.01.2024 - Богословский О. - переход на инкрементальное обновление
      версия: 5.0 - 26.02.2024 - Богословский О. - добавлены start_dt и end_dt
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_v006_ds;

insert into w_nsi_v006_ds
(
   id,
   b_id,
   name,
   start_dt,
   end_dt
)
select d.id,
       d.b_id,
       d.name,
       d.start_dt,
       d.end_dt
  from dds.nsi_v006 as d
 where '{{params.cur_date_dds}}'::date between d.start_dt and d.end_dt
 order by d.id;
