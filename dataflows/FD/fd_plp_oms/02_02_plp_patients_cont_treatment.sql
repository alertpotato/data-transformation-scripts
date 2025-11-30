/*
   Этап 2 - Питон расчет прогноза — старички
   Версия: 3
   Дата: 22.10.2023
   Автор: Борисенко Ю
   Изменения:
      версия: 1 - 15.11.2023 - Богословский О. - полный рефакторинг для DAG
      версия: 2 - 01.12.2023 - Устинов К., Богословский О. - замена константы на расчетное значение
      версия: 3 - 04.12.2023 - Изменен Шаг 2. Продолжаем старичков только последней схемой по дате
      версия: 4 - 17.01.2024 - Борисенко Ю. - KMP-2455
      версия: 5 - 07.02.2024 - Борисенко Ю. - KMP-2652 -заменить npolis на master_person_id
      версия: 6 - 27.02.2024 - Устинов К. - KMP-2741 - выбор пациента в случайном порядке с учетом кода региона
      версия: 7 - 26.06.2024 - Борисенко Ю. - KMP-3739 - Изменить шаги потока fd_plp_oms
*/

set search_path to dma_lek;

truncate table piton_ppls_future_df;                  -- данные накапливаются?
truncate table piton_ppls_future_df_transition_final; -- данные накапливаются?

truncate table piton_ppls_ptp;
truncate table piton_ppls_future_df_transition;
truncate table piton_ppls_future_df_transition_sheme;


-- Шаг 1. Старички, которые не закончили лечение
insert into piton_ppls_ptp
(
   region_cd,
   grp_code,
   ds,
   master_person_id,
   cycle_sh,
   out_dt_max,
   stat_cycle_num_first,
   stat_cycle_num_second,
   dur_sh,
   qty_sheme_first,
   qty_sheme_second
)
select t.region_cd,
       t.grp_code,
       t.ds,
       t.master_person_id,
       t.cycle_sh,
       t.out_dt_max + case
                         when t.out_dt_max + t.dur_sh::int2 <= (select max(max_out_dt)
                                                                  from piton_ppls_statistic_ds_df
                                                                 where region_cd = t.region_cd) then 31
                         else 0
                      end as out_dt_max,
       t.stat_cycle_num_first,
       t.stat_cycle_num_second,
       t.dur_sh,
       t.qty_sheme_first,
       t.qty_sheme_second
  from (select dfg.region_cd,
               dfg.grp_code,
               dfg.ds,
               dfg.master_person_id,
               dfg.cycle_sh,
               dfg.out_dt_max,
               len.cycle_num_first as stat_cycle_num_first,
               len.cycle_num_second as stat_cycle_num_second,
               plv_dose.dur_sh,     -- количество между введениями
               coalesce (sum(dfg.qty_sheme) filter (where dfg.rank_sheme = 1), 0) as qty_sheme_first,
               coalesce (sum(dfg.qty_sheme) filter (where dfg.rank_sheme = 2), 0) as qty_sheme_second
          from piton_ppls_dfg as dfg
               -- длительности схем по группам с учетом эталона
               join piton_ppls_onk_rez_length as len on (dfg.region_cd = len.region_cd
                                                     and dfg.ds = len.ds
                                                     and dfg.grp_code = len.grp_code
                                                     and dfg.cycle_sh = len.cycle_sh)
               -- промежуток между введениями
               left join piton_ppls_onk_plan_dose as plv_dose on (dfg.cycle_sh = plv_dose.code_sh)
               where (dfg.death_dt is null or dfg.death_dt > (select max(max_out_dt)
                                                                  from piton_ppls_statistic_ds_df
                                                                 where region_cd = dfg.region_cd))
         group by dfg.region_cd,
                  dfg.grp_code,
                  dfg.ds,
                  dfg.master_person_id,
                  dfg.cycle_sh,
                  dfg.out_dt_max,
                  len.cycle_num_first,
                  len.cycle_num_second,
                  plv_dose.dur_sh) t
 where t.stat_cycle_num_first > t.qty_sheme_first
   and (t.out_dt_max + t.dur_sh::int2 + 31::int2) > (select max(max_out_dt)
                                                       from piton_ppls_statistic_ds_df
                                                      where region_cd = t.region_cd)
   --константа исследуемого периода(select max(out_dt_max) from dev.piton_ppls_dfg dfg)
   --31 константа от экспертов. хотят =  31? + 7::int2) >
   --константа определена экспертами, пациенты пропускают применение лекарства.
   --применение в будующем > последней даты исл периода
