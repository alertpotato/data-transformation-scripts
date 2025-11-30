/*
   Заполнение промежуточных таблиц расчета агрегатных значений для витрины w_inv_universal_onko_sl_dm
   Версия: 1
   Дата: 18.04.2024
   Автор: Богословский О.
   Изменения:
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;

truncate table w_onk_diagnostic_tmp;

insert into w_onk_diagnostic_tmp
(
  onk_sl_id,
  qty_diag,
  qty_diag_rslt,
  diag_date,
  diag_tip,
  diag_rslt,
  diag_code,
  rec_rslt
)
select dgs.onk_sl_id,
       count(dgs.diag_id) as qty_diag,     -- Кол-во взятий материала
       count(dgs.diag_id) filter (where dgs.rslt_flg = 'Y') as qty_diag_rslt,
       string_agg(dgs.day_dt::varchar(10), ';') as diag_date,
       string_agg(dgs.diagnostic_type_сd::varchar, ';') as diag_tip,
       string_agg(dgs.direct_cd, ';') as diag_rslt,
       string_agg(dgs.rslt_diag_b_id::varchar, ';') as diag_code,
       string_agg(dgs.rslt_flg, ';') as rec_rslt
  from w_inv_onk_diagnostic_f as dgs
 group by dgs.onk_sl_id;


analyze w_onk_diagnostic_tmp;


---


truncate table w_onk_refusal_tmp;

insert into w_onk_refusal_tmp
(
  onk_sl_id,
  qty_contra,
  contra_period,
  contra_day_dt,
  contra_cd
)
select xx.onk_sl_id,
       count(xx.refusal_id) as qty_contra,
       string_agg(xx.period, ';') as contra_period,
       string_agg(xx.day_dt::varchar(10), ';') as contra_day_dt,
       string_agg(xx.n001_business_key::varchar, ';') as contra_cd
  from w_refusal_onko_f as xx
 group by xx.onk_sl_id;


analyze w_onk_refusal_tmp;
