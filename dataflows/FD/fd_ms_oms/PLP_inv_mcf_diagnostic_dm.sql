/*
   Витрина w_inv_mcf_diagnostic_dm - Использование лекарственных средств (прогноз) с анализом проведения диагностики
   Версия: 1
   Дата: 05.02.2024
   Автор: Борисенко Ю.Б.
   Изменения:
      версия: 2.0 - 01.04.2024 - Богословский О. - адаптация для работы в DAG
      версия: 3.0 - 11.07.2024 - Земсков С. - KMP-3884 - Изменение принципа определения региона в витринах ППЛП
      версия: 4.0 - 11.07.2024 - Борисенко Ю. - KMP-3884 - Изменение принципа определения региона в витринах ППЛП (проверка)
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;

--- Пока - полный пересчет
truncate table w_inv_mcf_diagnostic_dm;


insert into w_inv_mcf_diagnostic_dm
(
   period,
   smo_region_cd,
   smo_region_name,
   lpu_cd,
   lpu_short_name,
   nosology_code,
   nosology_short_name,
   sh_prim,
   sh_name,
   qty_sh_all,
   qty_sh_y,
   qty_sh_n,
   qty_sl_diag,
   qty_sl_diag_not,
   qty_sl_diag_correct,
   qty_sl_diag_not_correct,
   per_sl_diag_not,
   per_sl_diag_correct,
   per_sl_diag_not_correct
)
select t.period,
       t.smo_region_cd::integer,
       t.smo_region_name,
       t.lpu_cd,
       t.lpu_short_name,
       t.nosology_rubric as nosology_code,
       t.nosology_short_name,
       t.sh_prim,
       t.sh_name,
       sum(t.qty_sl) as qty_sh_all,                         -- Количество случаев
       sum(t.qty_sl_sheme_y) as qty_sh_y,                   -- Количество случаев где примененная схема соответствует рекомендациям
       sum(t.qty_sl) - sum(t.qty_sl_sheme_y) as qty_sh_n,   -- Количество случаев где примененная схема не соответствует рекомендациям
       sum(t.qty_sl_diag) as qty_sl_diag,
       sum(t.qty_sl_diag_not) as qty_sl_diag_not,           -- Обязательная диагностика не проводилась или проводилась частично
       sum(t.qty_sl_diag_correct) as qty_sl_diag_correct,   -- Обязательная диагностика проводилась полностью и результаты совпали с требуемыми для лечения препаратом
       sum(t.qty_sl_diag_not_correct) as qty_sl_diag_not_correct, -- Обязательная диагностика проводилась полностью и но результаты не совпали полностью или чпстично с требуемыми для лечения препаратом
       case
          when sum(t.qty_sl_diag) > 0 then sum(t.qty_sl_diag_not) * 100 / sum(t.qty_sl_diag)
          else 0
       end as per_sl_diag_not,
       case
          when sum(t.qty_sl_diag) > 0 then sum(t.qty_sl_diag_correct) * 100 / sum(t.qty_sl_diag)
          else 0
       end as per_sl_diag_correct,
       case
          when sum(t.qty_sl_diag) > 0 then sum(t.qty_sl_diag_not_correct) * 100 / sum(t.qty_sl_diag)
          else 0
       end as per_sl_diag_not_correct
  from (
        select date_trunc('month', dt.day_dt)::varchar(10) as period,
               lpu_reg.region_cd as smo_region_cd,
               lpu_reg.region_name as smo_region_name,
               coalesce(lpu.lpu_cd, lpu_null.lpu_cd) as lpu_cd,
               coalesce(lpu.lpu_short_name, lpu_null.lpu_short_name) as lpu_short_name,
               mcf.nosology_rubric_cd as nosology_rubric,
               mkb.nosology_short_name,
               coalesce(mcf.v024_cd, v024.business_key) as sh_prim,
               v024.name as sh_name,
               count(distinct mcf.sl_id) as qty_sl,
               count(distinct mcf.sl_id) filter (where mcf.sheme_flg = 'Y') as qty_sl_sheme_y,
               count(distinct diag.sl_id) as qty_sl_diag,
               count(distinct diag.sl_id) filter (where diag.not_diagnostic = 1) as qty_sl_diag_not,           -- Обязательная диагностика не проводилась или проводилась частично
               count(distinct diag.sl_id) filter (where diag.correct_diagnostic = 1) as qty_sl_diag_correct,   -- Обязательная диагностика проводилась полностью и результаты совпали с требуемыми для лечения препаратом
               count(distinct diag.sl_id) filter (where diag.not_correct_diagnostic = 1) as qty_sl_diag_not_correct -- Обязательная диагностика проводилась полностью и но результаты не совпали полностью или чпстично с требуемыми для лечения препаратом
          from (
                select *
                  from w_inv_mcf_f
                 -- where lpu_region_cd in ('04','07','10','11','12','18','35','38','45','52','56','58','62','83')
                 where lpu_region_cd != -1
                 union all
                select *
                  from w_inv_mcf_predict_f
                 -- where lpu_region_cd in ('04','07','10','11','12','18','35','38','45','52','56','58','62','83')
                 where lpu_region_cd != -1
               ) as mcf
               join w_day_d as dt on (mcf.dt_id = dt.dt_id)
               join w_nsi_mkb10_d as mkb on (mcf.nosology_rubric_cd = mkb.nosology_rubric_cd
                                         and mcf.sl_dt between mkb.start_dt and mkb.end_dt
                                         and mkb.nosology_rubric_cd = mkb.cd
                                         and mkb.nosology_rubric_cd in ('C16', 'C18', 'C19', 'C34', 'C50', 'C61'))
               left join w_lpu_d as lpu on (mcf.lpu_id = lpu.lpu_id
                                        and mcf.day_dt between lpu.start_dt and lpu.end_dt)
               left join (
                          select lpu_cd,
                                 lpu_short_name
                            from w_lpu_d
                           where lpu_id = 0
                         ) as lpu_null on true
               join (select distinct region_cd::bigint as region_cd,
                            region_name
                       from w_lpu_d
                      where active_flg = 'Y'
                    ) as lpu_reg on (mcf.lpu_region_cd = lpu_reg.region_cd)     -- KMP-3884
               join w_nsi_v024_d as v024 on (mcf.v024_w_id = v024.w_id)
               left join ( --проверка исследований (мги)
                          select rez.sl_id,
                                 case
                                    when rez.qty_direct != rez.qty_direct_y then 1
                                    else 0
                                 end as not_diagnostic,
                                 case
                                    when qty_direct = qty_direct_y and qty_rslt_diag = qty_rslt_diag_y then 1
                                    else 0
                                 end as correct_diagnostic,
                                 case
                                    when qty_direct = qty_direct_y and qty_rslt_diag != qty_rslt_diag_y then 1
                                    else 0
                                 end as not_correct_diagnostic
                            from (
                                  select xx.sl_id,
                                         count(distinct xx.direc_cd) as qty_direct,
                                         count(distinct xx.direc_cd) filter (where xx.direc_cd = done.direct_cd) as qty_direct_y,
                                         count(distinct xx.rslt_diag_cd) as qty_rslt_diag,
                                         count(distinct xx.rslt_diag_cd) filter (where xx.direc_cd = done.direct_cd and xx.rslt_diag_cd = done.rslt_diag_cd) as qty_rslt_diag_y
                                    from w_inv_onk_diagnostic_control_f as xx
                                         left join w_inv_onk_diagnostic_f as done on (xx.master_person_id = done.master_person_id
                                                                                  and xx.day_dt >= done.day_dt
                                                                                  and xx.direc_cd = done.direct_cd
                                                                                  and done.rslt_flg = 'Y')
                                   group by xx.sl_id
                                 ) as rez
                         ) as diag on mcf.sl_id = diag.sl_id
         group by date_trunc('month', dt.day_dt)::varchar(10),
                  lpu_reg.region_cd,
                  lpu_reg.region_name,
                  coalesce(lpu.lpu_cd, lpu_null.lpu_cd),
                  coalesce(lpu.lpu_short_name, lpu_null.lpu_short_name),
                  mcf.nosology_rubric_cd,
                  mkb.nosology_short_name,
                  coalesce(mcf.v024_cd, v024.business_key),
                  v024.name
       ) as t
 group by t.period,
          t.smo_region_cd,
          t.smo_region_name,
          t.lpu_cd,
          t.lpu_short_name,
          t.nosology_rubric,
          t.nosology_short_name,
          t.sh_prim,
          t.sh_name
;


analyze w_inv_mcf_diagnostic_dm;
