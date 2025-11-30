/*
   Заполнение таблицы ошибок загрузки фактов err_inv_sanction_fs
   Версия: 1
   Дата: 08.04.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

insert into err_inv_sanction_fs
(
   sanction_id,
   z_sl_id,
   s_code,
   s_sum,
   s_tip_id,
   sl_id,
   s_osn_id,
   act_dt,
   num_act,
   s_com,
   s_ist_cd,
   straf,
   region_cd,
   period_cd,
   insert_dttm,
   update_dttm
)
select sanction_id,
       z_sl_id,
       s_code,
       s_sum,
       s_tip_id,
       sl_id,
       s_osn_id,
       act_dt,
       num_act,
       s_com,
       s_ist_cd,
       straf,
       region_cd,
       period_cd,
       insert_dttm,
       update_dttm
  from w_inv_sanction_fs as s
 where not exists (select 1
                     from w_inv_sanction_fs as san
                          join w_day_d as dt on (san.act_dt = dt.day_dt)
                          join w_nsi_f006_d as f006 on (f006.id = san.s_tip_id
                                                    and san.act_dt between f006.start_dt and f006.end_dt)
                          join w_nsi_f014_d as f014 on (f014.id = san.s_osn_id
                                                    and san.act_dt between f014.start_dt and f014.end_dt)
                          join (
                                select distinct z_sl_id,
                                       smo_w_id,
                                       smo_id,
                                       smo_cd,
                                       mo_w_id,
                                       mo_id,
                                       mo_cd,
                                       lpu_w_id,
                                       lpu_id,
                                       lpu_cd
                                  from w_inv_mcare_f as mcr
                               ) as org on (san.z_sl_id = org.z_sl_id)
                    where san.sanction_id = s.sanction_id
                      and san.period_cd is not null)
;
