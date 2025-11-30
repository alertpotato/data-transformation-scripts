/*
   Заполнение вспомогательной таблицы w_nsi_n020_ds - Справочник лекарственных средств
   Версия: 1
   Дата: 17.10.2023
   Автор: Богословский О.
   Изменения:
      версия: 2.0 - 27.04.2024 - Богословский О. - переход на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_n020_ds;

insert into w_nsi_n020_ds
(
  id,
  business_key,
  name,
  mnn_fromsh,
  therapy_type_name,
  start_dt,
  end_dt
)
select n.id,
       n.cd,
       n.name,
       coalesce(left(t.mnn_fromsh, 300), 'Не заполнено') as mnn_fromsh,
       case
          when t.is_hormonal then 'Гормональная терапия'
          when t.is_target then 'Таргетная терапия'
          when t.is_immuno then 'Иммунотерапия'
          when t.is_chemo then 'Химиотерапия'
          when t.is_supportive then 'Поддерживающая терапия'
          else 'Не заполнено'
       end as therapy_type_name,
       n.start_dt,
       n.end_dt
  from dds.nsi_n020 as n
       left join dma_lek.mnn_therapy_type as t on (t.regnum = n.cd)
 where '{{params.cur_date_dds}}'::date between n.start_dt and n.end_dt
 order by n.id;
