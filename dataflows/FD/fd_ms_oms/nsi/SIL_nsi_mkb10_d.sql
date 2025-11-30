/*
   Заполнение таблицы w_nsi_mkb10_d - Измерение Справочник МКБ10
   Версия: 2
   Дата: 21.08.2023
   Автор: Богословский О.
   Изменения:
      версия: 3.0 - 27.02.2024 - Богословский О. - устранены дубликаты записей
      версия: 4.0 - 25.03.2024 - Богословский О. - переход на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;


do $$
declare
   rec         record;
   cur_bdt     date:= '{{params.cur_date_dma}}'::date;
   old_id      bigint;
   src_str     varchar(50):= 'incremental dds.nsi_mkb10';

begin

   --- STEP 1 - Реализация SCD-2 для записей, неявно измененных в DDS
   for rec in select v.id,
                     v.business_key,
                     v.cd,
                     v.name,
                     v.nosology_rubric_cd,
                     v.nosology_short_name,
                     v.group_rh_id,
                     v.group_rh,
                     v.group_rh_name,
                     v.hierarchy_lvl,
                     v.parent_lvl_1_id,
                     v.parent_lvl_1_cd,
                     v.parent_lvl_1_name,
                     v.parent_lvl_2_id,
                     v.parent_lvl_2_cd,
                     v.parent_lvl_2_name,
                     v.parent_lvl_3_id,
                     v.parent_lvl_3_cd,
                     v.parent_lvl_3_name,
                     v.parent_lvl_4_id,
                     v.parent_lvl_4_cd,
                     v.parent_lvl_4_name,
                     v.parent_lvl_5_id,
                     v.parent_lvl_5_cd,
                     v.parent_lvl_5_name,
                     v.end_dt,
                     v.old_w_id
                from
                     (select distinct on (t.id)
                             s.id,
                             s.business_key,
                             s.cd,
                             s.name,
                             s.nosology_rubric_cd,
                             s.nosology_short_name,
                             s.group_rh_id,
                             s.group_rh,
                             s.group_rh_name,
                             s.hierarchy_lvl,
                             s.parent_lvl_1_id,
                             s.parent_lvl_1_cd,
                             s.parent_lvl_1_name,
                             s.parent_lvl_2_id,
                             s.parent_lvl_2_cd,
                             s.parent_lvl_2_name,
                             s.parent_lvl_3_id,
                             s.parent_lvl_3_cd,
                             s.parent_lvl_3_name,
                             s.parent_lvl_4_id,
                             s.parent_lvl_4_cd,
                             s.parent_lvl_4_name,
                             s.parent_lvl_5_id,
                             s.parent_lvl_5_cd,
                             s.parent_lvl_5_name,
                             s.end_dt,
                             t.w_id as old_w_id,
                             ---
                             (s.cd = t.cd and
                             s.name = t.name and
                             s.nosology_rubric_cd = t.nosology_rubric_cd and
                             s.nosology_short_name = t.nosology_short_name and
                             s.group_rh_id = t.group_rh_id and
                             s.group_rh = t.group_rh and
                             s.group_rh_name = t.group_rh_name and
                             s.hierarchy_lvl = t.hierarchy_lvl and
                             s.parent_lvl_1_id = t.parent_lvl_1_id and
                             s.parent_lvl_1_cd = t.parent_lvl_1_cd and
                             s.parent_lvl_1_name = t.parent_lvl_1_name and
                             s.parent_lvl_2_id = t.parent_lvl_2_id and
                             s.parent_lvl_2_cd = t.parent_lvl_2_cd and
                             s.parent_lvl_2_name = t.parent_lvl_2_name and
                             s.parent_lvl_3_id = t.parent_lvl_3_id and
                             s.parent_lvl_3_cd = t.parent_lvl_3_cd and
                             s.parent_lvl_3_name = t.parent_lvl_3_name and
                             s.parent_lvl_4_id = t.parent_lvl_4_id and
                             s.parent_lvl_4_cd = t.parent_lvl_4_cd and
                             s.parent_lvl_4_name = t.parent_lvl_4_name and
                             s.parent_lvl_5_id = t.parent_lvl_5_id and
                             s.parent_lvl_5_cd = t.parent_lvl_5_cd and
                             s.parent_lvl_5_name = t.parent_lvl_5_name) as all_res
                        from w_nsi_mkb10_ds as s
                             join w_nsi_mkb10_d as t on (t.id = s.id
                                                     and t.business_key = s.business_key
                                                     and cur_bdt between t.start_dt and t.end_dt)
                        where s.id > 0
                        order by t.id, t.end_dt desc, t.w_id desc
                     ) as v
       where v.all_res = false
   loop
      insert into w_nsi_mkb10_d (id,
                                 business_key,
                                 cd,
                                 name,
                                 nosology_rubric_cd,
                                 nosology_short_name,
                                 group_rh_id,
                                 group_rh,
                                 group_rh_name,
                                 hierarchy_lvl,
                                 parent_lvl_1_id,
                                 parent_lvl_1_cd,
                                 parent_lvl_1_name,
                                 parent_lvl_2_id,
                                 parent_lvl_2_cd,
                                 parent_lvl_2_name,
                                 parent_lvl_3_id,
                                 parent_lvl_3_cd,
                                 parent_lvl_3_name,
                                 parent_lvl_4_id,
                                 parent_lvl_4_cd,
                                 parent_lvl_4_name,
                                 parent_lvl_5_id,
                                 parent_lvl_5_cd,
                                 parent_lvl_5_name,
                                 ---
                                 start_dt,
                                 end_dt,
                                 active_flg,
                                 deleted_flg,
                                 datasource

                               )
      values (rec.id,
              rec.business_key,
              rec.cd,
              rec.name,
              rec.nosology_rubric_cd,
              rec.nosology_short_name,
              rec.group_rh_id,
              rec.group_rh,
              rec.group_rh_name,
              rec.hierarchy_lvl,
              rec.parent_lvl_1_id,
              rec.parent_lvl_1_cd,
              rec.parent_lvl_1_name,
              rec.parent_lvl_2_id,
              rec.parent_lvl_2_cd,
              rec.parent_lvl_2_name,
              rec.parent_lvl_3_id,
              rec.parent_lvl_3_cd,
              rec.parent_lvl_3_name,
              rec.parent_lvl_4_id,
              rec.parent_lvl_4_cd,
              rec.parent_lvl_4_name,
              rec.parent_lvl_5_id,
              rec.parent_lvl_5_cd,
              rec.parent_lvl_5_name,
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

      update w_nsi_mkb10_d
         set end_dt = cur_bdt,
             update_dttm = localtimestamp,
             datasource = src_str
       where w_id = rec.old_w_id;
   end loop;


   --- STEP 2 - Контроль некорректного изменения бизнес-ключа существующих записей
   for rec in select s.id,
                     s.business_key as ds_bkey,
                     t.business_key as d_bkey
                from w_nsi_mkb10_ds as s
                     join w_nsi_mkb10_d as t on (t.id = s.id and t.business_key <> s.business_key)
   loop
      insert into w_nsi_update_log (dict_name,
                                    cur_date_dma,
                                    error_content)
      values ('w_nsi_mkb10_d',
              cur_bdt,
              'Несовпадение бизнес-ключа, d_id = ' || rec.id || ', d_business_key = ' || rec.d_bkey || ', ds_business_key = ' || rec.ds_bkey);
   end loop;


   --- STEP 3 - Запись новых значений
   for rec in select d.id,
                     d.business_key,
                     d.cd,
                     d.name,
                     d.nosology_rubric_cd,
                     d.nosology_short_name,
                     d.group_rh_id,
                     d.group_rh,
                     d.group_rh_name,
                     d.hierarchy_lvl,
                     d.parent_lvl_1_id,
                     d.parent_lvl_1_cd,
                     d.parent_lvl_1_name,
                     d.parent_lvl_2_id,
                     d.parent_lvl_2_cd,
                     d.parent_lvl_2_name,
                     d.parent_lvl_3_id,
                     d.parent_lvl_3_cd,
                     d.parent_lvl_3_name,
                     d.parent_lvl_4_id,
                     d.parent_lvl_4_cd,
                     d.parent_lvl_4_name,
                     d.parent_lvl_5_id,
                     d.parent_lvl_5_cd,
                     d.parent_lvl_5_name,
                     d.start_dt,
                     d.end_dt
                from w_nsi_mkb10_ds as d
               where not exists (select 1
                                   from w_nsi_mkb10_d as t
                                  where t.id = d.id)
               order by d.id
   loop
      select t.w_id
        into old_id
        from w_nsi_mkb10_d as t
       where t.business_key = rec.business_key
       order by t.end_dt desc, t.w_id desc
       limit 1;

      insert into w_nsi_mkb10_d (id,
                                 business_key,
                                 cd,
                                 name,
                                 nosology_rubric_cd,
                                 nosology_short_name,
                                 group_rh_id,
                                 group_rh,
                                 group_rh_name,
                                 hierarchy_lvl,
                                 parent_lvl_1_id,
                                 parent_lvl_1_cd,
                                 parent_lvl_1_name,
                                 parent_lvl_2_id,
                                 parent_lvl_2_cd,
                                 parent_lvl_2_name,
                                 parent_lvl_3_id,
                                 parent_lvl_3_cd,
                                 parent_lvl_3_name,
                                 parent_lvl_4_id,
                                 parent_lvl_4_cd,
                                 parent_lvl_4_name,
                                 parent_lvl_5_id,
                                 parent_lvl_5_cd,
                                 parent_lvl_5_name,
                                 ---
                                 start_dt,
                                 end_dt,
                                 active_flg,
                                 deleted_flg,
                                 datasource)
      values (rec.id,
              rec.business_key,
              rec.cd,
              rec.name,
              rec.nosology_rubric_cd,
              rec.nosology_short_name,
              rec.group_rh_id,
              rec.group_rh,
              rec.group_rh_name,
              rec.hierarchy_lvl,
              rec.parent_lvl_1_id,
              rec.parent_lvl_1_cd,
              rec.parent_lvl_1_name,
              rec.parent_lvl_2_id,
              rec.parent_lvl_2_cd,
              rec.parent_lvl_2_name,
              rec.parent_lvl_3_id,
              rec.parent_lvl_3_cd,
              rec.parent_lvl_3_name,
              rec.parent_lvl_4_id,
              rec.parent_lvl_4_cd,
              rec.parent_lvl_4_name,
              rec.parent_lvl_5_id,
              rec.parent_lvl_5_cd,
              rec.parent_lvl_5_name,
              ---
              rec.start_dt,
              rec.end_dt,
              'Y',
              'N',
              src_str);

      if old_id is not null then
         update w_nsi_mkb10_d
            set end_dt = cur_bdt,
                update_dttm = localtimestamp,
                active_flg = 'N',
                datasource = src_str
          where w_id = old_id;
      end if;

   end loop;


   --- STEP 4 - Установка признака неактивной для записей с датой окончания действия меньше бизнес-даты DMA
   update w_nsi_mkb10_d
      set active_flg = 'N',
          update_dttm = localtimestamp,
          datasource = src_str
    where active_flg = 'Y'
      and end_dt < cur_bdt;

   --- дата окончания действия сокращена в DDS
   update w_nsi_mkb10_d as d
      set end_dt = src.end_dt,
          datasource = src_str,
          active_flg = 'N',
          update_dttm = localtimestamp
     from dds.nsi_mkb10 as src
    where src.id = d.id
      and d.end_dt > current_date
      and not exists (select 1
                        from w_nsi_mkb10_ds as s
                       where s.id = d.id);


   --- STEP 5 - Поиск записей физически удаленных в DDS
   for rec in select d.id,
                     d.business_key
                from w_nsi_mkb10_d as d
               where d.deleted_flg = 'N'
                 and not exists (select 1
                                   from dds.nsi_mkb10 as n
                                  where n.id = d.id)
   loop
      insert into w_nsi_update_log (dict_name,
                                    cur_date_dma,
                                    error_content)
      values ('w_nsi_mkb10_d',
              cur_bdt,
              'Отсутствует в dds.nsi_mkb10, id = ' || rec.id || ', b_id = ' || rec.business_key);

      update w_nsi_mkb10_d
         set end_dt = cur_bdt,
             active_flg = 'N',
             deleted_flg = 'Y',
             update_dttm = localtimestamp,
             datasource = src_str
       where id = rec.id;
   end loop;

end;
$$ language plpgsql;


analyze w_nsi_mkb10_d;
