/*
   Витрина для Полиматики - анализ лекарственной терапии
   Версия: 1
   Дата: 26.03.2024.
   Автор: Борисенко Ю.
   Изменения:
      версия: 2.0 - 04.04.2024 - Богословский О. - адаптация для работы в составе DAG
      версия: 3.0 - 30.05.2024 - Борисенко Ю. - KMP-3182 PLP_inv_ppls_karta_dm.sql Доработка витрины w_inv_ppls_karta_dm
      версия: 4.0 - 24.06.2024 - Борисенко Ю. - KMP-3695 "Ошибка в витрине w_inv_ppls_karta_dm"
      версия: 5.0 - 15.07.2024 - Борисенко Ю. - KMP-3960 - Изменить шаг PLP_inv_ppls_karta_dm.sql в отношении определения региона
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;

truncate table w_inv_ppls_karta_dm;

insert into w_inv_ppls_karta_dm
(
   y,
   region_cd,
   region_name,
   nosology_code,
   nosology_name,
   nosology,
   name_kpi,
   tip_kpi,
   sum_m,
   qty_sl_msf,
   qty_patient_msf,
   cost_lek_msf,
   cost_mean,
   kratnost,
   cost_mean_ksg
)
with mcr as
(  -- w_inv_mcare_f
   select dt.year_id as y,
          lpu_reg.region_cd::smallint as region_cd,
          lpu_reg.region_name,
          mkb.nosology_rubric_cd as nosology_code,
          mkb.nosology_short_name as nosology_name,
          mkb.nosology_rubric_cd||'-'|| mkb.nosology_short_name as nosology,
          sum(mcr.sum_m) as sum_m
     from w_inv_mcare_f as mcr
          join w_day_d as dt on mcr.dt_id = dt.dt_id
          -- KMP-3695 "Ошибка в витрине w_inv_ppls_karta_dm" - Определяем регион ЛПУ на текущую дату
          join (select distinct region_cd,
                       region_name
                  from w_lpu_d
                 where active_flg = 'Y'
               ) as lpu_reg on (mcr.lpu_region_cd = lpu_reg.region_cd)                 -- KMP-3960
          join w_nsi_mkb10_d as mkb on (left(mcr.mkb10_cd, 3) = mkb.nosology_rubric_cd
                                    and mcr.day_dt between mkb.start_dt and mkb.end_dt
                                    and mkb.nosology_rubric_cd = mkb.cd
                                    and mkb.nosology_rubric_cd in ('C16','C18','C19','C34','C50','C61'))
    where mcr.n013_cd = 2
      and mcr.v006_cd in ('1', '2')       -- дневной и круглосуточный стационар
      and mcr.n018_cd in ('0', '1', '2')  -- Лечение при рецидиве, Лечение при прогрессировании, Первичное лечение
      and mcr.ksg_ver > 2000
      and (mcr.oplata_cd = 1
       or mcr.sump > 0.0)
      and (mkb.nosology_rubric_cd like 'C16%'
       or mkb.nosology_rubric_cd like 'C18%'
       or mkb.nosology_rubric_cd like 'C19%'
       or mkb.nosology_rubric_cd like 'C34%'
       or mkb.nosology_rubric_cd like 'C50%'
       or mkb.nosology_rubric_cd like 'C61%')
      and mcr.ksg_cd like any ('{st19%, ds19%, -1}')
      and mcr.master_person_id > 0
      and exists (select 1
                    from w_inv_mcf_f as f
                   where f.sl_id = mcr.sl_id)
   group by dt.year_id,
            lpu_reg.region_cd::smallint,
            lpu_reg.region_name,
            mkb.nosology_rubric_cd,
            mkb.nosology_short_name,
            mkb.nosology_rubric_cd||'-'|| mkb.nosology_short_name
),
msf as
(  -- w_inv_mcf_f
   select dt.year_id as y,
          lpu_reg.region_cd::smallint as region_cd,
          lpu_reg.region_name,
          mcf.nosology_rubric_cd as nosology_code,
          mcf.nosology_rubric_name as nosology_name,
          mcf.nosology_rubric_cd||'-'|| mcf.nosology_rubric_name as nosology,
          coalesce(count(distinct mcf.sl_id), 0)::numeric(17, 4) as qty_sl_msf,
          coalesce(count(distinct mcf.forecast_master_person_id), 0)::numeric(17, 4) as qty_patient_msf,
          coalesce(sum(mcf.cost_mnn_dose), 0)::numeric(17, 4) as cost_lek_msf
     from (
           select dt_id,
                  nosology_rubric_cd,
                  nosology_rubric_name,
                  lpu_region_cd,
                  sl_id,
                  forecast_master_person_id,
                  cost_mnn_dose
             from w_inv_mcf_f
            where n013_cd = 2
              and day_dt is not null
              and nosology_rubric_cd in ('C16','C18','C19','C34','C50','C61')
            union all
           select dt_id,
                  nosology_rubric_cd,
                  nosology_rubric_name,
                  lpu_region_cd,
                  sl_id,
                  forecast_master_person_id,
                  cost_mnn_dose
             from w_inv_mcf_predict_f
            where n013_cd = 2
              and day_dt is not null
              and nosology_rubric_cd in ('C16','C18','C19','C34','C50','C61')
          ) as mcf
          join w_day_d as dt on (mcf.dt_id = dt.dt_id)
          -- KMP-3695 "Ошибка в витрине w_inv_ppls_karta_dm" - Определяем регион ЛПУ на текущую дату
          join (select distinct region_cd,
                       region_name
                  from w_lpu_d
                 where active_flg = 'Y'
               ) as lpu_reg on (mcf.lpu_region_cd = lpu_reg.region_cd::bigint)      -- KMP-3960
    group by dt.year_id,
             lpu_reg.region_cd::smallint,
             lpu_reg.region_name,
             mcf.nosology_rubric_cd,
             mcf.nosology_rubric_name,
             mcf.nosology_rubric_cd||'-'|| mcf.nosology_rubric_name
)
--- Основной запрос
select coalesce(mcr.y, msf.y) as y,                                     -- год случая
       coalesce(mcr.region_cd, msf.region_cd) as region_cd,             -- Код региона СМО МО ЛПУ?
       coalesce(mcr.region_name, msf.region_name) as region_name,       -- Наименование региона
       coalesce(mcr.nosology_code, msf.nosology_code) as nosology_code, -- Наименование нозологии
       coalesce(mcr.nosology_name, msf.nosology_name) as nosology_name, -- Описание нозологии
       coalesce(mcr.nosology, msf.nosology) as nosology,
       'Средняя стоимость лекарственной терапии на одного пациента' as name_kpi, -- Наименование показателя
       1 as tip_kpi,                                                             -- Код показателя
       --
       coalesce(mcr.sum_m, 0) as sum_m,
       coalesce(msf.qty_sl_msf, 0) as qty_sl_msf,
       coalesce(msf.qty_patient_msf, 0) as qty_patient_msf,
       coalesce(msf.cost_lek_msf, 0) as cost_lek_msf,
       --
       (msf.cost_lek_msf)/nullif(msf.qty_patient_msf, 0)::numeric(17, 4) as cost_mean,   -- Средняя стоимость лекарственной терапии на одного пациента
       (msf.qty_sl_msf)/nullif(msf.qty_patient_msf, 0)::numeric(17, 4) as kratnost,      -- Кратность курсов лекарственной терапии на одного пациента
       mcr.sum_m/nullif(msf.qty_patient_msf, 0)::numeric(17, 4) as cost_mean_ksg         -- Средняя стоимость лечения пациента по КСГ
  from mcr
       full join msf on (mcr.y = msf.y
                     and mcr.region_cd = msf.region_cd
                     and mcr.region_name = msf.region_name
                     and mcr.nosology_code = msf.nosology_code
                     and mcr.nosology_name = msf.nosology_name
                     and mcr.nosology = msf.nosology)
 union all
select coalesce(mcr.y, msf.y) as y,
       coalesce(mcr.region_cd, msf.region_cd) as region_cd,
       coalesce(mcr.region_name, msf.region_name) as region_name,
       '0' as nosology_code,
       'Все нозологии' as nosology_name,
       'Все нозологии' as nosology,
       'Средняя стоимость лекарственной терапии на одного пациента' as name_kpi,
       1 as tip_kpi,
       --
       coalesce(sum(mcr.sum_m), 0) as sum_m,
       coalesce(sum(msf.qty_sl_msf), 0) as qty_sl_msf,
       coalesce(sum(msf.qty_patient_msf), 0) as qty_patient_msf,
       coalesce(sum(msf.cost_lek_msf), 0) as cost_lek_msf,
       --
       sum(msf.cost_lek_msf)/nullif(sum(msf.qty_patient_msf), 0)::numeric(17, 4) as cost_mean,
       sum(msf.qty_sl_msf)/nullif(sum(msf.qty_patient_msf), 0)::numeric(17, 4) as kratnost,
       sum(mcr.sum_m)/nullif(sum(msf.qty_patient_msf), 0)::numeric(17, 4) as cost_mean_ksg
  from mcr
       full join msf on (mcr.y = msf.y
                     and mcr.region_cd = msf.region_cd
                     and mcr.region_name = msf.region_name
                     and mcr.nosology_code = msf.nosology_code
                     and mcr.nosology_name = msf.nosology_name
                     and mcr.nosology = msf.nosology)
  group by coalesce(mcr.y, msf.y),
           coalesce(mcr.region_cd, msf.region_cd),
           coalesce(mcr.region_name, msf.region_name)
;


analyze w_inv_ppls_karta_dm;
