/*
   Заполнение stage-таблицы фактов w_inv_ref_treatment_fs - Сведения об оформлении направления
   Версия: 1
   Дата: 18.03.2024
   Автор: Богословский О.
   Изменения:
*/

-- select localtimestamp;

set search_path to dma_pre_oms, dma_calc;

truncate table w_inv_ref_treatment_fs;

insert into w_inv_ref_treatment_fs
(
   napr_id,
   sl_id,
   napr_dt,
   napr_mo_id,
   napr_v_id,
   met_issl_id,
   napr_usl_id,
   dokt_id,
   pmp_id,
   pk_id,
   master_person_id,
   region_cd,
   period_cd,
   napr_n,
   napr_sp_id,
   pmp_u_id,
   napr_num,
   tal_num,
   tal_dt,
   tal_p_dt,
   napr_mo_s_id
)
select id as napr_id,
       sl_id,
       napr_dt,
       napr_mo_id,
       napr_v_id,
       met_issl_id,
       napr_usl_id,
       dokt_id,
       pmp_id,
       pk_id,
       master_person_id,
       region_cd,
       period_cd,
       napr_n,
       napr_sp_id,
       pmp_u_id,
       napr_num,
       tal_num,
       tal_dt,
       tal_p_dt,
       napr_mo_s_id
  from dds.napr
 where '{{params.cur_date_dds}}'::date = update_dttm::date;


analyze w_inv_ref_treatment_fs;
