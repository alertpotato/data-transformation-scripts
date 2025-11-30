/*
   Заполнение stage-таблицы фактов w_inv_mconsult_fs - Проведенные консилиумы
   Версия: 2
   Дата: 19.02.2024
   Автор: Богословский О.
   Изменения:
      версия: 3.0 - 20.02.2024 - Борисенко Ю. - добавлен фильтр pr_cons_id in (2,3,4)
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_inv_mconsult_fs;


insert into w_inv_mconsult_fs
(
   cons_id,
   sl_id,
   cons_dt,
   pr_cons_id,
   master_person_id,
   region_cd,
   period_cd
)
select id,
       sl_id,
       cons_dt,
       pr_cons_id,
       master_person_id,
       region_cd,
       period_cd
  from dds.cons
 where pr_cons_id in (2, 3, 4)
   and '{{params.cur_date_dds}}'::date = update_dttm::date;


analyze w_inv_mconsult_fs;
