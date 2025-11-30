/*
   Этап 3 - Питон расчет прогноза - новички
   Версия: 0.1
   Дата: 14.10.2023
   Автор: Борисенко Ю.
   Изменения:
      версия: 1 - 15.11.2023 - Богословский О. - полный рефакторинг для DAG
      версия: 2 - 15.11.2023 - Борисенко Ю., Богословский О. - корректировка в связи с изменением алгоритма
      версия: 3 - 20.12.2023 - Борисенко Ю. - KMP-2310 - строки где есть is_valid
      версия: 4 - 17.01.2024 - Борисенко Ю. - KMP-2455
      версия: 5 - 07.02.2024 - Борисенко Ю. - KMP-2652 -заменить npolis на master_person_id
      версия: 6 - 26.06.2024 - Борисенко Ю. - KMP-3739 - Изменить шаги потока fd_plp_oms
*/

set search_path to dma_lek;

truncate table piton_ppls_new_patient_shema_first; -- данные накапливаются?

truncate table piton_ppls_new_patient;
truncate table piton_ppls_new_patient_shema;
truncate table piton_ppls_new_patient_shema_day;
truncate table piton_ppls_newbie_df_transition;
truncate table piton_ppls_newbie_df_transition_final;
truncate table piton_ppls_newbie_df_transition_sheme;


-- Шаг 1. определение кол-ва новичков на истории старичков по месяцам
insert into piton_ppls_new_patient
(
   region_cd,
   ds,
   grp_code,
   interval_month,
   qty_new_patient
)
select trd.region_cd,
       trd.ds as ds,
       trd.grp_code,
       max(stat_period.interval_month_future) as interval_month,
       ceil(
            max(coef2.pr_grp_code) * max(coef.polis_unik) * max(stat_period.interval_month_future) /
            (
             case
                when max(stat_period.interval_month_old) = 0 then 1
                else max(stat_period.interval_month_old)
             end
            )
           ) as qty_new_patient
  from piton_ppls_df as trd
       join (
             select trd2.region_cd,
                    trd2.ds ds,
                    count(distinct trd2.master_person_id) as polis_unik
               from piton_ppls_df as trd2
              -- where is_valid = true ---  для статистики пациентов соответствие КР не учитываем
              group by trd2.region_cd,
                       trd2.ds
            ) as coef on (trd.ds = coef.ds
                      and coef.region_cd = trd.region_cd)
       join piton_ppls_statistic_ds_df as stat_period on (stat_period.region_cd = trd.region_cd
                                                      and stat_period.ds = trd.ds)
       join piton_ppls_statistic_grp_code_df as coef2 on (trd.ds = coef2.ds
                                                      and coef2.region_cd = trd.region_cd
                                                      and coef2.grp_code = trd.grp_code)
  -- where trd.is_valid = true ---  для статистики пациентов соответствие КР не учитываем
  group by trd.region_cd,
          trd.ds,
          trd.grp_code
;


analyze piton_ppls_new_patient;



-- Шаг 2а. Определение схем лечения - кол-во новичков по регионам и синтетическим группам с распределением по схемам (+ количество циклов)
-- устанавливаем дату первого введения добавляем количество введения по схеме и промежуток между введениями
insert into piton_ppls_new_patient_shema
(
   region_cd,
   ds,
   grp_code,
   cycle_sh,
   qty_new_patient_sheme,
   i,
   d,
   future_start_date_first_sheme,
   qty_new_patient_sheme_death,
   i_death
)
select npat.region_cd,
       npat.ds,
       npat.grp_code,
       rez.cycle_sh,                -- схема введения
       ceil(npat.qty_new_patient * rez.pr_sheme_first) as qty_new_patient_sheme, -- количество новых пациентов
       len.cycle_num_first as i,    -- количество введений
       plv_dose.dur_sh as d,        -- промежуток между введениями
       sds.max_out_dt + (round(random() * (sds.interval_month_future * 30.4 /
                         ceil(npat.qty_new_patient * rez.pr_sheme_first)::int2) + 1)::int2) as future_start_date_first_sheme,
       coalesce(ceil(ceil(npat.qty_new_patient * rez.pr_sheme_first) * dh.q_patient_death), 0) as qty_new_patient_sheme_death, -- количество пациентов новичков которые умрут
       coalesce(dh.avg_cycle_sh_death, 0) as i_death -- количество введений у умерших пациентов
  from piton_ppls_new_patient as npat
       join piton_ppls_rez_count as rez on (npat.region_cd::bigint = rez.region_cd
                                        and npat.ds = rez.ds
                                        and npat.grp_code = rez.grp_code
                                        and rez.pr_sheme_first <> 0)
       -- длительности схем по группам с учетом эталона
       join piton_ppls_onk_rez_length as len on (npat.region_cd::int8 = len.region_cd
                                             and npat.ds = len.ds
                                             and npat.grp_code = len.grp_code
                                             and rez.cycle_sh = len.cycle_sh)
       -- промежуток между введениями
       join piton_ppls_onk_plan_dose as plv_dose on (rez.cycle_sh = plv_dose.code_sh)
       -- статистика
       join piton_ppls_statistic_ds_df as sds on (len.ds = sds.ds
                                              and len.region_cd = sds.region_cd)
       left join piton_stat_death_df as dh on (npat.region_cd = dh.region_cd
                                           and npat.ds = dh.ds
                                           and npat.grp_code = dh.grp_code
                                           and rez.cycle_sh = dh.cycle_sh)
