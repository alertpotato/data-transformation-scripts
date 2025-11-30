/*
   Заполнение вспомогательной таблицы w_nsi_v018_mh_ds - Классификатор видов высокотехнологичной медицинской помощи (ВМП) c профилями медицинской помощи
   Версия: 1
   Дата: 06.02.2024
   Автор: Богословский О.
   Изменения:
      версия: 2.0 - 03.05.2024 - Богословский О. - переход на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_nsi_v018_mh_ds;

insert into w_nsi_v018_mh_ds
(
   id,
   business_key,
   vmp_id,
   vmp_name,
   profile_id,
   profile_name,
   model_id,
   model_name,
   treatment_id,
   treatment_vmp_name,
   group_cd,
   part_cd,
   finance,
   start_dt,
   end_dt,
   profile_active_flg
)
select vid.id as id,
       vid.cd as business_key,
       n_vid.id as vid_vmp_id,
       n_vid.name as vid_vmp_name,
       coalesce(rmz.id, 0) as profile_id,
       coalesce(rmz.name, 'Не заполнено') as profile_name,
       coalesce(mdl.id, 0) as model_id,
       coalesce(mdl.name, 'Не заполнено') as model_name,
       coalesce(trd.id, 0) as treatment_id,
       coalesce(trd.name, 'Не заполнено') as treatment_vmp_name,
       coalesce(vid.group_cd, 0) as group_cd,
       vid.part_cd,
       coalesce(vid.finance, 0) as finance,
       vid.start_dt as start_dt,
       vid.end_dt as end_dt,
       case
          when rmz.actual_flg = true then 'Y'
          else 'N'
       end as profile_active_flg
  from dds.nsi_vid_vmp as vid
       left join dds.nsi_name_vid_vmp as n_vid on (vid.name_vid_vmp_id = n_vid.id
                                               and vid.start_dt between n_vid.start_dt and n_vid.end_dt
                                               and vid.end_dt between n_vid.start_dt and n_vid.end_dt)
       left join dds.nsi_pac_model_vmp as mdl on (vid.pac_model_vmp_id = mdl.id
                                              and vid.start_dt between mdl.start_dt and mdl.end_dt
                                              and vid.end_dt between mdl.start_dt and mdl.end_dt)
       left join dds.nsi_treatment_vmp as trd on (vid.treatment_vmp_id = trd.id
                                              and vid.start_dt between trd.start_dt and trd.end_dt
                                              and vid.end_dt between trd.start_dt and trd.end_dt)
       left join dds.nsi_rmz_99_2_1049 as rmz on (vid.profile_vmp_id = rmz.id
                                              and vid.start_dt between rmz.start_dt and rmz.end_dt
                                              and vid.end_dt between rmz.start_dt and rmz.end_dt)
 where '{{params.cur_date_dds}}'::date between vid.start_dt and vid.end_dt
 order by vid.id;
