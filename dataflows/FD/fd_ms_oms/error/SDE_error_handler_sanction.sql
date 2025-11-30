/*
   Обработка ошибочных записей таблицы err_inv_sanction_fs
   Версия: 1
   Дата: 29.05.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

--- 1 - удаление из таблицы ошибок записей с ключом, который присутствует в соответствующих STAGE-таблице или факте

delete from err_inv_sanction_fs as e
 where exists (select 1
                 from w_inv_sanction_fs as s
                where s.sanction_id = e.sanction_id);


delete from err_inv_sanction_fs as e
 where exists (select 1
                 from w_inv_sanction_f as f
                where f.sanction_id = e.sanction_id);

--- 2 - удаление из таблицы ошибок дубликатов ключей (остается последняя по времени попавшая в STAGE-таблицу)

with wcte as
(
select sanction_id,
       insert_dttm
  from (select sanction_id,
               insert_dttm,
               row_number() over (partition by sanction_id order by insert_dttm desc) as rn
          from err_inv_sanction_fs
       ) as t
 where t.rn > 1
)
delete from err_inv_sanction_fs as s
 using wcte
 where s.sanction_id = wcte.sanction_id
   and s.insert_dttm = wcte.insert_dttm;

--- 3 - перемещение всех записей из таблицы ошибок в STAGE-таблицу

insert into w_inv_sanction_fs
(
   sanction_id,
   z_sl_id,
   s_code,
   s_sum,
   s_tip_id,
   sl_id,
   s_osn_id,
   act_dt,
   num_act,
   s_com,
   s_ist_cd,
   straf,
   region_cd,
   period_cd,
   insert_dttm,
   update_dttm
)
select sanction_id,
       z_sl_id,
       s_code,
       s_sum,
       s_tip_id,
       sl_id,
       s_osn_id,
       act_dt,
       num_act,
       s_com,
       s_ist_cd,
       straf,
       region_cd,
       period_cd,
       insert_dttm,
       update_dttm
  from err_inv_sanction_fs;


analyze w_inv_sanction_fs;

--- 4 - очистка таблицы ошибок

truncate table err_inv_sanction_fs;
