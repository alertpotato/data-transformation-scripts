/*
   Заполнение вспомогательной таблицы w_nsi_v010_ds — "Измерение — Справочник способов оплаты медицинской помощи"
   Версия: 2
   Дата: 29.12.2023
   Автор: Ромашов Р.О.
      версия: 3.0 - 26.02.2024 - Богословский О. - добавлены start_dt и end_dt
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_v010_ds;

insert into w_nsi_v010_ds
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
  from dds.nsi_v010 as d
 where '{{params.cur_date_dds}}'::date between d.start_dt and d.end_dt
 order by d.id;
