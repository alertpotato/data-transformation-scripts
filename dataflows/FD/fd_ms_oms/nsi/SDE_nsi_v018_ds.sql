/*
   Заполнение вспомогательной таблицы w_nsi_v018_ds - Классификатор видов высокотехнологичной медицинской помощи (ВМП) c профилями медицинской помощи
   Версия: 1
   Дата: 20.12.2023
   Автор: Богословский О.
   Изменения:
      версия 2.0 - 06.05.2024 - Богословский О. - переход на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_v018_ds;

insert into w_nsi_v018_ds
(
   id,
   business_key,
   vmp_name,
   mh_vmp_id,
   mh_vmp_name,
   start_dt,
   end_dt
)
select v018.id as id,
       v018.cd as business_key,
       coalesce(v018.name, 'Не заполнено') as vmp_name,
       vid.id as mh_vmp_id,
       vid.name as mh_vmp_name,
       v018.start_dt as start_dt,
       v018.end_dt as end_dt
  from dds.nsi_v018 as v018
       left join dds.nsi_name_vid_vmp as vid on (v018.rmz_vid_vmp_id = vid.id
                                             and v018.start_dt between vid.start_dt and vid.end_dt
                                             and v018.end_dt between vid.start_dt and vid.end_dt)
 where '{{params.cur_date_dds}}'::date between v018.start_dt and v018.end_dt
 order by v018.id;
