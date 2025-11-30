/*
   Витрина Прогноз потребления ЛС
   Версия: 2
   Дата: 07.12.2023
   Автор: Богословский О.
   Изменение:
      Версия: 3.0 - 18.12.2023 - Борисенко Ю. - изменения по требованиям
      Версия: 4.0 - 28.12.2023 - Борисенко Ю. - изменения по требованиям KMP-2418. Добавлено поле point_dt
                    Новая логика расчета. Изменение определения smo_region_cd и smo_region_name
      Версия: 5.0 - 29.12.2023 - Борисенко Ю. - Временное решение. После выполнения KMP-2417 удалить max_view, перейти на point_view
      Версия: 6.0 - 17.01.2024 - Борисенко Ю. - реализация по задаче KMP-2455 и KMP-2486
      Версия: 7.0 - 01.03.2024 - Богословский О. - удалено ограничение регионов KMP-2775
      Версия: 8.0 - 15.03.2024 - Борисенко Ю. - реализация по задаче KMP-2806 Ограничить витрины _dm на значения регионов равных "-1" WHERE lpu_reg.region_cd != -1
      версия: 9.0 - 11.07.2024 - Земсков С. - KMP-3884 - Изменение принципа определения региона в витринах ППЛП
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;

--- Пока - полный пересчет
truncate table w_inv_mcf_dm;

insert into w_inv_mcf_dm
(
   day_dt_forecast,
   period,
   smo_region_cd,
   smo_region_name,
   lpu_cd,
   lpu_short_name,
   nosology_code,
   nosology_name,
   sh_prim,
   sh_name,
   terapiya,
   mnn_name,
   mnn_type,
   mnf_country_name,
   lf_norm_name,
   dosage_norm,
   cost_mnn,
   upakovki_mnn,
   values_mg,
   qty_patient,
   qty_patient_continue,
   qty_patient_first,
   qty_patient_predict,
   qty_patient_continue_predict,
   qty_patient_first_predict,
   avg_cost_mnn,
   avg_sl_person,
   avg_qty_mg_mnn_sl,
   cost_mnn_bf_separator,
   values_mg_bf_separator,
   qty_zsl,
   qty_sh_all,
   qty_sh_y,
   qty_sh_n,
   qty_mgi_all,
   qty_mgi_y,
   qty_mgi_n,
   qty_predict,
   qty_predict_min,
   qty_predict_max,
   cost_predict,
   cost_predict_min,
   cost_predict_max,
   point_dt
)
select t.day_dt_forecast,
       t.period_ym as period,
       t.smo_region_cd,
       t.smo_region_name,
       t.lpu_cd::bigint as lpu_cd,
       t.lpu_short_name,
       t.nosology_rubric as nosology_code,
       t.nosology_short_name,
       t.sh_prim,
       t.sh_name,
       t.terapiya,
       t.mnn_name,
       t.mnn_type,
       t.mnf_country_name,
       t.lek_form_norm_name as lf_norm_name,
       t.dosage_norm,
       sum(t.cost_mnn_dose) as cost_mnn,                                -- Стоимость медпрепарата
       sum(t.qty_upakovki) as upakovki_mnn,                             -- Количество потребительских единиц
       sum(t.qty_mg_mnn) as values_mg,                                  -- Количество медпрепарата, в мг
       sum(t.forecast_master_person_id) as qty_patsient,   -- Количество пациентов, которым был назначен лекарственный препарат
       sum(t.forecast_master_person_id) - sum(t.qty_patient_first_y) as qty_patient_continue, -- Количество пациентов, продолжающих ПЛТ
       sum(t.qty_patient_first_y) as qty_patient_first,
       sum(t.forecast_master_person_predict_id) as qty_patsient_predict, -- Количество пациентов, которым был назначен лекарственный препарат
       sum(t.forecast_master_person_predict_id) - sum(t.qty_patient_first_predict_y) as qty_patient_continue_predict, -- Количество пациентов, продолжающих ПЛТ
       sum(t.qty_patient_first_predict_y) as qty_patient_first_predict,
       avg(t.avg_cost_mnn_person) as avg_cost_mnn, -- Средняя  стоимость случая лечения пациента, накопительно
       avg(t.qty_sl) as avg_sl_person,             -- Среднее количество случаев лечения пациента (кратность применения схем), накопительно.
       sum(t.qty_mg_mnn)/sum(t.qty_sl) as avg_qty_mg_mnn_sl,    -- Средняя курсовая доза препарата, в случаях лечения онко заболеваний, накопительно.
       sum(t.cost_mnn_dose_separator) as cost_mnn_bf_separator, -- Стоимость медпрепарата (факт)
       sum(t.qty_mg_mnn_separator) as values_mg_bf_separator,   -- Количество медпрепарата, в мг (факт)
       sum(t.qty_sl_separator) as qty_zsl,
       sum(t.qty_sl) as qty_sh_all,              -- Количество случаев за всю историю по дату перехода
       sum(t.qty_sl_sheme_y) as qty_sh_y,          -- Количество случаев где примененная схема соответствует рекомендациям
       sum(t.qty_sl) - sum(t.qty_sl_sheme_y) as qty_sh_n,   -- Количество случаев где примененная схема не соответствует рекомендациям
       sum(t.qty_sl_mgi) as qty_mgi_all,           --Количество случаев где должно быть назначено МГИ
       sum(t.qty_sl_mgi_y) as qty_mgi_y,           --Количество случаев где проведено МГИ
       sum(t.qty_sl_mgi) - sum(t.qty_sl_mgi_y) as qty_mgi_n,
       -- 5 раздел
       sum(t.qty_mg_mnn_predict)::numeric as qty_predict,   -- Количество медпрепарата, в мг
       sum(t.qty_mg_mnn_predict)::numeric * 0.9::numeric as qty_predict_min,
       sum(t.qty_mg_mnn_predict)::numeric * 1.2::numeric as qty_predict_max,
       sum(t.sum_cost_mnn_person_predict)::numeric as cost_predict, -- Средняя  стоимость случая лечения пациента, накопительно
       sum(t.sum_cost_mnn_person_predict)::numeric * 0.9::numeric as cost_predict_min,
       sum(t.sum_cost_mnn_person_predict)::numeric * 1.2::numeric as cost_predict_max,
       -- 6 раздел
       max(t.point_dt) as point_dt
  from (
        with max_view as
        (--после выполнения KMP-2417 удалить max_view и перейти на point_view
            select max(forecast_day_dt)::date as dt
              from w_inv_mcf_f
        ),
        point_view as
        (
         select mcf.lpu_region_cd,
                mcf.nosology_rubric_cd as nosology_rubric,
                max(mcf.forecast_day_dt)::date as dt,
                coalesce (
                          (date_trunc('month',(max(mcf.day_dt)filter (where mcf.sl_id > 0))) + interval '1 month')::date,
                           date_trunc('month',(min(mcf.day_dt)filter (where mcf.sl_id < 0)))::date
                         ) as point_dt
            from (
                  select * from w_inv_mcf_f
                   union all
                   -- после выполнения KMP-2417 удалить нижний select. На момент написания отсутствует часть случаев в mcare, а значит и в w_inv_mcf_f
                  select * from w_inv_mcf_predict_f
                 ) as mcf
                 join w_nsi_mkb10_d as mkb on (mcf.nosology_rubric_cd = mkb.nosology_rubric_cd
                                           and mcf.sl_dt between mkb.start_dt and mkb.end_dt
                                           and mkb.nosology_rubric_cd = mkb.cd
                                           and mkb.nosology_rubric_cd in ('C16', 'C18', 'C19', 'C34', 'C50', 'C61'))
            group by mcf.lpu_region_cd,
                     mcf.nosology_rubric_cd
        )
        -- основной запрос
        select mx.dt as day_dt_forecast,
               dt.month_id as period_ym,
               lpu_reg.region_cd as smo_region_cd,
               lpu_reg.region_name as smo_region_name,
               lpu.lpu_cd,
               lpu.lpu_short_name,
               mcf.nosology_rubric_cd as nosology_rubric,
               mkb.nosology_short_name,
               coalesce (mcf.v024_cd, v024.business_key) as sh_prim,
               v024.name as sh_name,
               n013.name as terapiya,
               n020.name as mnn_name,
               n020.therapy_type_name as mnn_type,
               mcf.mnf_country_name,
               mcf.lek_form_norm_name,
               mcf.qty_active_substance::varchar || ' ' || mcf.volime_active_substance as dosage_norm,
               count(distinct forecast_master_person_id) filter (where mcf.day_dt < pv.point_dt) as forecast_master_person_id,
               count(distinct forecast_master_person_id) filter (where mcf.day_dt >= pv.point_dt) as forecast_master_person_predict_id, --!!
               sum(cost_mnn_dose) as cost_mnn_dose,
               sum(mcf.qty_pack_mnn) as qty_upakovki,
               sum(mcf.qty_mg_mnn) as qty_mg_mnn,
               count(distinct forecast_master_person_id) filter (where first_plt_flg = 'Y' and mcf.day_dt < pv.point_dt) as qty_patient_first_y,
               count(distinct forecast_master_person_id) filter (where first_plt_flg = 'Y' and mcf.day_dt >= pv.point_dt) as qty_patient_first_predict_y, --!!
               sum(cost_mnn_dose)/count(distinct mcf.sl_id) as avg_cost_mnn_person,
               count(distinct mcf.sl_id) as qty_sl,
               sum(cost_mnn_dose) filter (where mcf.day_dt < pv.point_dt) as cost_mnn_dose_separator,
               sum(mcf.qty_mg_mnn) filter (where mcf.day_dt < pv.point_dt) as qty_mg_mnn_separator,
               count(distinct mcf.sl_id) filter (where mcf.day_dt < pv.point_dt) as qty_sl_separator,
               count(distinct mcf.sl_id) filter (where mcf.sheme_flg = 'Y') as qty_sl_sheme_y,
               Count(distinct mcf.sl_id) filter (where mcf.qty_mgi_norm > 0) as qty_sl_mgi,
               count(distinct mcf.sl_id) filter (where mcf.qty_mgi_norm > 0 and mcf.qty_mgi >= mcf.qty_mgi_norm) as qty_sl_mgi_y,
               sum(mcf.qty_mg_mnn) filter (where mcf.day_dt >= pv.point_dt) as qty_mg_mnn_predict,
               sum(cost_mnn_dose) filter (where mcf.day_dt >= pv.point_dt) as sum_cost_mnn_person_predict,
               coalesce (max(pv.point_dt), mx.dt-1) as point_dt -- При неопределении даты для группировки установить дату: "Дата начала прогнозируемого периода"
          from (
                select * from w_inv_mcf_f
                 union all
                select * from w_inv_mcf_predict_f
               ) as mcf
               join w_day_d as dt on (mcf.dt_id = dt.dt_id)
               join w_nsi_n020_d as n020 on (mcf.n020_w_id = n020.w_id
                                         and dt.day_dt between n020.start_dt and n020.end_dt)
               join w_nsi_mkb10_d as mkb on (mcf.nosology_rubric_cd = mkb.nosology_rubric_cd
                                         and mcf.sl_dt between mkb.start_dt and mkb.end_dt
                                         and mkb.nosology_rubric_cd = mkb.cd
                                         and mkb.nosology_rubric_cd in ('C16', 'C18', 'C19', 'C34', 'C50', 'C61'))
               left join w_lpu_d as lpu on (mcf.lpu_id = lpu.lpu_id
                                        and mcf.day_dt between lpu.start_dt and lpu.end_dt)
               join (select distinct region_cd::bigint as region_cd,
                            region_name
                       from w_lpu_d
                      where active_flg = 'Y'
                    ) as lpu_reg on (mcf.lpu_region_cd = lpu_reg.region_cd)         -- KMP-3884
               left join w_nsi_n013_d as n013 on (mcf.n013_w_id = n013.w_id
                                              and dt.day_dt between n013.start_dt and n013.end_dt)
               join w_nsi_v024_d as v024 on (mcf.v024_w_id = v024.w_id)
               left join max_view as mx on true
               left join point_view as pv on (mcf.lpu_region_cd = pv.lpu_region_cd
                                          and mcf.nosology_rubric_cd = pv.nosology_rubric)
         group by mx.dt,
                  dt.month_id,
                  lpu_reg.region_cd,
                  lpu_reg.region_name,
                  lpu.lpu_cd,
                  lpu.lpu_short_name,
                  mcf.nosology_rubric_cd,
                  mkb.nosology_short_name,
                  coalesce (mcf.v024_cd, v024.business_key),
                  v024.name,
                  n013.name,
                  n020.name,
                  n020.therapy_type_name,
                  mcf.mnf_country_name,
                  mcf.lek_form_norm_name,
                  mcf.qty_active_substance::varchar || ' ' || mcf.volime_active_substance,
                  mcf.forecast_master_person_id
       ) as t
 where t.smo_region_cd != -1
 group by t.day_dt_forecast,
          t.period_ym,
          t.smo_region_cd,
          t.smo_region_name,
          t.lpu_cd,
          t.lpu_short_name,
          t.nosology_rubric,
          t.nosology_short_name,
          t.sh_prim,
          t.sh_name,
          t.terapiya,
          t.mnn_name,
          t.mnn_type,
          t.mnf_country_name,
          t.lek_form_norm_name,
          t.dosage_norm
;


analyze w_inv_mcf_dm;
