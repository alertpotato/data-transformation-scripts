/*
   Заполнение таблицы w_nsi_f014_d — Классификатор причин отказа в оплате медицинской помощи (санкции)
   Версия: 1
   Дата: 05.04.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;


do $$
declare
   rec         record;
   cur_bdt     date:= '{{params.cur_date_dma}}'::date;
   old_id      bigint;
   src_str     varchar(50):= 'incremental dds.nsi_f014';

begin

   --- STEP 1 - Реализация SCD-2 для записей, неявно измененных в DDS
   for rec in select v.id,
                     v.business_key,
                     v.name,
                     v.reason,
                     v.pg_cd,
                     v.k_non_payment,
                     v.k_penalty,
                     v.comment,
                     v.end_dt,
                     v.old_w_id
                from (select distinct on (t.id)
                             s.id,
                             s.business_key,
                             s.name,
                             s.reason,
                             s.pg_cd,
                             s.k_non_payment,
                             s.k_penalty,
                             s.comment,
                             s.end_dt,
                             t.w_id as old_w_id,
                             ---
                             (s.name = t.name and
                             s.reason = t.reason and
                             s.pg_cd = t.pg_cd and
                             s.k_non_payment = t.k_non_payment and
                             s.k_penalty = t.k_penalty and
                             s.comment = t.comment) as all_res
                        from w_nsi_f014_ds as s
                             join w_nsi_f014_d as t on (t.id = s.id
                                                    and t.business_key = s.business_key
                                                    and cur_bdt between t.start_dt and t.end_dt)
                       where s.id > 0
                       order by t.id, t.end_dt desc, t.w_id desc
                     ) v
               where v.all_res = false
   loop
      insert into w_nsi_f014_d (
                                id,
                                business_key,
                                name,
                                reason,
                                pg_cd,
                                k_non_payment,
                                k_penalty,
                                comment,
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
              rec.name,
              rec.reason,
              rec.pg_cd,
              rec.k_non_payment,
              rec.k_penalty,
              rec.comment,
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

      update w_nsi_f014_d
         set end_dt = cur_bdt,
             update_dttm = localtimestamp,
             datasource = src_str
       where w_id = rec.old_w_id;
   end loop;


   --- STEP 2 - Контроль некорректного изменения бизнес-ключа существующих записей
   for rec in select s.id,
                     s.business_key as ds_bkey,
                     t.business_key as d_bkey
                from w_nsi_f014_ds as s
                     join w_nsi_f014_d as t on (t.id = s.id and t.business_key <> s.business_key)
   loop
      insert into w_nsi_update_log (dict_name,
                                    cur_date_dma,
                                    error_content)
      values ('w_nsi_f014_d',
              cur_bdt,
              'Несовпадение бизнес-ключа, d_id = ' || rec.id || ', d_business_key = ' || rec.d_bkey || ', ds_bkey = ' || rec.ds_bkey);
   end loop;


   --- STEP 3 - Запись новых значений
   for rec in select d.id,
                     d.business_key,
                     d.name,
                     d.reason,
                     d.pg_cd,
                     d.k_non_payment,
                     d.k_penalty,
                     d.comment,
                     d.start_dt,
                     d.end_dt
                from w_nsi_f014_ds as d
               where not exists (select 1
                                   from w_nsi_f014_d as t
                                  where t.id = d.id)
               order by d.id
   loop
      select t.w_id
        into old_id
        from w_nsi_f014_d as t
       where t.business_key = rec.business_key
       order by t.end_dt desc, t.w_id desc
       limit 1;

      insert into w_nsi_f014_d (id,
                                business_key,
                                name,
                                reason,
                                pg_cd,
                                k_non_payment,
                                k_penalty,
                                comment,
                                ---
                                start_dt,
                                end_dt,
                                active_flg,
                                deleted_flg,
                                datasource)
      values (rec.id,
              rec.business_key,
              rec.name,
              rec.reason,
              rec.pg_cd,
              rec.k_non_payment,
              rec.k_penalty,
              rec.comment,
              ---
              rec.start_dt,
              rec.end_dt,
              'Y',
              'N',
              src_str);

      if old_id is not null then
         update w_nsi_f014_d
            set end_dt = cur_bdt,
                update_dttm = localtimestamp,
                active_flg = 'N',
                datasource = src_str
          where w_id = old_id;
      end if;

   end loop;


   --- STEP 4 - Установка признака неактивной для записей с датой окончания действия меньше бизнес-даты DMA
   update w_nsi_f014_d
      set active_flg = 'N',
          update_dttm = localtimestamp,
          datasource = src_str
    where active_flg = 'Y'
      and end_dt < cur_bdt;

   --- дата окончания действия сокращена в DDS
   update w_nsi_f014_d as d
      set end_dt = src.end_dt,
          datasource = src_str,
          active_flg = 'N',
          update_dttm = localtimestamp
     from dds.nsi_f014 as src
    where src.id = d.id
      and d.end_dt > current_date
      and not exists (select 1
                        from w_nsi_f014_ds as s
                       where s.id = d.id);


   --- STEP 5 - Поиск записей физически удаленных в DDS
   for rec in select d.id,
                     d.business_key
                from w_nsi_f014_d as d
               where d.deleted_flg = 'N'
                 and not exists (select 1
                                   from dds.nsi_f014 as n
                                  where n.id = d.id)
   loop
      insert into w_nsi_update_log (dict_name,
                                    cur_date_dma,
                                    error_content)
      values ('w_nsi_f014_d',
              cur_bdt,
              'Отсутствует в dds.nsi_f014, id = ' || rec.id || ', b_id = ' || rec.business_key);

      update w_nsi_f014_d
         set end_dt = cur_bdt,
             active_flg = 'N',
             deleted_flg = 'Y',
             update_dttm = localtimestamp,
             datasource = src_str
       where id = rec.id;
   end loop;

end;
$$ language plpgsql;


analyze w_nsi_f014_d;
