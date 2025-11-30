/*
   Заполнение таблицы dma_pre.w_mo_d - Измерение Справочник МО
   Версия: 1
   Дата: 01.08.2023
   Автор: Богословский О.
   Изменения:
      версия: 2.0 - 22.12.2023 - Богословский О. - правила заполнения кода и названия региона
      версия: 3.0 - 22.12.2023 - Борисенко Ю. - фиктивное добавление СМО новых регионов
      версия: 4.0 - 08.02.2024 - Богословский О. - исправлена ошибка дубликатов mo_id=0
      версия: 5.0 - 01.04.2024 - Богословский О. - переход на инкрементальное обновление
      версия: 6.0 - 16.05.2024 - Богословский О. - KMP-3306 - Изменение источников словарей МО-лечения, МО-прикрепления
      версия: 7.0 - 06.06.2024 - Богословский О. - корректировка алгоритма сравнения и заполнения
      версия: 8.0 - 21.06.2024 - Богословский О. - KMP-3671 - Добавить в w_mo_d, w_lpu_d поле vedom_cd
*/

set search_path to dma_pre_oms, dma_calc;


do $$
declare
   rec         record;
   cur_bdt     date:= '{{params.cur_date_dma}}'::date;
   old_id      bigint;
   src_str     varchar(50):= 'incremental dds.nsi_mo';

begin

   --- STEP 1 - Реализация SCD-2 для записей, неявно измененных в DDS
   for rec in select v.mo_id,
                     v.mo_cd,
                     v.ogrn,
                     v.inn,
                     v.kpp,
                     v.mo_short_name,
                     v.mo_full_name,
                     v.ter_cd,
                     v.cd_1,
                     v.cd_2,
                     v.cd_3,
                     v.razdel_cd,
                     v.okato_cd,
                     v.centrum,
                     v.status,
                     v.okato_name,
                     v.tfoms_ogrn,
                     v.tfoms_short_name,
                     v.tfoms_full_name,
                     v.tfoms_region_cd,
                     v.region_cd,
                     v.region_name,
                     v.region_name_alt,
                     v.okrug_cd,
                     v.okrug_name,
                     v.vedom_id,
                     v.vedom_cd,
                     v.vedom_name,
                     v.end_dt,
                     v.old_w_id
                from (select distinct on (t.mo_id)
                             s.mo_id,
                             s.mo_cd,
                             s.ogrn,
                             s.inn,
                             s.kpp,
                             s.mo_short_name,
                             s.mo_full_name,
                             s.ter_cd,
                             s.cd_1,
                             s.cd_2,
                             s.cd_3,
                             s.razdel_cd,
                             s.okato_cd,
                             s.centrum,
                             s.status,
                             s.okato_name,
                             s.tfoms_ogrn,
                             s.tfoms_short_name,
                             s.tfoms_full_name,
                             s.tfoms_region_cd,
                             s.region_cd,
                             s.region_name,
                             s.region_name_alt,
                             s.okrug_cd,
                             s.okrug_name,
                             s.vedom_id,
                             s.vedom_cd,
                             s.vedom_name,
                             s.end_dt,
                             t.w_id as old_w_id,
                             ---
                             (coalesce(s.ogrn, 'X') = coalesce(t.ogrn, 'X') and
                             coalesce(s.inn, 'X') = coalesce(t.inn, 'X') and
                             s.mo_short_name = t.mo_short_name and
                             coalesce(s.mo_full_name, 'X') = coalesce(t.mo_full_name, 'X') and
                             coalesce(s.okato_cd, 'X') = coalesce(t.okato_cd, 'X') and
                             coalesce(s.okato_name, 'X') = coalesce(t.okato_name, 'X') and
                             coalesce(s.tfoms_short_name, 'X') = coalesce(t.tfoms_short_name, 'X') and
                             coalesce(s.tfoms_full_name, 'X') = coalesce(t.tfoms_full_name, 'X') and
                             coalesce(s.tfoms_region_cd, 'X') = coalesce(t.tfoms_region_cd, 'X') and
                             coalesce(s.region_cd, 'X') = coalesce(t.region_cd, 'X') and
                             coalesce(s.region_name, 'X') = coalesce(t.region_name, 'X') and
                             coalesce(s.okrug_cd, 'X') = coalesce(t.okrug_cd, 'X') and
                             coalesce(s.okrug_name, 'X') = coalesce(t.okrug_name, 'X') and
                             coalesce(s.vedom_id, 0) = coalesce(t.vedom_id, 0) and
                             coalesce(s.vedom_name, 'X') = coalesce(t.vedom_name, 'X')) as all_res
                        from w_mo_ds as s
                             join w_mo_d as t on (t.mo_id = s.mo_id
                                                    and t.mo_cd = s.mo_cd
                                                    and cur_bdt between t.start_dt and t.end_dt)
                       -- where s.mo_id > 0
                       order by t.mo_id, t.end_dt desc, t.w_id desc
                     ) v
               where v.all_res = false
   loop
      insert into w_mo_d (mo_id,
                          mo_cd,
                          ogrn,
                          inn,
                          kpp,
                          mo_short_name,
                          mo_full_name,
                          ter_cd,
                          cd_1,
                          cd_2,
                          cd_3,
                          razdel_cd,
                          okato_cd,
                          centrum,
                          status,
                          okato_name,
                          tfoms_ogrn,
                          tfoms_short_name,
                          tfoms_full_name,
                          tfoms_region_cd,
                          region_cd,
                          region_name,
                          region_name_alt,
                          okrug_cd,
                          okrug_name,
                          vedom_id,
                          vedom_cd,
                          vedom_name,
                          ---
                          start_dt,
                          end_dt,
                          active_flg,
                          deleted_flg,
                          datasource)
      values (rec.mo_id,
              rec.mo_cd,
              rec.ogrn,
              rec.inn,
              rec.kpp,
              rec.mo_short_name,
              rec.mo_full_name,
              rec.ter_cd,
              rec.cd_1,
              rec.cd_2,
              rec.cd_3,
              rec.razdel_cd,
              rec.okato_cd,
              rec.centrum,
              rec.status,
              rec.okato_name,
              rec.tfoms_ogrn,
              rec.tfoms_short_name,
              rec.tfoms_full_name,
              rec.tfoms_region_cd,
              rec.region_cd,
              rec.region_name,
              rec.region_name_alt,
              rec.okrug_cd,
              rec.okrug_name,
              rec.vedom_id,
              rec.vedom_cd,
              rec.vedom_name,
              ---
              cur_bdt + 1,
              case
                 when rec.end_dt > cur_bdt + 1 then rec.end_dt
                 else cur_bdt + 1
              end,
              'Y',
              'N',
              src_str);

      update w_mo_d
         set end_dt = cur_bdt,
             update_dttm = localtimestamp,
             datasource = src_str
       where w_id = rec.old_w_id;
   end loop;


   --- STEP 2 - Контроль некорректного изменения бизнес-ключа существующих записей
       -- После перехода на синтетический справочник не имеет смысла
