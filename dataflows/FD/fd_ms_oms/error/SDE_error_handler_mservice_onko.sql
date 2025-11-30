/*
   Обработка ошибочных записей таблицы err_inv_mservice_onko_fs
   Версия: 1
   Дата: 29.05.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

--- 1 - удаление из таблицы ошибок записей с ключом, который присутствует в соответствующих STAGE-таблице или факте

delete from err_inv_mservice_onko_fs as e
 where exists (select 1
                 from w_inv_mservice_onko_fs as s
                where s.onk_usl_id = e.onk_usl_id);


delete from err_inv_mservice_onko_fs as e
 where exists (select 1
                 from w_inv_mservice_onko_f as f
                where f.onk_usl_id = e.onk_usl_id);

--- 2 - удаление из таблицы ошибок дубликатов ключей (остается последняя по времени попавшая в STAGE-таблицу)

with wcte as
(
select onk_usl_id,
       insert_dttm
  from (select onk_usl_id,
               insert_dttm,
               row_number() over (partition by onk_usl_id order by insert_dttm desc) as rn
          from err_inv_mservice_onko_fs
       ) as t
 where t.rn > 1
)
delete from err_inv_mservice_onko_fs as s
 using wcte
 where s.onk_usl_id = wcte.onk_usl_id
   and s.insert_dttm = wcte.insert_dttm;

--- 3 - перемещение всех записей из таблицы ошибок в STAGE-таблицу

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
  from err_inv_mservice_onko_fs;


analyze w_inv_mservice_onko_fs;

--- 4 - очистка таблицы ошибок

truncate table err_inv_mservice_onko_fs;
