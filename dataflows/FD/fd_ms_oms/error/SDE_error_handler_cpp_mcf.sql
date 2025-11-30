/*
   Обработка ошибочных записей таблицы err_cpp_mcf_fs
   Версия: 1
   Дата: 29.05.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

--- 1 - удаление из таблицы ошибок записей с ключом, который присутствует в соответствующих STAGE-таблице или факте

delete from err_cpp_mcf_fs as e
 where exists (select 1
                 from w_cpp_mcf_fs as s
                where s.sl_id = e.sl_id);


delete from err_cpp_mcf_fs as e
 where exists (select 1
                 from w_cpp_mcf_f as f
                where f.sl_id = e.sl_id);

--- 2 - удаление из таблицы ошибок дубликатов ключей (остается последняя по времени попавшая в STAGE-таблицу)

with wcte as
(
select sl_id,
       insert_dttm
  from (select sl_id,
               insert_dttm,
               row_number() over (partition by sl_id order by insert_dttm desc) as rn
          from err_cpp_mcf_fs
       ) as t
 where t.rn > 1
)
delete from err_cpp_mcf_fs as s
 using wcte
 where s.sl_id = wcte.sl_id
   and s.insert_dttm = wcte.insert_dttm;

--- 3 - перемещение всех записей из таблицы ошибок в STAGE-таблицу

insert into w_cpp_mcf_fs
(
   sl_id,
   z_sl_id,
   period_cd,
   onk_usl_id,
   inj_dt,
   oplata_cd,
   master_person_id,
   regnum_id,
   o_sheme_cd,
   lpu_id,
   mkb_id,
   usl_ok_id,
   insert_dttm,
   update_dttm
)
select sl_id,
       z_sl_id,
       period_cd,
       onk_usl_id,
       inj_dt,
       oplata_cd,
       master_person_id,
       regnum_id,
       o_sheme_cd,
       lpu_id,
       mkb_id,
       usl_ok_id,
       insert_dttm,
       update_dttm
  from err_cpp_mcf_fs;


analyze w_cpp_mcf_fs;

--- 4 - очистка таблицы ошибок

truncate table err_cpp_mcf_fs;
