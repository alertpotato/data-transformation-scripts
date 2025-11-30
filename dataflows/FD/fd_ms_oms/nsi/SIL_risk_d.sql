/*
   Заполнение таблицы w_risk_d - Измерение Справочник рисков
   Версия: 1
   Дата: 01.08.2023
   Автор: Богословский О.
   Изменения:
      версия: 2.0 - 15.02.2024 - Борисенко Ю. - KMP-2694 - Перевести создание справочника w_risk_d на новые источники
      версия: 3.0 - 08.05.2024 - Богословский О. - переход на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;


do $$
declare
   rec         record;
   cur_bdt     date:= '{{params.cur_date_dma}}'::date;
   old_id      bigint;
   src_str     varchar(50):= 'incremental ml_nsi.ml_risk';

begin

   --- STEP 1 - Реализация SCD-2 для записей, неявно измененных в DDS
   for rec in select v.level_id,
                     v.level_priority,
                     v.level_name,
                     v.level_lower_bound,
                     v.level_upper_bound,
                     v.risk_id,
                     v.risk_name,
                     v.risk_description,
                     v.model_id,
                     v.model_version,
                     v.model_description,
                     v.group_id,
                     v.group_name,
                     v.group_description,
                     v.old_w_id
                from (select distinct on (t.level_id, t.risk_id, t.model_id, t.model_version, t.group_id)
                             s.level_id,
                             s.level_priority,
                             s.level_name,
                             s.level_lower_bound,
                             s.level_upper_bound,
                             s.risk_id,
                             s.risk_name,
                             s.risk_description,
                             s.model_id,
                             s.model_version,
                             s.model_description,
                             s.group_id,
                             s.group_name,
                             s.group_description,
                             t.w_id as old_w_id,
                             ---
                             (s.level_priority = t.level_priority and
                             s.level_name = t.level_name and
                             s.level_lower_bound = t.level_lower_bound and
                             s.level_upper_bound = t.level_upper_bound and
                             s.risk_name = t.risk_name and
                             s.risk_description = t.risk_description and
                             s.model_description = t.model_description and
                             s.group_name = t.group_name and
                             s.group_description = t.group_description) as all_res
                        from w_risk_ds as s
                             join w_risk_d as t on (t.level_id = s.level_id
                                                and t.risk_id = s.risk_id
                                                and t.model_id = s.model_id
                                                and t.model_version = s.model_version
                                                and t.group_id = s.group_id
                                                and cur_bdt between t.start_dt and t.end_dt)
                       order by t.level_id,
                                t.risk_id,
                                t.model_id,
                                t.model_version,
                                t.group_id,
                                t.end_dt desc,
                                t.w_id desc
                     ) v
               where v.all_res = false
   loop
      insert into w_risk_d (
                            level_id,
                            level_priority,
                            level_name,
                            level_lower_bound,
                            level_upper_bound,
                            risk_id,
                            risk_name,
                            risk_description,
                            model_id,
                            model_version,
                            model_description,
                            group_id,
                            group_name,
                            group_description,
                                 ---
                            start_dt,
                            end_dt,
                            active_flg,
                            deleted_flg,
                            datasource
                           )
      values (
              rec.level_id,
              rec.level_priority,
              rec.level_name,
              rec.level_lower_bound,
              rec.level_upper_bound,
              rec.risk_id,
              rec.risk_name,
              rec.risk_description,
              rec.model_id,
              rec.model_version,
              rec.model_description,
              rec.group_id,
              rec.group_name,
              rec.group_description,
              ---
              cur_bdt + 1,
              '2999-01-01'::date,
              'Y',
              'N',
              src_str
             );

      update w_risk_d
         set end_dt = cur_bdt,
             update_dttm = localtimestamp,
             datasource = src_str
       where w_id = rec.old_w_id;
   end loop;


   --- STEP 2 - Контроль некорректного изменения бизнес-ключа существующих записей
       /*
          НЕ ПРИМЕНИМО для данного справочника (бизнес-ключ отсутствует)
       */

   --- STEP 3 - Запись новых значений
   for rec in select d.level_id,
                     d.level_priority,
                     d.level_name,
                     d.level_lower_bound,
                     d.level_upper_bound,
                     d.risk_id,
                     d.risk_name,
                     d.risk_description,
                     d.model_id,
                     d.model_version,
                     d.model_description,
                     d.group_id,
                     d.group_name,
                     d.group_description
                from w_risk_ds as d
               where not exists (select 1
                                   from w_risk_d as t
                                  where t.level_id = d.level_id
                                    and t.risk_id = d.risk_id
                                    and t.model_id = d.model_id
                                    and t.model_version = d.model_version
                                    and t.group_id = d.group_id)
               order by d.level_id,
                        d.risk_id
   loop
      select t.w_id
        into old_id
        from w_risk_d as t
       where t.level_id = rec.level_id
         and t.risk_id = rec.risk_id
         and t.model_id = rec.model_id
         and t.model_version = rec.model_version
         and t.group_id = rec.group_id
       order by t.end_dt desc, t.w_id desc
       limit 1;

      insert into w_risk_d (
                            level_id,
                            level_priority,
                            level_name,
                            level_lower_bound,
                            level_upper_bound,
                            risk_id,
                            risk_name,
                            risk_description,
                            model_id,
                            model_version,
                            model_description,
                            group_id,
                            group_name,
                            group_description,
                            ---
                            start_dt,
                            end_dt,
                            active_flg,
                            deleted_flg,
                            datasource
                           )
      values (
              rec.level_id,
              rec.level_priority,
              rec.level_name,
              rec.level_lower_bound,
              rec.level_upper_bound,
              rec.risk_id,
              rec.risk_name,
              rec.risk_description,
              rec.model_id,
              rec.model_version,
              rec.model_description,
              rec.group_id,
              rec.group_name,
              rec.group_description,
              ---
              cur_bdt + 1,
              '2999-01-01'::date,
              'Y',
              'N',
              src_str
             );

      if old_id is not null then
         update w_risk_d
            set end_dt = cur_bdt,
                update_dttm = localtimestamp,
                active_flg = 'N',
                datasource = src_str
          where w_id = old_id;
      end if;

   end loop;


   --- STEP 4 - Установка признака неактивной для записей с датой окончания действия меньше бизнес-даты DMA
   update w_risk_d
      set active_flg = 'N',
          update_dttm = localtimestamp,
          datasource = src_str
    where active_flg = 'Y'
      and end_dt < cur_bdt;

   --- дата окончания действия сокращена в DDS
       /*
          НЕ ПРИМЕНИМО для данного справочника (даты действия отсутствуют)
       */


   --- STEP 5 - Поиск записей физически удаленных в DDS
   for rec in select d.w_id,
                     d.level_id,
                     d.risk_id,
                     d.model_id,
                     d.model_version,
                     d.group_id
                from w_risk_d as d
               where d.deleted_flg = 'N'
                 and d.level_id > 0
                 and not exists (select 1
                                   from w_risk_d as t
                                  where t.level_id = d.level_id
                                    and t.risk_id = d.risk_id
                                    and t.model_id = d.model_id
                                    and t.model_version = d.model_version
                                    and t.group_id = d.group_id)


   loop
      insert into w_nsi_update_log (dict_name,
                                    cur_date_dma,
                                    error_content)
      values ('w_risk_d',
              cur_bdt,
              'Отсутствует в ml_nsi.ml_risk, level_id = ' || rec.level_id || ', risk_id = ' || rec.risk_id || ', model_id = ' || rec.model_id ||
                                          ', model_version = ' || rec.model_version || ', group_id = ' || rec.group_id);

      update w_risk_d
         set end_dt = cur_bdt,
             active_flg = 'N',
             deleted_flg = 'Y',
             update_dttm = localtimestamp,
             datasource = src_str
       where w_id = rec.w_id;
   end loop;

end;
$$ language plpgsql;


analyze w_risk_d;
