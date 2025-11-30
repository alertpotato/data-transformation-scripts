/*
   Обработка ошибочных записей таблицы err_inv_onk_diagnostic_fs
   Версия: 1
   Дата: 28.05.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

--- 1 - удаление из таблицы ошибок записей с ключом, который присутствует в соответствующих STAGE-таблице или факте

delete from err_inv_onk_diagnostic_fs as e
 where exists (select 1
                 from w_inv_onk_diagnostic_fs as s
                where s.id = e.id);


delete from err_inv_onk_diagnostic_fs as e
 where exists (select 1
                 from w_inv_onk_diagnostic_f as f
                where f.diag_id = e.id);

--- 2 - удаление из таблицы ошибок дубликатов ключей (остается последняя по времени попавшая в STAGE-таблицу)

with wcte as
(
select id,
       insert_dttm
  from (select id,
               insert_dttm,
               row_number() over (partition by id order by insert_dttm desc) as rn
          from err_inv_onk_diagnostic_fs
       ) as t
 where t.rn > 1
)
delete from err_inv_onk_diagnostic_fs as s
 using wcte
 where s.id = wcte.id
   and s.insert_dttm = wcte.insert_dttm;

--- 3 - перемещение всех записей из таблицы ошибок в STAGE-таблицу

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
  from err_inv_onk_diagnostic_fs;


analyze w_inv_onk_diagnostic_fs;

--- 4 - очистка таблицы ошибок

truncate table err_inv_onk_diagnostic_fs;
