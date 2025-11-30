/*
   Обработка ошибочных записей таблицы err_refusal_onko_fs
   Версия: 1
   Дата: 29.05.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

--- 1 - удаление из таблицы ошибок записей с ключом, который присутствует в соответствующих STAGE-таблице или факте

delete from err_refusal_onko_fs as e
 where exists (select 1
                 from w_refusal_onko_fs as s
                where s.refusal_id = e.refusal_id);


delete from err_refusal_onko_fs as e
 where exists (select 1
                 from w_refusal_onko_f as f
                where f.refusal_id = e.refusal_id);

--- 2 - удаление из таблицы ошибок дубликатов ключей (остается последняя по времени попавшая в STAGE-таблицу)

with wcte as
(
select refusal_id,
       insert_dttm
  from (select refusal_id,
               insert_dttm,
               row_number() over (partition by refusal_id order by insert_dttm desc) as rn
          from err_refusal_onko_fs
       ) as t
 where t.rn > 1
)
delete from err_refusal_onko_fs as s
 using wcte
 where s.refusal_id = wcte.refusal_id
   and s.insert_dttm = wcte.insert_dttm;

--- 3 - перемещение всех записей из таблицы ошибок в STAGE-таблицу

insert into w_refusal_onko_fs
(
   refusal_id,
   onk_sl_id,
   prot_id,
   prot_dt,
   master_person_id,
   region_cd,
   period_cd,
   insert_dttm,
   update_dttm
)
select refusal_id,
       onk_sl_id,
       prot_id,
       prot_dt,
       master_person_id,
       region_cd,
       period_cd,
       insert_dttm,
       update_dttm
  from err_refusal_onko_fs;


analyze w_refusal_onko_fs;

--- 4 - очистка таблицы ошибок

truncate table err_refusal_onko_fs;