/*
   for rec in select s.mo_id,
                     s.mo_cd as ds_mo_cd,
                     t.mo_cd as d_mo_cd
                from w_mo_ds as s
                     join w_mo_d as t on (t.mo_id = s.mo_id
                                          and t.mo_cd <> s.mo_cd)
               where s.mo_id > 0
   loop
      insert into w_nsi_update_log (dict_name,
                                    cur_date_dma,
                                    error_content)
      values ('w_mo_d',
              cur_bdt,
              'Несовпадение бизнес-ключа, mo_id = ' || rec.mo_id || ', d_mo_cd = ' || rec.d_mo_cd || ', ds_mo_cd = ' || rec.ds_mo_cd);
   end loop;
*/

   --- STEP 3 - Запись новых значений
   for rec in select d.mo_id,
                     d.mo_cd,
                     d.ogrn,
                     d.inn,
                     d.kpp,
                     d.mo_short_name,
                     d.mo_full_name,
                     d.ter_cd,
                     d.cd_1,
                     d.cd_2,
                     d.cd_3,
                     d.razdel_cd,
                     d.okato_cd,
                     d.centrum,
                     d.status,
                     d.okato_name,
                     d.tfoms_ogrn,
                     d.tfoms_short_name,
                     d.tfoms_full_name,
                     d.tfoms_region_cd,
                     d.region_cd,
                     d.region_name,
                     d.region_name_alt,
                     d.okrug_cd,
                     d.okrug_name,
                     d.vedom_id,
                     d.vedom_cd,
                     d.vedom_name,
                     d.start_dt,
                     d.end_dt
                from w_mo_ds as d
               where not exists (select 1
                                   from w_mo_d as t
                                  where t.mo_id = d.mo_id)
               order by d.mo_id
   loop
      select t.w_id
        into old_id
        from w_mo_d as t
       where t.mo_cd = rec.mo_cd
       order by t.end_dt desc, t.w_id desc
       limit 1;

      insert into w_mo_d (mo_id,
                          mo_cd,
                          ogrn,
                          inn,
                          kpp,
                          mo_short_name,
                          mo_full_name,
                          ter_cd,
                          cd_1,
                          cd_2,
                          cd_3,
                          razdel_cd,
                          okato_cd,
                          centrum,
                          status,
                          okato_name,
                          tfoms_ogrn,
                          tfoms_short_name,
                          tfoms_full_name,
                          tfoms_region_cd,
                          region_cd,
                          region_name,
                          region_name_alt,
                          okrug_cd,
                          okrug_name,
                          vedom_id,
                          vedom_cd,
                          vedom_name,
                          ---
                          start_dt,
                          end_dt,
                          active_flg,
                          deleted_flg,
                          datasource)
      values (rec.mo_id,
              rec.mo_cd,
              rec.ogrn,
              rec.inn,
              rec.kpp,
              rec.mo_short_name,
              rec.mo_full_name,
              rec.ter_cd,
              rec.cd_1,
              rec.cd_2,
              rec.cd_3,
              rec.razdel_cd,
              rec.okato_cd,
              rec.centrum,
              rec.status,
              rec.okato_name,
              rec.tfoms_ogrn,
              rec.tfoms_short_name,
              rec.tfoms_full_name,
              rec.tfoms_region_cd,
              rec.region_cd,
              rec.region_name,
              rec.region_name_alt,
              rec.okrug_cd,
              rec.okrug_name,
              rec.vedom_id,
              rec.vedom_cd,
              rec.vedom_name,
              ---
              rec.start_dt,
              rec.end_dt,
              'Y',
              'N',
              src_str);

      if old_id is not null then
         update w_mo_d
            set end_dt = cur_bdt,
                update_dttm = localtimestamp,
                active_flg = 'N',
                datasource = src_str
          where w_id = old_id;
      end if;

   end loop;


   --- STEP 4 - Установка признака неактивной для записей с датой окончания действия меньше бизнес-даты DMA
   update w_mo_d
      set active_flg = 'N',
          update_dttm = localtimestamp,
          datasource = src_str
    where active_flg = 'Y'
      and end_dt < cur_bdt;

   --- дата окончания действия сокращена в DDS
   update w_mo_d as d
      set end_dt = src.end_dt,
          datasource = src_str,
          active_flg = 'N',
          update_dttm = localtimestamp
     from dds.nsi_mo as src
    where src.id = d.mo_id
      and src.mo_cd = d.mo_cd
      and src.end_dt < cur_bdt
      and d.end_dt >= cur_bdt
      and d.active_flg = 'Y'
      and not exists (select 1
                        from w_mo_ds as s
                       where s.mo_id = d.mo_id);


   --- STEP 5 - Поиск записей физически удаленных в DDS
   for rec in select d.mo_id,
                     d.mo_cd
                from w_mo_d as d
               where d.deleted_flg = 'N'
                 and d.mo_id > -2
                 and not exists (select 1
                                   from dds.nsi_mo as n
                                  where n.id = d.mo_id)
   loop
      insert into w_nsi_update_log (dict_name,
                                    cur_date_dma,
                                    error_content)
      values ('w_mo_d',
              cur_bdt,
              'Отсутствует в dds.nsi_mo, id = ' || rec.mo_id || ', mo_cd = ' || rec.mo_cd);

      update w_mo_d
         set end_dt = cur_bdt,
             active_flg = 'N',
             deleted_flg = 'Y',
             update_dttm = localtimestamp,
             datasource = src_str
       where mo_id = rec.mo_id;
   end loop;

end;
$$ language plpgsql;


analyze w_mo_d;
