/*
   Заполнение таблицы ошибок загрузки фактов err_inv_ref_treatment_fs
   Версия: 1
   Дата: 18.03.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

insert into err_inv_ref_treatment_fs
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
   napr_mo_s_id,
   insert_dttm,
   update_dttm
)
select napr_id,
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
       napr_mo_s_id,
       insert_dttm,
       update_dttm
  from w_inv_ref_treatment_fs as s
 where not exists (select 1
                     from w_inv_ref_treatment_fs as xx
                          join w_inv_mcare_f as mcr on (xx.sl_id = mcr.sl_id)
                          join w_day_d as dt on (dt.day_dt = xx.napr_dt)
                          join w_nsi_v001_d as v001 on (xx.napr_usl_id = v001.id
                                                    and xx.napr_dt between v001.start_dt and v001.end_dt)
                          join w_nsi_v020_d as v020 on (xx.pk_id = v020.id
                                                    and xx.napr_dt between v020.start_dt and v020.end_dt)
                          join w_nsi_v028_d as v028 on (xx.napr_v_id = v028.id
                                                    and xx.napr_dt between v028.start_dt and v028.end_dt)
                          join w_nsi_v029_d as v029 on (xx.met_issl_id = v029.id
                                                   and xx.napr_dt between v029.start_dt and v029.end_dt)
                    where xx.napr_id = s.napr_id)
;
