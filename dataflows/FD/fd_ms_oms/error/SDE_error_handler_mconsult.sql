/*
   Обработка ошибочных записей таблицы err_inv_mconsult_fs
   Версия: 1
   Дата: 29.05.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

--- 1 - удаление из таблицы ошибок записей с ключом, который присутствует в соответствующих STAGE-таблице или факте

delete from err_inv_mconsult_fs as e
 where exists (select 1
                 from w_inv_mconsult_fs as s
                where s.cons_id = e.cons_id);


delete from err_inv_mconsult_fs as e
 where exists (select 1
                 from w_inv_mconsult_f as f
                where f.cons_id = e.cons_id);

--- 2 - удаление из таблицы ошибок дубликатов ключей (остается последняя по времени попавшая в STAGE-таблицу)

with wcte as
(
select cons_id,
       insert_dttm
  from (select cons_id,
               insert_dttm,
               row_number() over (partition by cons_id order by insert_dttm desc) as rn
          from err_inv_mconsult_fs
       ) as t
 where t.rn > 1
)
delete from err_inv_mconsult_fs as s
 using wcte
 where s.cons_id = wcte.cons_id
   and s.insert_dttm = wcte.insert_dttm;

--- 3 - перемещение всех записей из таблицы ошибок в STAGE-таблицу

insert into w_inv_mconsult_fs
(
   cons_id,
   sl_id,
   cons_dt,
   pr_cons_id,
   master_person_id,
   region_cd,
   period_cd,
   insert_dttm,
   update_dttm
)
select cons_id,
       sl_id,
       cons_dt,
       pr_cons_id,
       master_person_id,
       region_cd,
       period_cd,
       insert_dttm,
       update_dttm
  from err_inv_mconsult_fs;


analyze w_inv_mconsult_fs;

--- 4 - очистка таблицы ошибок

truncate table err_inv_mconsult_fs;
