/*
   Этап 1 - Питон расчет прогноза - сбор статистики
   Параметры: {{params.period_cd}}, {{params.region_cd}}, {{params.model_cd}}
   Версия: 0.1
   Дата: 14.10.2023
   Автор: Борисенко Ю.
   Потенциальные параметры:
      1. Интервал истории, даты начала и окончания анализа исторических данных случаев применения схем,
         количество месяцев '2022-01-01'::date, '2023-04-30'::date, 16
      2. Интервал прогнозирования,  даты начала и окончания прогнозирования данных случаев применения схем,
         количество месяцев '2023-05-01'::date '2024-12-31'::date, 20
      3. Количество дней смещения начала Дата случая лечения по схеме новичков (установлено 30).
      4. Интервал случайного разброса Дата случая лечения по схеме новичков
         a-начало интервала (установлено 1), b - окончание интервала ((установлено 30))
      5. Среднестатистические антропометрические данные (рост, вес, площадь тела) применяемые ко всем регионам и синтетическим группам
   Изменения:
      версия: 1 - 14.11.2023 - Богословский О. - полный рефакторинг для DAG
      версия: 2 - 28.11.2023 - Борисенко Ю., Богословский О. - изменение алгоритма
      версия: 3 - 04.12.2023 - Устинов К., Богословский О. - изменение констант (период)
      версия: 4 - 20.12.2023 - Борисенко Ю. - KMP-2310 - изменения: строки где есть is_valid.
      версия: 5 - 17.01.2024 - Борисенко Ю. - KMP-2455
      версия: 6 - 07.02.2024 - Борисенко Ю. - KMP-2652 -заменить npolis на master_person_id
      версия: 7 - 04.06.2024 - Борисенко Ю. - Добавлено "and cycle_sh is not null"
      версия: 8 - 26.06.2024 - Борисенко Ю. - KMP-3739 - Изменить шаги потока fd_plp_oms
*/

set search_path to dma_lek;

truncate table piton_ppls_df; -- данные накапливаются?

truncate table piton_ppls_dfg;
truncate table piton_ppls_dfgg;
truncate table piton_ppls_rez_count;
truncate table piton_ppls_dfg_transition;
truncate table piton_ppls_df_et;
truncate table piton_ppls_onk_plan_dose;
truncate table piton_ppls_onk_rez_length;
truncate table piton_ppls_statistic_grp_code_df;


/*
   Шаг 1
   Создание выборки для дальнейших расчетов с условиями:
   1 ограничение по "Интервалу истории", '2022-01-01'::date AND out_dt <= '2023-04-30'::date
*/

insert into piton_ppls_df
(
   id,
   region_cd,
   ds,
   grp_code,
   master_person_id,
   cycle_sh,
   in_dt,
   sl_id,
   out_dt_max,
   wei,
   hei,
   bsa,
   usl_ok_cd,
   death_dt,
   is_valid
)
select id,
       region_cd,
       ds1 as ds,
       grp_code,
       master_person_id AS master_person_id,
       cycle_sh,
       in_dt,
       sl_id,
       out_dt as out_dt_max,
       wei,
       hei,
       bsa,
       usl_ok_cd,
       death_dt,
       is_valid
  from plp_dds_treatment
 where sl_ccl_num = 1
   and cycle_sh is not null
   and in_dt >= '2019-01-01'::date
   and out_dt <= '2023-04-30'::date
/*
   and period_cd = case {{params.period_cd}}
                      when 0 then period_cd
                      else {{params.period_cd}}
                   end
   and region_cd = case {{params.region_cd}}
                      when 0 then region_cd
                      else {{params.region_cd}}
                   end
*/
;

analyze piton_ppls_df;



