/*
   Заполнение stage-таблицы фактов w_inv_onk_diagnostic_fs
   Версия: 1
   Дата: 13.03.2024
   Автор: Богословский О.
   Изменения:
*/

-- select localtimestamp;

set search_path to dma_pre_oms, dma_calc;

truncate table w_inv_onk_diagnostic_fs;


insert into w_inv_onk_diagnostic_fs
(
   id,
   onk_sl_id,
   diag_dt,
   diag_tip_cd,
   diag_mrf_id,
   diag_igh_id,
   diag_rslt_mrf_id,
   diag_rslt_igh_id,
   rec_rslt_flg,
   master_person_id,
   region_cd,
   period_cd
)
select id,
       onk_sl_id,
       diag_dt,
       diag_tip_cd,
       diag_mrf_id,
       diag_igh_id,
       diag_rslt_mrf_id,
       diag_rslt_igh_id,
       rec_rslt_flg,
       master_person_id,
       region_cd,
       period_cd
  from dds.b_diag
 where diag_igh_id != -1
   and diag_rslt_igh_id != -1
   and '{{params.cur_date_dds}}'::date = update_dttm::date;


analyze w_inv_onk_diagnostic_fs;
