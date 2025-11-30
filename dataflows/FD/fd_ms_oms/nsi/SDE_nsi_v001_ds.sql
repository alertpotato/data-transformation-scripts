/*
   Заполнение вспомогательной таблицы w_nsi_v001_ds — Справочник Номенклатура медицинских услуг
   Версия: 2
   Дата: 22.11.2023
   Автор: Ромашов Р.О.
   Изменения:
      версия: 3.0 - 30.01.2024 - Богословский О. - переход на инкрементальное обновление
      версия: 4.0 - 26.02.2024 - Богословский О. - добавлены start_dt и end_dt
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_v001_ds;

insert into w_nsi_v001_ds
(
   id,
   b_id,
   cd,
   mservise_name,
   start_dt,
   end_dt
)
select d.id,
       d.b_id,
       coalesce(d.cd, 'Не заполнено') as cd,
       coalesce(d.name, 'Не заполнено') as mservise_name,
       d.start_dt,
       d.end_dt
  from dds.nsi_v001 as d
 where '{{params.cur_date_dds}}'::date between d.start_dt and d.end_dt
 order by d.id;
