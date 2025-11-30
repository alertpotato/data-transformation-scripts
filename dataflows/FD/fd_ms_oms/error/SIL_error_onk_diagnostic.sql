/*
   Заполнение таблицы ошибок загрузки фактов err_inv_onk_diagnostic_fs
   Версия: 1
   Дата: 20.02.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

insert into err_inv_onk_diagnostic_fs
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
   period_cd,
   insert_dttm,
   update_dttm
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
       period_cd,
       insert_dttm,
       update_dttm
  from w_inv_onk_diagnostic_fs as s
 where not exists (select 1
                     from w_inv_onk_diagnostic_fs as bd
                          join w_day_d as dt on (bd.diag_dt = dt.day_dt)
                    where bd.id = s.id)
;
