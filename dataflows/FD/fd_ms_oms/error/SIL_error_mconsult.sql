/*
   Заполнение таблицы ошибок загрузки фактов err_inv_mconsult_fs
   Версия: 1
   Дата: 20.02.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;


insert into err_inv_mconsult_fs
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
select s.cons_id,
       s.sl_id,
       s.cons_dt,
       s.pr_cons_id,
       s.master_person_id,
       s.region_cd,
       s.period_cd,
       s.insert_dttm,
       s.update_dttm
  from w_inv_mconsult_fs as s
 where not exists (select 1
                     from w_inv_mconsult_fs as xx
                          join w_inv_mcare_f as mc on (mc.sl_id = xx.sl_id)
                          join dds.nsi_n019 as n019 on (xx.pr_cons_id = n019.id)
                          join w_day_d as dt on (dt.day_dt = xx.cons_dt)
                    where xx.cons_id = s.cons_id)
;
