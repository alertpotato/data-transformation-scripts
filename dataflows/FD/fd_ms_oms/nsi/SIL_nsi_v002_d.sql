/*
   Заполнение таблицы w_nsi_v002_d — Измерение — Классификатор профилей оказанной МП
   Версия: 2
   Дата: 27.11.2023
   Автор: Ромашов Р.О.
   Изменения:
      версия: 3.0 - 30.01.2024 - Богословский О. - переход на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;


do $$
declare
   rec         record;
   cur_bdt     date:= '{{params.cur_date_dma}}'::date;
   old_id      bigint;
   src_str     varchar(50):= 'incremental dds.nsi_v002';

begin

   --- STEP 1 - Реализация SCD-2 для записей, неявно измененных в DDS
   for rec in select v.id,
                     v.b_id,
                     v.mcare_profile_name,
                     v.end_dt,
                     v.old_w_id
                from (select distinct on (t.id)
                             s.id,
                             s.b_id,
                             s.mcare_profile_name,
                             s.end_dt,
                             t.w_id as old_w_id,
                             ---
                             (s.mcare_profile_name = t.mcare_profile_name) as all_res
                        from w_nsi_v002_ds as s
                             join w_nsi_v002_d as t on (t.id = s.id
                                                    and t.business_key = s.b_id
                                                    and cur_bdt between t.start_dt and t.end_dt)
                       where s.id > 0
                       order by t.id, t.end_dt desc, t.w_id desc
                     ) v
               where v.all_res = false
   loop
      insert into w_nsi_v002_d (
                                id,
                                business_key,
                                mcare_profile_name,
                                ---
                                start_dt,
                                end_dt,
                                active_flg,
                                deleted_flg,
                                datasource
                               )
      values (
              rec.id,
              rec.b_id,
              rec.mcare_profile_name,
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

      update w_nsi_v002_d
         set end_dt = cur_bdt,
             update_dttm = localtimestamp,
             datasource = src_str
       where w_id = rec.old_w_id;
   end loop;


   --- STEP 2 - Контроль некорректного изменения бизнес-ключа существующих записей
   for rec in select s.id,
                     s.b_id as ds_b_id,
                     t.business_key as d_bkey
                from w_nsi_v002_ds as s
                     join w_nsi_v002_d as t on (t.id = s.id and t.business_key <> s.b_id)
   loop
      insert into w_nsi_update_log (dict_name,
                                    cur_date_dma,
                                    error_content)
      values ('w_nsi_v002_d',
              cur_bdt,
              'Несовпадение бизнес-ключа, d_id = ' || rec.id || ', d_business_key = ' || rec.d_bkey || ', ds_b_id = ' || rec.ds_b_id);
   end loop;


   --- STEP 3 - Запись новых значений
   for rec in select d.id,
                     d.b_id,
                     d.mcare_profile_name,
                     d.start_dt,
                     d.end_dt
                from w_nsi_v002_ds as d
               where not exists (select 1
                                   from w_nsi_v002_d as t
                                  where t.id = d.id)
               order by d.id
   loop
      select t.w_id
        into old_id
        from w_nsi_v002_d as t
       where t.business_key = rec.b_id
       order by t.end_dt desc, t.w_id desc
       limit 1;

      insert into w_nsi_v002_d (id,
                                business_key,
                                mcare_profile_name,
                                ---
                                start_dt,
                                end_dt,
                                active_flg,
                                deleted_flg,
                                datasource)
      values (rec.id,
              rec.b_id,
              rec.mcare_profile_name,
              ---
              rec.start_dt,
              rec.end_dt,
              'Y',
              'N',
              src_str);

      if old_id is not null then
         update w_nsi_v002_d
            set end_dt = cur_bdt,
                update_dttm = localtimestamp,
                active_flg = 'N',
                datasource = src_str
          where w_id = old_id;
      end if;

   end loop;


   --- STEP 4 - Установка признака неактивной для записей с датой окончания действия меньше бизнес-даты DMA
   update w_nsi_v002_d
      set active_flg = 'N',
          update_dttm = localtimestamp,
          datasource = src_str
    where active_flg = 'Y'
      and end_dt < cur_bdt;

   --- дата окончания действия сокращена в DDS
   update w_nsi_v002_d as d
      set end_dt = src.end_dt,
          datasource = src_str,
          active_flg = 'N',
          update_dttm = localtimestamp
     from dds.nsi_v002 as src
    where src.id = d.id
      and d.end_dt > current_date
      and not exists (select 1
                        from w_nsi_v002_ds as s
                       where s.id = d.id);


   --- STEP 5 - Поиск записей физически удаленных в DDS
   for rec in select d.id,
                     d.business_key
                from w_nsi_v002_d as d
               where d.deleted_flg = 'N'
                 and not exists (select 1
                                   from dds.nsi_v002 as n
                                  where n.id = d.id)
   loop
      insert into w_nsi_update_log (dict_name,
                                    cur_date_dma,
                                    error_content)
      values ('w_nsi_v002_d',
              cur_bdt,
              'Отсутствует в dds.nsi_v002, id = ' || rec.id || ', b_id = ' || rec.business_key);

      update w_nsi_v002_d
         set end_dt = cur_bdt,
             active_flg = 'N',
             deleted_flg = 'Y',
             update_dttm = localtimestamp,
             datasource = src_str
       where id = rec.id;
   end loop;

end;
$$ language plpgsql;


analyze w_nsi_v002_d;
