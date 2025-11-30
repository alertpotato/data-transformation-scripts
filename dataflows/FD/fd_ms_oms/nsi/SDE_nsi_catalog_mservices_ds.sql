/*
   Заполнение вспомогательной таблицы dma_calc.w_nsi_catalog_mservices_ds Измерение Справочник Номенклатура медицинских услуг
   Версия: 1
   Дата: 17.10.2023
   Автор: Богословский О.
   Изменения:
      версия: 2.0 - 27.05.2024 - Богословский О. - переход на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_catalog_mservices_ds;

insert into w_nsi_catalog_mservices_ds
(
   id,
   business_key,
   mservise_name,
   start_dt,
   end_dt
)
select id,
       case id
          when -1 then '-1'
          when 0 then '0'
          else cd
       end as business_key,
       name,
       start_dt,
       end_dt
  from dds.nsi_centr_usl
 where '{{params.cur_date_dds}}'::date between start_dt and end_dt
 order by id;