;


analyze piton_ppls_new_patient_shema;



-- Шаг 3. Расчет распределения пациентов по датам начала цикла (дата применения).
-- применяется константа окончания даты интервала планирования
insert into piton_ppls_new_patient_shema_day
(
   master_person_id,
   rn,
   region_cd,
   ds,
   grp_code,
   cycle_sh,
   future_start_date_first_sheme,
   minute_all,
   qty_new,
   interval_minute
)
select 'reg_' || t.region_cd || '_' || t.ds || '_' || row_number() over() as master_person_id,
       t.rn,
       t.region_cd,
       t.ds,
       t.grp_code,
       t.cycle_sh,
       t.future_start_date_first_sheme,
       t.minute_all,
       t.qty_new,
       t.interval_minute
  from (
        with recursive r as
           (
            select 1 as rn, -- номер пациента в группе, часть надо ограничить по количеству введений.
                   np.region_cd,
                   np.ds,
                   np.grp_code,
                   np.cycle_sh,
                   np.future_start_date_first_sheme::timestamp as t0,                                 -- дата первого введения первого пациента
                   np.future_start_date_first_sheme::timestamp as future_start_date_first_sheme,      -- дата первого введения
                   ('2024-12-31'::date - np.future_start_date_first_sheme) * 24 * 60 as minute_all,   -- кол-во дней планирования будующего
                   sum(np.qty_new_patient_sheme) as qty_new,                                          -- количество применений в группе
                   ('2024-12-31'::date - np.future_start_date_first_sheme) * 24 * 60 /
                      (case
                          when (sum(np.qty_new_patient_sheme)) <= 0 then 1
                          else (sum(np.qty_new_patient_sheme))
                       end) as interval_minute
             from piton_ppls_new_patient_shema as np
            where np.qty_new_patient_sheme > 0
            group by np.region_cd,
                     np.ds,
                     np.grp_code,
                     np.cycle_sh ,
                     np.future_start_date_first_sheme
            union all
           -- рекурсивная часть в которой определяем даты применения лекарства про.
           select r.rn + 1 as rn,
                  r.region_cd,
                  r.ds,
                  r.grp_code,
                  r.cycle_sh,
                  r.t0,
                  r.t0 + (interval '1 minute' * round((qty_new - random()) * r.interval_minute)) as future_start_date_first_sheme,
                  minute_all,                -- интервал
                  qty_new - 1 as qty_new,    -- количество применений в группе
                  interval_minute
             from r
            where qty_new > 1
           )
        select *
          from r
       ) t
;


analyze piton_ppls_new_patient_shema_day;


