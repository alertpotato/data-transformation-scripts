/*
   Заполнение промежуточной таблицы w_nsi_v019_ds - Классификатор методов высокотехнологичной медицинской помощи
   Версия: 1
   Дата: 17.10.2023
   Автор: Богословский О.
   Изменения:
      - версия 2.0 - 12.04.2024 - Богословский О. - перевод на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_v019_ds;

insert into w_nsi_v019_ds
(
   id,
   business_key,
   vmp_method_name,
   vmp_vid_cd,
   vmp_group_num,
   start_dt,
   end_dt
)
select id,
       b_id,
       name,
       coalesce(hvid_cd, '0'),
       coalesce(hgr_num, 0),
       start_dt,
       end_dt
  from dds.nsi_v019
 where '{{params.cur_date_dds}}'::date between start_dt and end_dt
 order by id;
