/*
   Заполнение таблицы ошибок загрузки фактов err_inv_mservice_onko_fs
   Версия: 1
   Дата: 22.04.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

insert into err_inv_mservice_onko_fs
(
   onk_usl_id,
   onk_sl_id,
   usl_tip_id,
   hir_tip_id,
   lek_tip_l_id,
   lek_tip_v_id,
   pptr_flg,
   luch_tip_id,
   master_person_id,
   region_cd,
   period_cd,
   insert_dttm,
   update_dttm
)
select onk_usl_id,
       onk_sl_id,
       usl_tip_id,
       hir_tip_id,
       lek_tip_l_id,
       lek_tip_v_id,
       pptr_flg,
       luch_tip_id,
       master_person_id,
       region_cd,
       period_cd,
       insert_dttm,
       update_dttm
  from w_inv_mservice_onko_fs as s
 where not exists (select 1
                     from w_inv_mservice_onko_fs as o_usl
                          join w_inv_mcare_f as xx on (xx.o_sl_id = o_usl.onk_sl_id)
                          join w_day_d as dt on (dt.day_dt = xx.sl_out_dt)
                          join w_nsi_n013_d as n013 on (n013.id = o_usl.usl_tip_id and xx.sl_out_dt between n013.start_dt and n013.end_dt)
                          join w_nsi_n014_d as n014 on (n014.id = o_usl.hir_tip_id and xx.sl_out_dt between n013.start_dt and n013.end_dt)
                          join w_nsi_n015_d as n015 on (n015.id = o_usl.lek_tip_l_id and xx.sl_out_dt between n013.start_dt and n013.end_dt)
                          join w_nsi_n016_d as n016 on (n016.id = o_usl.lek_tip_v_id and xx.sl_out_dt between n013.start_dt and n013.end_dt)
                          join w_nsi_n017_d as n017 on (n017.id = o_usl.luch_tip_id and xx.sl_out_dt between n013.start_dt and n013.end_dt)
                    where o_usl.onk_usl_id = s.onk_usl_id)
;
