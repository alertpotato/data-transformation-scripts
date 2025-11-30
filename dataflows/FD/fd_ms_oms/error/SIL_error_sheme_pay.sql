/*
   Заполнение таблицы ошибок загрузки фактов err_inv_sheme_pay_fs
   Версия: 1
   Дата: 25.04.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

-- truncate table err_inv_sheme_pay_fs;

insert into err_inv_sheme_pay_fs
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
select s.record_crit_id,
       s.ksg_kpg_id,
       s.crit_id,
       s.master_person_id,
       s.region_cd,
       s.period_cd,
       s.insert_dttm,
       s.update_dttm
  from w_inv_sheme_pay_fs as s
 where not exists (select 1
                     from w_inv_sheme_pay_fs as crt
                          join dds.ksg_kpg as ksg on (ksg.id = crt.ksg_kpg_id)
                          join w_inv_mcare_f as m on (m.sl_id = ksg.sl_id)
                          join w_nsi_v024_d as v024 on (crt.crit_id = v024.id
                                                    and m.day_dt between v024.start_dt and v024.end_dt)
                    where crt.record_crit_id = s.record_crit_id)
;
