/*
   Обработка ошибочных записей таблицы err_inv_sheme_pay_fs
   Версия: 1
   Дата: 29.05.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

--- 1 - удаление из таблицы ошибок записей с ключом, который присутствует в соответствующих STAGE-таблице или факте

delete from err_inv_sheme_pay_fs as e
 where exists (select 1
                 from w_inv_sheme_pay_fs as s
                where s.record_crit_id = e.record_crit_id);


delete from err_inv_sheme_pay_fs as e
 where exists (select 1
                 from w_inv_sheme_pay_f as f
                where f.record_crit_id = e.record_crit_id);

--- 2 - удаление из таблицы ошибок дубликатов ключей (остается последняя по времени попавшая в STAGE-таблицу)

with wcte as
(
select record_crit_id,
       insert_dttm
  from (select record_crit_id,
               insert_dttm,
               row_number() over (partition by record_crit_id order by insert_dttm desc) as rn
          from err_inv_sheme_pay_fs
       ) as t
 where t.rn > 1
)
delete from err_inv_sheme_pay_fs as s
 using wcte
 where s.record_crit_id = wcte.record_crit_id
   and s.insert_dttm = wcte.insert_dttm;

--- 3 - перемещение всех записей из таблицы ошибок в STAGE-таблицу

insert into w_inv_sheme_pay_fs
(
   record_crit_id,
   ksg_kpg_id,
   crit_id,
   master_person_id,
   region_cd,
   period_cd,
   insert_dttm,
   update_dttm
)
select record_crit_id,
       ksg_kpg_id,
       crit_id,
       master_person_id,
       region_cd,
       period_cd,
       insert_dttm,
       update_dttm
  from err_inv_sheme_pay_fs;


analyze w_inv_sheme_pay_fs;

--- 4 - очистка таблицы ошибок

truncate table err_inv_sheme_pay_fs;
