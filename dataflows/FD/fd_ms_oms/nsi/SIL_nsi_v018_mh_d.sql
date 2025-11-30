/*
   Заполнение таблицы w_nsi_v018_mh_d - Классификатор видов высокотехнологичной медицинской помощи (ВМП) c профилями медицинской помощи РосМинЗдрав
   Версия: 2
   Дата: 22.03.2024
   Автор: Богословский О.
   Изменения:
      версия: 3.0 - 03.05.2024 - Богословский О. - переход на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;


do $$
declare
   rec         record;
   cur_bdt     date:= '{{params.cur_date_dma}}'::date;
   old_id      bigint;
   src_str     varchar(50):= 'incremental dds.nsi_vid_vmp';

begin

   --- STEP 1 - Реализация SCD-2 для записей, неявно измененных в DDS
   for rec in select v.id,
                     v.business_key,
                     v.vmp_id,
                     v.vmp_name,
                     v.profile_id,
                     v.profile_name,
                     v.model_id,
                     v.model_name,
                     v.treatment_id,
                     v.treatment_vmp_name,
                     v.group_cd,
                     v.part_cd,
                     v.finance,
                     v.profile_active_flg,
                     v.end_dt,
                     v.old_w_id
                from (select distinct on (t.id)
                             s.id,
                             s.business_key,
                             s.vmp_id,
                             s.vmp_name,
                             s.profile_id,
                             s.profile_name,
                             s.model_id,
                             s.model_name,
                             s.treatment_id,
                             s.treatment_vmp_name,
                             s.group_cd,
                             s.part_cd,
                             s.finance,
                             s.profile_active_flg,
                             s.end_dt,
                             t.w_id as old_w_id,
                             ---
                             (s.vmp_id = t.vmp_id and
                             s.vmp_name = t.vmp_name and
                             s.profile_id = t.profile_id and
                             s.profile_name = t.profile_name and
                             s.model_id = t.model_id and
                             s.model_name = t.model_name and
                             s.treatment_id = t.treatment_id and
                             s.treatment_vmp_name = t.treatment_vmp_name and
                             s.group_cd = t.group_cd and
                             s.part_cd = t.part_cd and
                             s.finance = t.finance and
                             s.profile_active_flg = t.profile_active_flg) as all_res
                        from w_nsi_v018_mh_ds as s
                             join w_nsi_v018_mh_d as t on (t.id = s.id
                                                       and t.business_key = s.business_key
                                                       and cur_bdt between t.start_dt and t.end_dt)
                       where s.id > 0
                       order by t.id, t.end_dt desc, t.w_id desc
                     ) v
               where v.all_res = false
   loop
      insert into w_nsi_v018_mh_d (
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
                                   profile_active_flg,
                                   ---
                                   start_dt,
                                   end_dt,
                                   active_flg,
                                   deleted_flg,
                                   datasource
                                  )
      values (
              rec.id,
              rec.business_key,
              rec.vmp_id,
              rec.vmp_name,
              rec.profile_id,
              rec.profile_name,
              rec.model_id,
              rec.model_name,
              rec.treatment_id,
              rec.treatment_vmp_name,
              rec.group_cd,
              rec.part_cd,
              rec.finance,
              rec.profile_active_flg,
              ---
              cur_bdt + 1,
              case
                 when rec.end_dt > cur_bdt + 1 then rec.end_dt
                 else cur_bdt + 1
              end,
              'Y',
              'N',
              src_str
             );

      update w_nsi_v018_mh_d
         set end_dt = cur_bdt,
             update_dttm = localtimestamp,
             datasource = src_str
       where w_id = rec.old_w_id;
   end loop;


   --- STEP 2 - Контроль некорректного изменения бизнес-ключа существующих записей
   for rec in select s.id,
                     s.business_key as ds_bkey,
                     t.business_key as d_bkey
                from w_nsi_v018_mh_ds as s
                     join w_nsi_v018_mh_d as t on (t.id = s.id and t.business_key <> s.business_key)
   loop
      insert into w_nsi_update_log (dict_name,
                                    cur_date_dma,
                                    error_content)
      values ('w_nsi_v018_mh_d',
              cur_bdt,
              'Несовпадение бизнес-ключа, d_id = ' || rec.id || ', d_business_key = ' || rec.d_bkey || ', ds_bkey = ' || rec.ds_bkey);
   end loop;


   --- STEP 3 - Запись новых значений
   for rec in select d.id,
                     d.business_key,
                     d.vmp_id,
                     d.vmp_name,
                     d.profile_id,
                     d.profile_name,
                     d.model_id,
                     d.model_name,
                     d.treatment_id,
                     d.treatment_vmp_name,
                     d.group_cd,
                     d.part_cd,
                     d.finance,
                     d.profile_active_flg,
                     d.start_dt,
                     d.end_dt
                from w_nsi_v018_mh_ds as d
               where not exists (select 1
                                   from w_nsi_v018_mh_d as t
                                  where t.id = d.id)
               order by d.id
   loop
      select t.w_id
        into old_id
        from w_nsi_v018_mh_d as t
       where t.business_key = rec.business_key
       order by t.end_dt desc, t.w_id desc
       limit 1;

      insert into w_nsi_v018_mh_d (id,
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
                                   profile_active_flg,
                                   ---
                                   start_dt,
                                   end_dt,
                                   active_flg,
                                   deleted_flg,
                                   datasource)
      values (rec.id,
              rec.business_key,
              rec.vmp_id,
              rec.vmp_name,
              rec.profile_id,
              rec.profile_name,
              rec.model_id,
              rec.model_name,
              rec.treatment_id,
              rec.treatment_vmp_name,
              rec.group_cd,
              rec.part_cd,
              rec.finance,
              rec.profile_active_flg,
              ---
              rec.start_dt,
              rec.end_dt,
              'Y',
              'N',
              src_str);

      if old_id is not null then
         update w_nsi_v018_mh_d
            set end_dt = cur_bdt,
                update_dttm = localtimestamp,
                active_flg = 'N',
                datasource = src_str
          where w_id = old_id;
      end if;

   end loop;


   --- STEP 4 - Установка признака неактивной для записей с датой окончания действия меньше бизнес-даты DMA
   update w_nsi_v018_mh_d
      set active_flg = 'N',
          update_dttm = localtimestamp,
          datasource = src_str
    where active_flg = 'Y'
      and end_dt < cur_bdt;

   --- дата окончания действия сокращена в DDS
   update w_nsi_v018_mh_d as d
      set end_dt = src.end_dt,
          datasource = src_str,
          active_flg = 'N',
          update_dttm = localtimestamp
     from dds.nsi_vid_vmp as src
    where src.id = d.id
      and d.end_dt > current_date
      and not exists (select 1
                        from w_nsi_v018_mh_ds as s
                       where s.id = d.id);


   --- STEP 5 - Поиск записей физически удаленных в DDS
   for rec in select d.id,
                     d.business_key
                from w_nsi_v018_mh_d as d
               where d.deleted_flg = 'N'
                 and not exists (select 1
                                   from dds.nsi_vid_vmp as n
                                  where n.id = d.id)
   loop
      insert into w_nsi_update_log (dict_name,
                                    cur_date_dma,
                                    error_content)
      values ('w_nsi_v018_mh_d',
              cur_bdt,
              'Отсутствует в dds.nsi_vid_vmp, id = ' || rec.id || ', b_id = ' || rec.business_key);

      update w_nsi_v018_mh_d
         set end_dt = cur_bdt,
             active_flg = 'N',
             deleted_flg = 'Y',
             update_dttm = localtimestamp,
             datasource = src_str
       where id = rec.id;
   end loop;

end;
$$ language plpgsql;


analyze w_nsi_v018_mh_d;
