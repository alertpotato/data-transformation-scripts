/*
   Заполнение таблицы ошибок загрузки фактов err_refusal_onko_fs
   Версия: 1
   Дата: 16.04.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

-- truncate table err_refusal_onko_fs;

insert into err_refusal_onko_fs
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
  from w_refusal_onko_fs as s
 where not exists (select 1
                     from w_refusal_onko_fs as x
                          join w_day_d as dt on (x.prot_dt = dt.day_dt)
                          join w_nsi_n001_d as n001 on (x.prot_id = n001.id
                                                    and x.prot_dt between n001.start_dt and n001.end_dt)
                    where x.refusal_id = s.refusal_id)
;
