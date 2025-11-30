/*
   Заполнение вспомогательной таблицы w_nsi_v009_ds — Классификатор результатов обращения за медицинской помощью
   Версия: 2
   Дата: 22.12.2023
   Автор: Ромашов Р.О.
   Изменения:
      версия: 3.0 - 02.02.2024 - Богословский О. - переход на инкрементальное обновление
      версия: 4.0 - 26.02.2024 - Богословский О. - добавлены start_dt и end_dt
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_v009_ds;

insert into w_nsi_v009_ds
(
   id,
   b_id,
   mcare_result_name,
   mcare_condition_id,
   mcare_condition_name,
   start_dt,
   end_dt
)
select v9.id,
       v9.b_id,
       v9.name as mcare_result_name,
       coalesce(v6.id, 0) as mcare_condition_id,
       coalesce(v6.name, 'Не заполнено') as mcare_condition_name,
       v9.start_dt,
       v9.end_dt
  from dds.nsi_v009 as v9
       left join dds.nsi_v006 as v6 on (v9.dl_uslov_id = v6.id)
 where '{{params.cur_date_dds}}'::date between v9.start_dt and v9.end_dt
 order by v9.id;
