/*
   Этап 1 (продолжение) - Питон расчет прогноза - сбор статистики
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
      версия: 1 - 28.11.2023 - Богословский О. - рефакторинг для DAG
      версия: 2 - 20.12.2023 - Борисенко Ю. - KMP-2310 - строки где есть is_valid
      версия: 3 - 07.02.2024 - Борисенко Ю. - KMP-2652 -заменить npolis на master_person_id
      версия: 4 - 26.06.2024 - Борисенко Ю. - KMP-3739 - Изменить шаги потока fd_plp_oms
*/

set search_path to dma_lek;

truncate table piton_ppls_statistic_hosp_ds_df; -- данные накапливаются?

truncate table piton_ppls_statistic_ds_df;
truncate table piton_stat_death_df;


/*
   Шаг 1 (шаг 9). Статистика рваности данных (даты) по региону и группе для начала рассадки новичков и для понимания рваности данных
   применяется константа дата окончания исследуемого периода '2024-12-31'::date
*/

insert into piton_ppls_statistic_ds_df
(
   region_cd,
   ds,
   min_out_dt,
   max_out_dt,
   interval_month_old,
   interval_month_future,
   qty_patient
)
select region_cd,
       ds,
       min(out_dt_max) as min_out_dt,
       max(out_dt_max) as max_out_dt,
       extract(year from age(max(out_dt_max), min(out_dt_max))) * 12 +
               extract(month from age(max(out_dt_max), min(out_dt_max))) as interval_month_old,
       extract(year from age('2024-12-31'::date, max(out_dt_max))) * 12 +
               extract(month from age('2024-12-31'::date, max(out_dt_max))) as interval_month_future,
       count(distinct master_person_id) as qty_patient
  from piton_ppls_df
 group by region_cd,
          ds
;


analyze piton_ppls_statistic_ds_df;




-- Шаг 2 (шаг 10). Статистика стационара по региону и группе
insert into piton_ppls_statistic_hosp_ds_df
(
   region_cd,
   ds,
   grp_code,
   cycle_sh,
   qty_all,
   qty_full_hosp,
   qty_day_hosp,
   pr_full_hospital,
   pr_day_hospital
)
select region_cd,
       ds,
       grp_code,
       cycle_sh,
       count(cycle_sh) as qty_all,
       count(cycle_sh) filter (where Usl_ok_cd = 1) as qty_full_hosp,
       count(cycle_sh) filter (where Usl_ok_cd = 2) as qty_day_hosp,
       (count(cycle_sh) filter (where Usl_ok_cd = 1))::numeric(17, 4) / (count(cycle_sh))::numeric(17, 4) as pr_full_hospital,
       (count(cycle_sh) filter (where Usl_ok_cd = 2))::numeric(17, 4) / (count(cycle_sh))::numeric(17, 4) as pr_day_hospital
  from piton_ppls_df
 where is_valid = true
 group by region_cd,
          ds,
          grp_code,
          cycle_sh
;


analyze piton_ppls_statistic_hosp_ds_df;



insert into piton_stat_death_df
(
   region_cd,
   ds,
   grp_code,
   cycle_sh,
   qty_patient,
   qty_patient_death,
   q_patient_death,
   qty_cycle_sh_death,
   avg_cycle_sh_death
)
select t.region_cd,
       t.ds,
       t.grp_code,
       t.cycle_sh,
       t.qty_patient,
       t.qty_patient_death,
       t.q_patient_death,
       t.qty_cycle_sh_death,
       t.avg_cycle_sh_death
  from (
        select trd.region_cd,
               trd.ds,
               trd.grp_code,
               trd.cycle_sh,
               count(distinct trd.master_person_id) as qty_patient,                                         -- количество пациентов
               count(distinct trd.master_person_id) filter (where pd.death_flg = 'Y') as qty_patient_death, -- количество умерших пациентов
               case
                  when count(distinct trd.master_person_id) filter (where pd.death_flg = 'Y') = 0 then 0
                  else ((count(distinct trd.master_person_id) filter (where pd.death_flg = 'Y'))::numeric(17, 4)/count(distinct trd.master_person_id)::numeric(17, 4))
               end as q_patient_death,                                                                      -- доля умерших
               count(trd.cycle_sh) filter (where pd.death_flg = 'Y') as qty_cycle_sh_death,                 -- количество применения схем умерших пациентов
               case
                  when count(distinct trd.master_person_id) filter (where pd.death_flg = 'Y') < 1 then 0
                  else ceil((count(trd.cycle_sh) filter (where pd.death_flg = 'Y'))::numeric(17, 4)/(count(distinct trd.master_person_id)filter (where pd.death_flg = 'Y'))::numeric(17, 4))
               end as avg_cycle_sh_death                                                                    -- среднее кол-во применений схем у умерших пациентов
          from piton_ppls_df as trd
               left join (select distinct 'Y' as death_flg,
                                 region_cd,
                                 ds,
                                 grp_code,
                                 master_person_id
                            from piton_ppls_df as df
                           where df.death_dt is not null
                             and (df.death_dt - df.in_dt) < 30          -- в статистику, если умер в течение 30 дней
                         ) as pd on (trd.region_cd = pd.region_cd
                                 and trd.ds = pd.ds
                                 and trd.grp_code = pd.grp_code
                                 and trd.master_person_id = pd.master_person_id)
         where trd.is_valid = true                                      -- для статистики пациентов считаем только умерших при лечении по КР
         group by trd.region_cd,
                  trd.ds,
                  trd.grp_code,
                  trd.cycle_sh
       ) as t
 where t.qty_patient_death > 0;


analyze piton_stat_death_df;
