/*
   Заполнение STAGE-таблицы фактов ПЛС w_cpp_mcf_fs
   Версия: 3
   Дата: 28.02.2024
   Автор: Богословский О.
*/

-- select localtimestamp;

set search_path to dma_pre_oms, dma_calc;

truncate table w_cpp_mcf_fs;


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
   usl_ok_id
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
       usl_ok_id
  from dma_pre.cpp_lek
 where update_dttm::date = '{{params.cur_date_dds}}'::date
;

-- Query OK, 710373 rows affected (execution time: 4,609 sec; total time: 4,609 sec) -- 28.02.2024 - update_dttm: 22.02.2024


analyze w_cpp_mcf_fs;
