/*
   Обработка ошибочных записей таблицы err_inv_ref_treatment_fs
   Версия: 1
   Дата: 29.05.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

--- 1 - удаление из таблицы ошибок записей с ключом, который присутствует в соответствующих STAGE-таблице или факте

delete from err_inv_ref_treatment_fs as e
 where exists (select 1
                 from w_inv_ref_treatment_fs as s
                where s.napr_id = e.napr_id);


delete from err_inv_ref_treatment_fs as e
 where exists (select 1
                 from w_inv_ref_treatment_f as f
                where f.napr_id = e.napr_id);

--- 2 - удаление из таблицы ошибок дубликатов ключей (остается последняя по времени попавшая в STAGE-таблицу)

with wcte as
(
select napr_id,
       insert_dttm
  from (select napr_id,
               insert_dttm,
               row_number() over (partition by napr_id order by insert_dttm desc) as rn
          from err_inv_ref_treatment_fs
       ) as t
 where t.rn > 1
)
delete from err_inv_ref_treatment_fs as s
 using wcte
 where s.napr_id = wcte.napr_id
   and s.insert_dttm = wcte.insert_dttm;

--- 3 - перемещение всех записей из таблицы ошибок в STAGE-таблицу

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
  from err_inv_ref_treatment_fs;


analyze w_inv_ref_treatment_fs;

--- 4 - очистка таблицы ошибок

truncate table err_inv_ref_treatment_fs;