-- Шаг 4. Расчет распределения по новой схеме
insert into piton_ppls_new_patient_shema_first
(
   master_person_id,
   region_cd,
   ds,
   grp_code,
   cycle_sh,
   rn,
   loading_inj_flg,
   future_start_date_first_sheme,
   i,
   d
)
with recursive r as
(
   select pat.master_person_id,
          pat.region_cd,
          pat.ds,
          pat.grp_code,
          pat.cycle_sh,
          pat.rn,
          0 as loading_inj_flg,
          pat.future_start_date_first_sheme,
          case
             when qty_new_patient_sheme_death > 0 and (qty_new_patient_sheme - qty_new_patient_sheme_death) >= pat.rn
                then len_d.i_death
             else len.cycle_num_first
          end as i, -- количество введений
          plv_dose.dur_sh as d --промежуток между введениями
     from piton_ppls_new_patient_shema_day as pat
          -- длительности схем по группам с учетом эталона
          join piton_ppls_onk_rez_length as len on (pat.region_cd::int8 = len.region_cd
                                                and pat.ds= len.ds
                                                and pat.grp_code = len.grp_code
                                                and pat.cycle_sh = len.cycle_sh)
          left join piton_ppls_new_patient_shema as len_d on (pat.region_cd::int8 = len_d.region_cd
                                                          and pat.ds = len_d.ds
                                                          and pat.grp_code = len_d.grp_code
                                                          and pat.cycle_sh = len_d.cycle_sh)
          -- промежуток между введениями
          join piton_ppls_onk_plan_dose as plv_dose on (pat.cycle_sh = plv_dose.code_sh)
    union all
          -- рекурсивная часть в которой определяем даты применения лекарства про.
   select r.master_person_id,
          r.region_cd,
          r.ds,
          r.grp_code,
          r.cycle_sh,
          r.rn,
          0 as loading_inj_flg, -- флаг первого применения (введения) первой схемой для пациента. цикл (схемы)
          r.future_start_date_first_sheme::date + r.d as future_start_date_first_sheme,
          r.i - 1 as i, --количество введений
          r.d  --промежуток между введениями
     from r
    where i > 1
)
select master_person_id,
       region_cd,
       ds,
       grp_code,
       cycle_sh,
       rn,
       loading_inj_flg,
       future_start_date_first_sheme,
       i,
       d
  from r
 order by r.master_person_id
;


analyze piton_ppls_new_patient_shema_first;



-- Шаг 5. Определение первых схем введения для нагрузочной дозы
update piton_ppls_new_patient_shema_first as upd
   set loading_inj_flg = 1
  from (
         select master_person_id,
                region_cd,
                ds,
                grp_code,
                cycle_sh,
                max(npat.i) i
           from piton_ppls_new_patient_shema_first as npat
          group by master_person_id,
                   region_cd,
                   ds,
                   grp_code,
                   cycle_sh
       ) as t
 where upd.master_person_id = t.master_person_id
   and upd.region_cd = t.region_cd
   and upd.ds = t.ds
   and upd.grp_code = t.grp_code
   and upd.cycle_sh = t.cycle_sh
   and upd.i = t.i
;


-- переход прогнозных пациентов
-- Шаг 6. новички-пациенты продолжающие лечение в будущем по второй схеме
insert into piton_ppls_newbie_df_transition
(
   region_cd,
   grp_code,
   ds,
   master_person_id,
   future_start_date_first_sheme,
   rn,
   qty_patient_long
)
select t.region_cd,
       t.grp_code,
       t.ds,
       t.master_person_id,
       t.future_start_date_first_sheme,
       t.rn,
       trn.qty_patient_long
  from (select tr.region_cd,
               tr.grp_code,
               tr.ds,
               tr.master_person_id,
               max(tr.future_start_date_first_sheme) as future_start_date_first_sheme,
               row_number() over (partition by tr.region_cd, tr.grp_code order by random()) as rn  -- обеспечивает случайный порядок пациентов
          from piton_ppls_new_patient_shema_first as tr
         group by tr.region_cd,
                  tr.grp_code,
                  tr.ds,
                  tr.master_person_id
       ) as t
       join (select fut.region_cd,
                    fut.grp_code,
                    fut.ds,
                    tr.sheme_share_segment,                                -- доля переходящих на вторую схему лечения
                    count(distinct fut.master_person_id) as qty_patient,   -- количество пациенттов продолжающих лечение
                    ceil(count(distinct fut.master_person_id) * tr.sheme_share_segment) as qty_patient_long
               from piton_ppls_new_patient_shema_first as fut
                    join piton_ppls_dfg_transition as tr on (fut.region_cd = tr.region_cd
                                                         and fut.grp_code = tr.grp_code)
              group by fut.region_cd,
                       fut.grp_code,
                       fut.ds,
                       tr.sheme_share_segment
            ) as trn on (t.region_cd = trn.region_cd
                     and t.grp_code = trn.grp_code
                     and t.ds = trn.ds)
 where t.rn <= trn.qty_patient_long;


analyze piton_ppls_newbie_df_transition;



