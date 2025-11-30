/*
   Витрина w_inv_mcf_mcare_dm в схеме dma_oms - Прогноз потребления ЛС и оказание медецинской помощи
   Версия: 1
   Дата: 05.11.2023
   Автор: Борисенко Ю.
   Изменения:
      версия:  2.0 - 08.12.2023 - Богословский О. - рефакторинг для работы в DAG
      версия:  3.0 - 18.12.2023 - Борисенко Ю. - изменения по требованиям
      версия:  4.0 - 09.01.2024 - Борисенко Ю. - изменения по требованиям KMP-2414
      версия:  5.0 - 17.01.2024 - Борисенко Ю. - изменения по требованиям KMP-2486
      версия:  6.0 - 30.01.2024 - Богословский О. - корректировка нозологий KMP-2601
      версия:  7.0 - 01.03.2024 - Богословский О. - удалено ограничение регионов KMP-2775
      версия:  8.0 - 15.03.2024 - Борисенко Ю. - KMP-2806 - Ограничить витрины _dm на значения регионов равных "-1" WHERE lpu_reg.region_cd != -1
      версия:  9.0 - 23.04.2024 - Борисенко Ю. - KMP-3158 - Пропали периоды в w_inv_mcf_mcare_dm
      версия: 10.0 - 23.04.2024 - Борисенко Ю. - KMP-3233 - Удаление заполнения полей и проверка исторических периодов
      версия: 11.0 - 07.05.2024 - Богословский О. - переименовано поле period -> period_ym
      версия: 12.0 - 23.05.2024 - Борисенко Ю. - KMP-3292 - Заполнение поля terapiya в витрине dma_oms.w_inv_mcf_mcare_dm при работе дага FD_MS
      версия: 14.0 - 18.06.2024 - Мокшанова Е. - KMP-3618 - Корректировка заполнения витрины w_inv_mcf_mcare_dm в fd_ms_oms
      версия: 15.0 - 11.07.2024 - Земсков С. - KMP-3884 - Изменение принципа определения региона в витринах ППЛП
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;

truncate table w_inv_mcf_mcare_dm;

insert into w_inv_mcf_mcare_dm
(
   day_dt_forecast,
   period_ym,
   smo_region_cd,
   smo_region_name,
   nosology_rubric,
   nosology_name,
   terapiya,
   qty_mcare_sl,
   qty_mcf_sl,
   qty_mcare_sl_lpt,
   sum_mcare_sum_m_lpt,
   avg_mcare_cost_sl_lpt,
   qty_patient_current
)
with mcf as
(
   select mx.dt as max_dt,
          mcf.period,                                       -- KMP-3233 23.04.2024
          mcf.lpu_region_cd as smo_region_cd,
          lpu.region_name as smo_region_name,
          mcf.nosology_rubric_cd as nosology_code,
          mcf.nosology_rubric_name as nosology_name,
          coalesce(n013.name, 'нет') as terapiya,
          count(distinct mcf.sl_id) as qty_sl               --  KMP-3292
     from (
           select dt_id,
                  period,
                  sl_id,
                  lpu_region_cd,
                  nosology_rubric_cd,
                  nosology_rubric_name,
                  n020_w_id,
                  n013_w_id
             from w_inv_mcf_f
            union
           select dt_id,
                  period,
                  sl_id,
                  lpu_region_cd,
                  nosology_rubric_cd,
                  nosology_rubric_name,
                  n020_w_id,
                  n013_w_id
             from w_inv_mcf_predict_f
          ) as mcf
          join w_day_d as dt on (dt.dt_id = mcf.dt_id)
          join w_nsi_n020_d as n020 on (n020.w_id = mcf.n020_w_id
                                    and dt.day_dt between n020.start_dt and n020.end_dt)
          join (select distinct region_cd::bigint as region_cd,
                       region_name
                  from w_lpu_d
                 where active_flg = 'Y'
               ) as lpu on (mcf.lpu_region_cd = lpu.region_cd)                -- KMP-3884
          left join w_nsi_n013_d as n013 on (n013.w_id = mcf.n013_w_id)       -- KMP-3233 23.04.2024
          left join (select max(forecast_day_dt) as dt
                       from w_inv_mcf_f
                    ) as mx on true
    group by mx.dt,
             mcf.period,
             mcf.lpu_region_cd,
             lpu.region_name,
             mcf.nosology_rubric_cd,
             mcf.nosology_rubric_name,
             coalesce(n013.name, 'нет')
),
mcare_sl as
(
   select mx.dt as max_dt,
          mcr.period,                                                         -- KMP-3233 23.04.2024
          case
             when coalesce(lpu.region_cd, '0') = '' then '-1'
             else coalesce(lpu.region_cd, '0')
          end::integer as smo_region_cd,
          lpu.region_name as smo_region_name,
          mkb.nosology_rubric_cd as nosology_code,
          mkb.nosology_short_name as nosology_name,
          coalesce(n013.name, 'нет') as terapiya,
          count(mcr.sl_id) as qty_sl
     from w_inv_mcare_f as mcr
          join w_day_d as dt on (mcr.dt_id = dt.dt_id)
          join w_nsi_mkb10_d as mkb on (mcr.mkb10_id = mkb.id
                                    and dt.day_dt between mkb.start_dt and mkb.end_dt
                                    and mkb.nosology_rubric_cd in ('C16', 'C18', 'C19', 'C34', 'C50', 'C61'))
          join w_lpu_d as lpu on (mcr.lpu_id = lpu.lpu_id
                              and dt.day_dt between lpu.start_dt and lpu.end_dt)
          left join w_nsi_n013_d as n013 on (mcr.n013_w_id = n013.w_id
                                         and dt.day_dt between n013.start_dt and n013.end_dt)   -- KMP-3233 23.04.2024
          left join (select max(forecast_day_dt) as dt
                       from w_inv_mcf_f
                    ) as mx on true
    where (mcr.oplata_cd = any('{1}')
       or mcr.sump > 0.01::numeric)
      and mcr.v006_cd in (1, 2)           -- KMP-3292
      and mcr.master_person_id > 0        -- KMP-3618
    group by mx.dt,
             mcr.period,
             case
                when coalesce(lpu.region_cd, '0') = '' then '-1'
                else coalesce(lpu.region_cd, '0')
             end::integer,
             lpu.region_name,
             mkb.nosology_rubric_cd,
             mkb.nosology_short_name,
             coalesce(n013.name, 'нет')
),
point_view as
(
   select mcf.lpu_region_cd,
          mcf.nosology_rubric_cd as nosology_rubric,
          coalesce((date_trunc('month', (max(mcf.day_dt) filter (where mcf.sl_id > 0))) + interval '1 month')::date,
                   date_trunc('month', (min(mcf.day_dt) filter (where mcf.sl_id < 0)))::date
                  ) as point_dt
     from (select day_dt,
                  sl_id,
                  sl_dt,
                  lpu_region_cd,
                  nosology_rubric_cd
             from w_inv_mcf_f
            union
           -- после выполнения KMP-2417 удалить нижний select
           select day_dt,
                  sl_id,
                  sl_dt,
                  lpu_region_cd,
                  nosology_rubric_cd
             from w_inv_mcf_predict_f
          ) as mcf
          join w_nsi_mkb10_d as mkb on (mcf.nosology_rubric_cd = mkb.nosology_rubric_cd
                                    and mcf.sl_dt between mkb.start_dt and mkb.end_dt
                                    and mkb.nosology_rubric_cd = mkb.cd
                                    and mkb.nosology_rubric_cd in ('C16', 'C18', 'C19', 'C34', 'C50', 'C61'))
    group by mcf.lpu_region_cd,
             mcf.nosology_rubric_cd
)
-- основной запрос
select t.max_dt as day_dt_forecast,
       left(replace(t.period, '-', ''), 6) as period_ym,
       t.smo_region_cd,
       t.smo_region_name,
       t.nosology_rubric,
       t.nosology_name,
       t.terapiya,
       case
          when t.period >= date_trunc('month', pv.point_dt)::varchar(10) then coalesce(t.qty_mcf_sl, 0)
          else coalesce(t.qty_mcare_sl, 0)
       end as qty_mcare_sl,                                                      -- Количество случаев всего
       coalesce(t.qty_mcf_sl, 0) as qty_mcf_sl,                                  -- Количество случаев с использованием ЛС
       0 as qty_mcare_sl_lpt,          -- Количество случаев, накопительно - только Лекарственная противоопухолевая терапия
       0 as sum_mcare_sum_m_lpt,       -- Стоимость случаев лечения пациента, накопительно - только Лекарственная противоопухолевая терапия
       0 as avg_mcare_cost_sl_lpt,     -- Средняя стоимость случая лечения пациента, накопительно. - только Лекарственная противоопухолевая терапия
       0 qty_patient_current           -- Количество пациентов
  from (
        select coalesce(mcare_sl.max_dt, mcf.max_dt) as max_dt,
               coalesce(mcare_sl.period, mcf.period) as period,
               coalesce(mcare_sl.smo_region_cd, mcf.smo_region_cd) as smo_region_cd,
               coalesce(mcare_sl.smo_region_name, mcf.smo_region_name) as smo_region_name,
               coalesce(mcare_sl.nosology_code, mcf.nosology_code) as nosology_rubric,
               coalesce(mcare_sl.nosology_name, mcf.nosology_name) as nosology_name,
               coalesce(mcare_sl.terapiya, mcf.terapiya) as terapiya,
               coalesce(mcare_sl.qty_sl, 0) as qty_mcare_sl,                  -- Количество случаев
               coalesce(mcf.qty_sl, 0) as qty_mcf_sl                          -- Количество случаев
          from mcare_sl
               full outer join mcf on (mcare_sl.max_dt = mcf.max_dt
                                   and mcare_sl.period = mcf.period
                                   and mcare_sl.smo_region_cd = mcf.smo_region_cd
                                   and mcare_sl.nosology_code = mcf.nosology_code
                                   and mcare_sl.terapiya = mcf.terapiya)
       ) as t
       left join point_view as pv on (t.smo_region_cd = pv.lpu_region_cd
                                  and t.nosology_rubric = pv.nosology_rubric)
 where coalesce(t.smo_region_cd, -1) not in (-1, -99)                         -- KMP-3292 не определенные и федеральные убираем
 order by smo_region_cd,
          nosology_rubric,
          period
;


analyze w_inv_mcf_mcare_dm;
