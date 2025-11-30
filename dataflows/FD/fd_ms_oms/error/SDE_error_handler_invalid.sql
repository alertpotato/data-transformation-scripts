/*
   Обработка ошибочных записей таблицы err_inv_invalid_fs
   Версия: 1
   Дата: 28.05.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

--- 1 - удаление из таблицы ошибок записей с ключом, который присутствует в соответствующих STAGE-таблице или факте

delete from err_inv_invalid_fs as e
 where exists (select 1
                 from w_inv_invalid_fs as s
                where s.inv_record_id = e.inv_record_id);


delete from err_inv_invalid_fs as e
 where exists (select 1
                 from w_inv_invalid_f as f
                where f.inv_record_id = e.inv_record_id);

--- 2 - удаление из таблицы ошибок дубликатов ключей (остается последняя по времени попавшая в STAGE-таблицу)

with wcte as
(
select inv_record_id,
       insert_dttm
  from (select inv_record_id,
               insert_dttm,
               row_number() over (partition by inv_record_id order by insert_dttm desc) as rn
          from err_inv_invalid_fs
       ) as t
 where t.rn > 1
)
delete from err_inv_invalid_fs as s
 using wcte
 where s.inv_record_id = wcte.inv_record_id
   and s.insert_dttm = wcte.insert_dttm;

--- 3 - перемещение всех записей из таблицы ошибок в STAGE-таблицу

insert into w_inv_invalid_fs
(
   inv_record_id,
   person_id,
   inv_group,
   start_dt,
   end_dt,
   master_person_id,
   period_cd,
   region_cd,
   insert_dttm,
   update_dttm
)
select inv_record_id,
       person_id,
       inv_group,
       start_dt,
       end_dt,
       master_person_id,
       period_cd,
       region_cd,
       insert_dttm,
       update_dttm
  from err_inv_invalid_fs;


analyze w_inv_invalid_fs;

--- 4 - очистка таблицы ошибок

truncate table err_inv_invalid_fs;