-- Шаг 2. Таблица последовательности циклов (цепочек) старичков, с количеством применений схем в цикле и датой окончания первого применения схемы в цикле
insert into piton_ppls_dfg
(
   region_cd,
   ds,
   grp_code,
   master_person_id,
   cycle_sh,
   out_dt_max,
   death_dt,
   qty_sheme,
   rank_sheme
)
with d as
(
   select vd.id,
          vd.region_cd,
          vd.ds,
          vd.grp_code,
          vd.master_person_id,
          vd.cycle_sh,
          vd.out_dt_max,
          vd.death_dt,
          row_number() over p_np_o_dt - row_number() over p_np_sh_o_dt as shg
     from piton_ppls_df as vd
     where (vd.death_dt is null or vd.death_dt - vd.out_dt_max > 30)
     and vd.is_valid = true -- из цепочек исключаются схемы не по КР
   window p_np_o_dt as (partition by vd.grp_code, vd.master_person_id order by vd.out_dt_max::date),
          p_np_sh_o_dt as (partition by vd.grp_code, vd.master_person_id, vd.cycle_sh order by vd.out_dt_max::date)
),
d2 as
(
   select region_cd,
          ds,
          grp_code,
          master_person_id,
          cycle_sh,
          min(out_dt_max) as min_out_dt,
          max(out_dt_max) as max_out_dt,
          max(death_dt) as death_dt,
          count(id) as cnt,
          row_number() over (partition by grp_code, master_person_id order by min(out_dt_max)::date) as rn
     from d
    group by region_cd,
             ds,
             master_person_id,
             cycle_sh,
             grp_code,
             shg
    order by master_person_id,
             min(out_dt_max)
)
select region_cd,
       ds,
       grp_code,
       master_person_id,
       cycle_sh,
       max_out_dt as out_dt_max,
       death_dt,
       cnt as qty_sheme,
       rn as rank_sheme
  from d2;

analyze piton_ppls_dfg;


-- Шаг 3. Пропущен

-- Шаг 4. Распределение первых и вторых схем лечения старичков
insert into piton_ppls_dfgg
(
   region_cd,
   grp_code,
   ds,
   cycle_sh,
   qty_sheme_first,
   qty_sheme_avg_first,
   qty_patient_first,
   qty_sheme_second,
   qty_sheme_avg_second,
   qty_patient_second
)
select region_cd,
       grp_code,
       ds,
       cycle_sh,
       coalesce (sum(qty_sheme) filter (where rank_sheme = 1), 0) as qty_sheme_first,
       coalesce (ceil(avg(qty_sheme) filter (where rank_sheme = 1)), 0) as qty_sheme_avg_first,
       count(distinct master_person_id) filter (where rank_sheme = 1) as qty_patient_first,
       sum(qty_sheme) filter (where rank_sheme = 2) as qty_sheme_second,
       coalesce (ceil(avg(qty_sheme) filter (where rank_sheme = 2)), 0) as qty_sheme_avg_second,
       count(distinct master_person_id) filter (where rank_sheme = 2) as qty_patient_second
  from piton_ppls_dfg
 where rank_sheme in (1, 2)
 group by region_cd,
          grp_code,
          ds,
          cycle_sh;


analyze piton_ppls_dfgg;



-- Шаг 5. Статистика количества пациентов с делением схем на первая\вторая  схема применения.
insert into piton_ppls_rez_count
(
   region_cd,
   ds,
   grp_code,
   cycle_sh,
   qty_sheme_first,
   qty_sheme_first_all,
   pr_sheme_first,
   qty_sheme_second,
   qty_sheme_second_all,
   pr_sheme_second
)
select region_cd,
       ds,
       grp_code,
       cycle_sh,
       qty_patient_first as qty_sheme_first,
       coalesce((sum(qty_patient_first) over (partition by region_cd, ds, grp_code)), 0) as qty_sheme_first_all,
       case
          when qty_patient_first > 0 then qty_patient_first/(sum(qty_patient_first) over (partition by region_cd, ds, grp_code))::numeric(9, 5)
          else 0
       end as pr_sheme_first,
       coalesce(qty_patient_second, 0) as qty_sheme_second,
       coalesce((sum(qty_patient_second) filter (where qty_patient_second > 0 or qty_patient_second is not null) over (partition by region_cd, ds, grp_code)), 0) as qty_sheme_second_all,
       case
          when qty_patient_second > 0 then qty_patient_second/(sum(qty_patient_second) over (partition by region_cd, ds, grp_code))::numeric(9, 5)
          else 0
       end as pr_sheme_second
  from piton_ppls_dfgg;