;


analyze piton_ppls_ptp;



-- Шаг 2. Определение дат продолжения лечения первой схемой в будущем
insert into piton_ppls_future_df
(
   region_cd,
   grp_code,
   ds,
   master_person_id,
   cycle_sh,
   start_date,
   out_dt_max,
   i,
   d
)
with recursive r as
(
   select region_cd,
          grp_code,
          ds,
          master_person_id,
          cycle_sh,
          start_date,
          out_dt_max,
          i,
          d
     from (
           select region_cd,
                  grp_code,
                  ds,
                  master_person_id,
                  cycle_sh,
                  out_dt_max + dur_sh as start_date,
                  out_dt_max,
                  stat_cycle_num_first - qty_sheme_first as i,
                  dur_sh as d,
                  max(out_dt_max) over(partition by region_cd, ds, master_person_id) as out_dt_max_m
             from piton_ppls_ptp
          ) as t
    where t.out_dt_max = t.out_dt_max_m
    union all
   select region_cd,
          grp_code,
          ds,
          master_person_id,
          cycle_sh,
          start_date + d as start_date,
          out_dt_max,
          i - 1 as i,
          d as d
     from r
    where i > 1
)
select region_cd,
       grp_code,
       ds,
       master_person_id,
       cycle_sh,
       start_date,
       out_dt_max,
       i,
       d
  from r
 order by region_cd,
          grp_code,
          master_person_id,
          start_date;


analyze piton_ppls_future_df;



-- Шаг 3. старички-пациенты продолжающие лечение в будующем по второй схеме
insert into piton_ppls_future_df_transition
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
               max(tr.start_date) as future_start_date_first_sheme,
               row_number() over (partition by tr.region_cd, tr.grp_code order by random()) as rn --обеспечивает случайный порядок пациентов
          from piton_ppls_future_df as tr
         group by tr.region_cd,
                  tr.grp_code,
                  tr.ds,
                  tr.master_person_id
       ) as t
       join (select fut.region_cd,
                    fut.grp_code,
                    fut.ds,
                    tr.sheme_share_segment, --доля переходящих на вторую схему лечения
                    count(distinct fut.master_person_id) as qty_patient, --количество пациенттов продолжающих лечение
                    ceil(count(distinct fut.master_person_id) * tr.sheme_share_segment) as qty_patient_long
               from piton_ppls_future_df as fut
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


analyze piton_ppls_future_df_transition;



-- Шаг 4. Определить лечащимся второй схемой в будующем схемы перехода
insert into piton_ppls_future_df_transition_sheme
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
-- набор содержит список схем на которые могут перейти старички. количество строк по каждой схеме равно или больше (округление)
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
                     from piton_ppls_future_df_transition   -- кто перейдет на вторую схему
                    group by region_cd,                     -- регион
                             grp_code,                      -- синтетическая группа пациентов
                             ds
                  ) as t on (rez_c.region_cd = t.region_cd
                         and rez_c.grp_code = t.grp_code
                         and rez_c.ds = t.ds)
       where pr_sheme_second > 0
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
     from piton_ppls_future_df_transition as patient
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


analyze piton_ppls_future_df_transition_sheme;




-- Шаг 5. Опреледяем все введения по второй схеме в будующем
insert into piton_ppls_future_df_transition_final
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
          dfg.future_start_date_first_sheme as future_start_date_second_sheme,
          dfg.cycle_sh,
          len.cycle_num_first as i,          -- количество введений
          plv_dose.dur_sh as d               -- промежуток между введениями
     from piton_ppls_future_df_transition_sheme as dfg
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


analyze piton_ppls_future_df_transition_final;