-- Шаг 7. Определить лечащимся второй схемой в будущем схемы перехода
insert into piton_ppls_newbie_df_transition_sheme
(
   region_cd,
   grp_code,
   ds,
   master_person_id,
   future_start_date_first_sheme,
   cycle_sh,
   qty
)
with sheme as
-- набор содержит список схем на которые могут перейти новые пациенты. количество строк по каждой схеме равно или больше (округление)
-- распределению количества переходящих на вторую схему по статистическим данным.
(
   with recursive r as
   (
      select rez_c.region_cd,
             rez_c.ds,
             rez_c.grp_code,
             rez_c.cycle_sh,
             ceil(rez_c.pr_sheme_second * t.qty_master_person_id) as qty_master_person_id_future
        from piton_ppls_rez_count as rez_c               -- распределение пациентов по схемам лечения в группе в долях, расчетное по прошлому
             join (select region_cd,                     -- регион
                          grp_code,                      -- синтетическая группа пациентов
                          ds,                            -- группа диагноза
                          count(distinct master_person_id) as qty_master_person_id
                     from piton_ppls_newbie_df_transition   -- кто перейдет на вторую схему
                    group by region_cd,                     -- регион
                             grp_code,                      -- синтетическая группа пациентов
                             ds
                  ) as t on (rez_c.region_cd = t.region_cd
                         and rez_c.grp_code = t.grp_code
                         and rez_c.ds = t.ds)
       where  rez_c.pr_sheme_second > 0
       union all
    -- рекурсивная часть
      select region_cd,
             ds,
             grp_code,
             cycle_sh,
             qty_master_person_id_future - 1 as qty_master_person_id_future
        from r
       where qty_master_person_id_future > 1
   )
   select row_number() over (partition by r.region_cd, r.grp_code, r.ds order by random( )) as rn,
          region_cd,
          ds,
          grp_code,
          cycle_sh,
          1 as qty
     from r
),
patient as
(
   select row_number() over (partition by patient.region_cd, patient.grp_code, patient.ds order by patient.future_start_date_first_sheme) as rn,
          patient.region_cd,
          patient.grp_code,
          patient.ds,
          patient.master_person_id,
          patient.future_start_date_first_sheme
     from piton_ppls_newbie_df_transition as patient
)
select patient.region_cd,
       patient.grp_code,
       patient.ds,
       patient.master_person_id,
       patient.future_start_date_first_sheme,
       sheme.cycle_sh,
       sheme.qty
  from patient
       left join sheme on (patient.region_cd = sheme.region_cd
                       and patient.grp_code = sheme.grp_code
                       and patient.ds = sheme.ds
                       and patient.rn = sheme.rn)
 order by patient.region_cd,
          patient.grp_code,
          patient.ds,
          patient.master_person_id,
          patient.future_start_date_first_sheme;


analyze piton_ppls_newbie_df_transition_sheme;



-- Шаг 8. Опреледяем все введения по второй схеме в будущем
insert into piton_ppls_newbie_df_transition_final
(
   region_cd,
   grp_code,
   ds,
   master_person_id,
   future_start_date_second_sheme,
   cycle_sh,
   i,
   d
)
with recursive r as
(
   -- стартовая часть рекурсии ("anchor")
   -- определяем промежуток между введением и количество введений
   select dfg.region_cd,
          dfg.grp_code,
          dfg.ds,
          dfg.master_person_id,
          dfg.future_start_date_first_sheme + plv_dose.dur_sh as future_start_date_second_sheme,
          dfg.cycle_sh,
          len.cycle_num_first as i,                -- количество введений
          plv_dose.dur_sh as d                     -- промежуток между введениями
     from piton_ppls_newbie_df_transition_sheme as dfg
          -- длительности схем по группам с учетом эталона
          join piton_ppls_onk_rez_length as len on (dfg.region_cd = len.region_cd
                                                and dfg.ds = len.ds
                                                and dfg.grp_code = len.grp_code
                                                and dfg.cycle_sh = len.cycle_sh)
          -- промежуток между введениями
          left join piton_ppls_onk_plan_dose as plv_dose on (dfg.cycle_sh = plv_dose.code_sh)
    union all
   -- рекурсивная часть в которой определяем даты применения лекарства про.
   select region_cd,
          grp_code,
          ds,
          master_person_id,
          future_start_date_second_sheme + d as future_start_date_second_sheme,
          cycle_sh,
          i - 1 as i,
          d as d
     from r
    where i > 1
)
select region_cd,
       grp_code,
       ds,
       master_person_id,
       future_start_date_second_sheme,
       cycle_sh,
       i,
       d
  from r
 order by region_cd,
          grp_code,
          master_person_id,
          future_start_date_second_sheme;


analyze piton_ppls_newbie_df_transition_final;