analyze piton_ppls_rez_count;



-- Шаг 6. Статистические данные - Доля переходящих пациентов с первой на вторую схемы
insert into piton_ppls_dfg_transition
(
   region_cd,
   ds,
   grp_code,
   qty_patient_first,
   qty_patient_second,
   sheme_share_segment
)
select region_cd,
       ds,
       grp_code,
       sum(qty_patient_first) as qty_patient_first,
       sum(qty_patient_second) as qty_patient_second,
       case
          when sum(qty_patient_first) <= 0 then 0
          else sum(qty_patient_second)/sum(qty_patient_first)
       end as sheme_share_segment
  from piton_ppls_dfgg
 group by region_cd,
          ds,
          grp_code
 order by region_cd,
          ds,
          grp_code;


analyze piton_ppls_dfg_transition;



-- Шаг 7. Эталон длительности схем по группам
insert into piton_ppls_df_et
(
   a_grp,
   sh_code,
   cycle_num
)
select distinct grp as a_grp,
       sh_code,
       coalesce(cycle_num, 0) as cycle_num
  from v_sh_reference_grp
 where cycle_num is not null;


analyze piton_ppls_df_et;



-- Шаг 8. Нормы длительности промежутка между случаями применения схемы
-- dur_sh - поле определяющее промежуток времени между инекциями
-- выбор с учетом периода действия записи в onk_plan_dose
insert into piton_ppls_onk_plan_dose
(
   year_sh,
   code_sh,
   dur_sh
)
select '{{ params.model_cd }}' as year_sh,
       code_sh,
       max(dur_sh) as dur_sh
  from onk_plan_dose
  where ('{{ params.model_cd }}'||'-01-01')::date between start_dt and end_dt
 group by year_sh,
          code_sh;


analyze piton_ppls_onk_plan_dose;



-- Шаг 9. Длительности схем по группам по эталону dev.piton_ppls_gt_et, добавление статистических данных при их отсутствии
insert into piton_ppls_onk_rez_length
(
   region_cd,
   ds,
   grp_code,
   cycle_sh,
   cycle_num_first,
   cycle_num_second
)
select dfgg.region_cd,
       dfgg.ds,
       dfgg.grp_code,
       dfgg.cycle_sh,
       coalesce (et.cycle_num, dfgg.qty_sheme_avg_first) as cycle_num_first,
       coalesce (et.cycle_num, dfgg.qty_sheme_avg_second) as cycle_num_second
  from piton_ppls_dfgg as dfgg
       left join piton_ppls_df_et as et on (dfgg.grp_code = et.a_grp
                                        and dfgg.cycle_sh = et.sh_code);


analyze piton_ppls_onk_rez_length;



-- Шаг 10. Статистика распределения весовых коэффициентов на каждую клиническую группу
insert into piton_ppls_statistic_grp_code_df
(
   region_cd,
   ds,
   grp_code,
   qty_ds,
   qty_grp_code,
   pr_grp_code
)
select tab.region_cd,
       tab.ds,           -- нозология
       tab.grp_code,     -- синтетическая группа
       sum(tab.qty_grp_code) over (partition by region_cd, ds) as qty_ds, -- количество уникальных пациентов в нозологии
       tab.qty_grp_code,                                                  -- количество уникальных пациентов в группе и нозологии
       qty_grp_code / sum(tab.qty_grp_code) over (partition by region_cd, ds) as pr_grp_code -- доля пациентов в клинической группе от нозологии
  from (
        select region_cd,
               ds,
               grp_code,
               count(distinct master_person_id) as qty_grp_code
          from (
                select distinct region_cd,
                       first_value (ds) over (partition by master_person_id order by out_dt_max desc) as ds,
                       master_person_id,
                       first_value (grp_code) over (partition by master_person_id order by out_dt_max desc) as grp_code
                  from piton_ppls_df
                 -- where (is_valid = true) -- соответствие КР отключим
               ) as rez
         group by region_cd,
                  ds,
                  grp_code
        ) as tab
;


analyze piton_ppls_statistic_grp_code_df;
