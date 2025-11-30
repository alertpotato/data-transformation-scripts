/*
   Наполнение таблицы w_inv_mcf_top5_dm - Витрина - Прогноз потребления ЛС, ТОП-5
   Версия: 1
   Дата: 22.05.2024
   Автор: Борисенко Ю.
   Изменение:
      версия: 2.0 - 28.05.2024 - Богословский О. - адаптация для работы в потоке
      версия: 3.0 - 10.06.2024 - Земсков С. - KMP-3554 - Изменить витрину dma_oms.w_inv_mcf_top5_dm
      версия: 4.0 - 11.07.2024 - Земсков С. - KMP-3884 - Изменение принципа определения региона в витринах ППЛП
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;

--- Пока - полный пересчет
truncate table w_inv_mcf_top5_dm;

insert into w_inv_mcf_top5_dm
(
   day_dt_forecast,
   period,
   lpu_region_cd,
   lpu_region_name,
   lpu_cd,
   lpu_short_name,
   nosology_code,
   nosology_name,
   sh_prim,
   sh_name,
   mnn_name,
   mnn_type,
   mnf_country_name,
   qty_sl
)
with max_view as
        (select max(forecast_day_dt)::date as dt
           from w_inv_mcf_f)
select mx.dt as day_dt_forecast,
       dt.month_id as period_ym,
       lpu_reg.region_cd as lpu_region_cd,
       lpu_reg.region_name as lpu_region_name,
       lpu.lpu_cd,
       lpu.lpu_short_name,
       mcf.nosology_rubric_cd as nosology_code,
       mkb.nosology_short_name as nosology_name,
       coalesce (mcf.v024_cd, v024.business_key) as sh_prim,
       v024.name as sh_name,
       n020.name as mnn_name,
       n020.therapy_type_name as mnn_type,
       mcf.mnf_country_name,                       -- KMP-3554
       count(distinct mcf.sl_id) as qty_sl
  from (
        select dt_id,
               day_dt,
               sl_dt,
               sl_id,
               n020_w_id,
               v024_w_id,
               v024_cd,
               lpu_id,
               lpu_region_cd,
               nosology_rubric_cd,
               mnf_country_name
          from w_inv_mcf_f
         union
        select dt_id,
               day_dt,
               sl_dt,
               sl_id,
               n020_w_id,
               v024_w_id,
               v024_cd,
               lpu_id,
               lpu_region_cd,
               nosology_rubric_cd,
               mnf_country_name
          from w_inv_mcf_predict_f
       ) as mcf
       join w_day_d as dt on (mcf.dt_id = dt.dt_id)
       join w_nsi_n020_d as n020 on (mcf.n020_w_id = n020.w_id
                                 and dt.day_dt between n020.start_dt and n020.end_dt)
       join w_nsi_mkb10_d as mkb on (mcf.nosology_rubric_cd = mkb.nosology_rubric_cd
                                 and mcf.sl_dt between mkb.start_dt and mkb.end_dt
                                 and mkb.nosology_rubric_cd = mkb.cd
                                 and mkb.nosology_rubric_cd in ('C16', 'C18', 'C19', 'C34', 'C50', 'C61'))
       left join w_lpu_d as lpu on (mcf.lpu_id = lpu.lpu_id
                                and mcf.day_dt  between lpu.start_dt and lpu.end_dt)
       join (select distinct region_cd::bigint as region_cd,
                    region_name
               from w_lpu_d
              where active_flg = 'Y'
            ) as lpu_reg on (mcf.lpu_region_cd = lpu_reg.region_cd)     -- KMP-3884
       join w_nsi_v024_d as v024 on (mcf.v024_w_id = v024.w_id)
       left join max_view as mx on true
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
       n020.name,
       n020.therapy_type_name,
       mcf.mnf_country_name
;


analyze w_inv_mcf_top5_dm;
