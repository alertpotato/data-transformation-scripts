/*
Заполнение stage-таблицы фактов w_inv_mservice_onko_fs - Сведения об услуге при лечении онкологического заболевания
   Версия: 1
   Дата: 22.04.2024
   Автор: Богословский О.
   Изменения:
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_inv_mservice_onko_fs;

insert into w_inv_mservice_onko_fs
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
   period_cd
)
select id,
       onk_sl_id,
       usl_tip_id,
       hir_tip_id,
       lek_tip_l_id,
       lek_tip_v_id,
       pptr_flg,
       luch_tip_id,
       master_person_id,
       region_cd,
       period_cd
  from dds.onk_usl
 where '{{params.cur_date_dds}}'::date = update_dttm::date;


analyze w_inv_mservice_onko_fs;
