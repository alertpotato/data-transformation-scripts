/*
   Заполнение таблицы w_mperson_d - Измерение Справочник пациентов
   Версия: 2
   Дата: 24.10.2023
   Автор: Богословский О.
   Изменения:
      версия: 3.0 - 03.06.2024 - Богословский О. - переход на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;


do $$
declare
   rec         record;
   cur_bdt     date:= '{{params.cur_date_dma}}'::date;
   old_id      bigint;
   src_str     varchar(50):= 'incremental dds.master_person';

begin

   --- STEP 1 - Реализация SCD-2 для записей, неявно измененных в DDS
   for rec in select v.mperson_id,
                     v.oip,
                     v.enp_hash,
                     v.gender,
                     v.birth_dt,
                     v.birth_year,
                     v.death_dt,
                     v.death_year,
                     v.status_wrk_flg,
                     v.ctzn_rus_flg,
                     v.end_dt,
                     v.old_w_id
                from (select distinct on (t.mperson_id)
                             s.mperson_id,
                             s.oip,
                             s.enp_hash,
                             s.gender,
                             s.birth_dt,
                             s.birth_year,
                             s.death_dt,
                             s.death_year,
                             s.status_wrk_flg,
                             s.ctzn_rus_flg,
                             s.end_dt,
                             t.w_id as old_w_id,
                             ---
                             (
                             coalesce(s.oip, 'X') = coalesce(t.oip, 'X') and
                             s.enp_hash = t.enp_hash and
                             s.gender = t.gender and
                             coalesce(s.birth_dt, '1900-01-01'::date) = coalesce(t.birth_dt, '1900-01-01'::date) and
                             coalesce(s.birth_year, 1900) = coalesce(t.birth_year, 1900) and
                             coalesce(s.death_dt, '1900-01-01'::date) = coalesce(t.death_dt, '1900-01-01'::date) and
                             coalesce(s.death_year, 1900) = coalesce(t.death_year, 1900) and
                             coalesce(s.status_wrk_flg, 'X') = coalesce(t.status_wrk_flg, 'X') and
                             coalesce(s.ctzn_rus_flg, 'X') = coalesce(t.ctzn_rus_flg, 'X')
                             ) as all_res
                        from w_mperson_ds as s
                             join w_mperson_d as t on (t.mperson_id = s.mperson_id
                                                   and cur_bdt between t.start_dt and t.end_dt)
                       where s.mperson_id > 0
                       order by t.mperson_id, t.end_dt desc, t.w_id desc
                     ) v
               where v.all_res = false
   loop
      insert into w_mperson_d (
                               mperson_id,
                               oip,
                               enp_hash,
                               gender,
                               birth_dt,
                               birth_year,
                               death_dt,
                               death_year,
                               status_wrk_flg,
                               ctzn_rus_flg,
                                ---
                               start_dt,
                               end_dt,
                               active_flg,
                               deleted_flg,
                               datasource
                              )
      values (
              rec.mperson_id,
              rec.oip,
              rec.enp_hash,
              rec.gender,
              rec.birth_dt,
              rec.birth_year,
              rec.death_dt,
              rec.death_year,
              rec.status_wrk_flg,
              rec.ctzn_rus_flg,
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

      update w_mperson_d
         set end_dt = cur_bdt,
             update_dttm = localtimestamp,
             active_flg = 'N',
             datasource = src_str
       where w_id = rec.old_w_id;
   end loop;


   --- STEP 2 - Контроль некорректного изменения бизнес-ключа существующих записей
       -- Не имеет смысла для данного справочника

   --- STEP 3 - Запись новых значений
   insert into w_mperson_d (
                            mperson_id,
                            oip,
                            enp_hash,
                            gender,
                            birth_dt,
                            birth_year,
                            death_dt,
                            death_year,
                            status_wrk_flg,
                            ctzn_rus_flg,
                            ---
                            start_dt,
                            end_dt,
                            active_flg,
                            deleted_flg,
                            datasource
                           )
   select d.mperson_id,
          d.oip,
          d.enp_hash,
          d.gender,
          d.birth_dt,
          d.birth_year,
          d.death_dt,
          d.death_year,
          d.status_wrk_flg,
          d.ctzn_rus_flg,
          ---
          d.start_dt,
          d.end_dt,
          'Y',
          'N',
          src_str
     from w_mperson_ds as d
    where not exists (select 1
                        from w_mperson_d as t
                       where t.mperson_id = d.mperson_id)
    order by d.mperson_id;


   --- STEP 4 - Установка признака неактивной для записей с датой окончания действия меньше бизнес-даты DMA
       -- Выполняется на шаге STEP 1
   --- дата окончания действия сокращена в DDS
       -- Не имеет смысла для данного справочника


   --- STEP 5 - Поиск записей физически удаленных в DDS
       -- Очень накладно по ресурсам и не имеет смысла для данного справочника

end;
$$ language plpgsql;


analyze w_mperson_d;
