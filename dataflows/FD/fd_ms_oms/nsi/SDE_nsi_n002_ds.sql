/*
   Заполнение вспомогательной таблицы w_nsi_n002_ds - Измерение Классификатор стадий заболевания
   Версия: 2
   Дата: 29.09.2023
   Автор: Богословский О.
   Изменения::
      версия: 3.0 - 17.05.2024 - Богословский О. - переход на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_n002_ds;

insert into w_nsi_n002_ds
(
  id,
  business_key,
  mkb10_cd,
  stage_cd,
  stage_short_cd,
  start_dt,
  end_dt
)
select n2.id,
       n2.b_id as business_key,
       case n2.id
          when -1 then 'Значение отсутствует в справочнике'
          when 0 then 'Не заполнено'
          else m10.cd
       end as mkb10_cd,
       case
          when n2.id in (-1, 0) then '-1'
          else n2.cd
       end as stage_cd,
       case
          when substring(n2.cd from 1 for 1) = '0' then '0'
          else regexp_replace(substring(n2.cd from 1 for 3), '[^IVX]', '', 'g')
       end as stage_short_cd,
       n2.start_dt,
       n2.end_dt
  from dds.nsi_n002 as n2
       join dds.nsi_mkb10 as m10 on (m10.id = n2.ds_st_id)
 where '{{params.cur_date_dds}}'::date between n2.start_dt and n2.end_dt
 order by n2.id;
