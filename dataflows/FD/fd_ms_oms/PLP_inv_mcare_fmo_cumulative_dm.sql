/*
   Скрипт наполнения w_inv_mcare_fmo_cumulative_dm - Витрина ФМО, код медицинской классификации(КМК) с накоплением
   Версия: 1
   Дата: 22.05.2024
   Автор: Борисенко Ю.Б.
   Изменение:
      версия: 2.0 - 24.05.2024 - Богословский О. - адаптация к работе в потоке
      версия: 3.0 - 01.07.2024 - Богословский О. - KMP-3653 - Добавить регион и код ФМО в витрины
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;


delete from w_inv_mcare_fmo_cumulative_dm
 where day_dt = current_date;


insert into w_inv_mcare_fmo_cumulative_dm
(
   period,
   day_dt,
   sch_period_year,
   sch_period_month,
   smo_region_cd,
   smo_region_name,
   mo_region_cd,
   mo_region_name,
   mo_cd,
   mo_full_name,
   mo_short_name,
   lpu_region_cd,
   lpu_region_name,
   lpu_vedom_id,
   lpu_vedom_name,
   lpu_cd,
   lpu_short_name,
   fmo_ter_cd,
   fmo_region_name,
   kmk_cd,
   prof_gp_cd,
   prof_gp_name,
   prof_sub_gp_cd,
   prof_sub_gp_name,
   prof_cd,
   prof_name,
   gender,
   age,
   uo_cd,
   uo_name,
   vmp_code,
   vmp_name,
   group_vmp,
   sl_sl_flg,
   csg_cd,
   csg_name,
   sum_sum_m,
   cumulative_sum_sum_m,
   sum_sump,
   cumulative_sum_sump,
   qty_sl,
   qty_sl_sl,
   cumulative_qty_sl
)
with creation as
(
   select (date_part('year', (dt.day_dt - interval '1 day')::timestamp)::varchar || '-01-01')::date as year_start_date,
          (dt.day_dt - interval '1 day')::date as cr_end_date,
          dt.day_dt
     from w_day_d as dt
    where dt.day_dt = current_date
)
select fmo.period,
       creation.day_dt,
       fmo.sch_period_year,
       fmo.sch_period_month,
       fmo.smo_region_cd,
       fmo.smo_region_name,
       fmo.mo_region_cd,
       fmo.mo_region_name,
       fmo.mo_cd,
       fmo.mo_full_name,
       fmo.mo_short_name,
       fmo.lpu_region_cd,
       fmo.lpu_region_name,
       fmo.lpu_vedom_id,
       fmo.lpu_vedom_name,
       fmo.lpu_cd,
       fmo.lpu_short_name,
       fmo.fmo_ter_cd,
       fmo.fmo_region_name,
       fmo.kmk_cd,
       fmo.prof_gp_cd,
       fmo.prof_gp_name,
       fmo.prof_sub_gp_cd,
       fmo.prof_sub_gp_name,
       fmo.prof_cd,
       fmo.prof_name,
       fmo.gender,
       fmo.age,
       fmo.uo_cd,
       fmo.uo_name,
       fmo.vmp_code,
       fmo.vmp_name,
       fmo.group_vmp,
       fmo.sl_sl_flg,
       fmo.csg_cd,
       fmo.csg_name,
       --
       coalesce(sum(fmo.sum_m), 0) as sum_sum_m, -- Фактическая стоимость оказанной медпомощи - помесячно
       coalesce(sum(fmo.sum_m) filter (where fmo.day_dt between creation.year_start_date
                                                        and creation.cr_end_date), 0) as cumulative_sum_sum_m, -- Сумма Руб накопительно с начала года помесячно
       coalesce(sum(fmo.sump), 0) as sum_sump,
       coalesce(sum(fmo.sump) filter (where fmo.day_dt between creation.year_start_date
                                                       and creation.cr_end_date), 0) as cumulative_sum_sump,
       --
       count(fmo.sl_id) as qty_sl,     -- Количество случаев оказания медпомощи - помесячно
       count(fmo.sl_id) filter (where fmo.sl_sl_flg = 'Y') as qty_sl_sl,   -- Количество сложных случаев оказания медпомощи
       count(fmo.sl_id) filter (where fmo.day_dt between creation.year_start_date
                                                 and creation.cr_end_date) as cumulative_qty_sl    -- Количество случаев оказания медпомощи накопительно с начала года помесячно
  from w_fmo_tmp as fmo
       left join creation on true
 where fmo.day_dt <= creation.cr_end_date
   and date_part('day', current_date::timestamp) = 1
 group by fmo.period,
          creation.day_dt,
          fmo.sch_period_year,
          fmo.sch_period_month,
          fmo.smo_region_cd,
          fmo.smo_region_name,
          fmo.mo_region_cd,
          fmo.mo_region_name,
          fmo.mo_cd,
          fmo.mo_full_name,
          fmo.mo_short_name,
          fmo.lpu_region_cd,
          fmo.lpu_region_name,
          fmo.lpu_vedom_id,
          fmo.lpu_vedom_name,
          fmo.lpu_cd,
          fmo.lpu_short_name,
          fmo.fmo_ter_cd,
          fmo.fmo_region_name,
          fmo.kmk_cd,
          fmo.prof_gp_cd,
          fmo.prof_gp_name,
          fmo.prof_sub_gp_cd,
          fmo.prof_sub_gp_name,
          fmo.prof_cd,
          fmo.prof_name,
          fmo.gender,
          fmo.age,
          fmo.uo_cd,
          fmo.uo_name,
          fmo.vmp_code,
          fmo.vmp_name,
          fmo.group_vmp,
          fmo.sl_sl_flg,
          fmo.csg_cd,
          fmo.csg_name;


analyze w_inv_mcare_fmo_cumulative_dm;