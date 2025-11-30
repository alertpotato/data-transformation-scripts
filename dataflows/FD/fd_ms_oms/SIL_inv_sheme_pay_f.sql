/*
   Заполнение таблицы фактов w_inv_sheme_pay_f - Оплачиваемая схема медицинской помощи
   Версия: 1
   Дата: 25.04.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;


truncate table w_record_crit_id_tmp;


insert into w_record_crit_id_tmp
(
   record_crit_id,
   insert_dttm
)
select f.record_crit_id,
       f.insert_dttm
  from w_inv_sheme_pay_f as f
 where exists (select 1
                 from w_inv_sheme_pay_fs as s
                where s.record_crit_id = f.record_crit_id);


analyze w_record_crit_id_tmp;


---


delete from w_inv_sheme_pay_f as f
 where exists (select 1
                 from w_record_crit_id_tmp as t
                where t.record_crit_id = f.record_crit_id);


analyze w_inv_sheme_pay_f;


---


insert into w_inv_sheme_pay_f
(
   record_crit_id,
   period,
   dt_id,
   day_dt,
   master_person_w_id,
   master_person_id,
   master_person_enp_hash,
   smo_region_cd,
   smo_w_id,
   smo_id,
   smo_cd,
   lpu_region_cd,
   lpu_w_id,
   lpu_id,
   lpu_cd,
   mo_region_cd,
   mo_w_id,
   mo_id,
   mo_cd,
   sl_id,            -- Идентификатор случая
   o_sl_id,          -- Идентификатор онко-случая
   mkb10_w_id,
   mkb10_id,
   mkb10_cd,
   v024_w_id,
   v024_id,          -- Справочник классификационных критериев (схем лекарственной терапии)
   v024_cd,
   start_dt,
   end_dt,
   active_flg,
   deleted_flg,
   insert_dttm,
   datasource
)
select crt.record_crit_id,
       m.period,
       m.dt_id,
       m.day_dt,
       m.master_person_w_id,
       m.master_person_id,
       m.master_person_enp_hash,
       m.smo_region_cd,
       m.smo_w_id,
       m.smo_id,
       m.smo_cd,
       m.lpu_region_cd,
       m.lpu_w_id,
       m.lpu_id,
       m.lpu_cd,
       m.mo_region_cd,
       m.mo_w_id,
       m.mo_id,
       m.mo_cd,
       m.sl_id,
       m.o_sl_id,
       mkb10_w_id,
       mkb10_id,
       mkb10_cd,
       v024.w_id,
       v024.id,
       v024.business_key,
       m.start_dt,
       m.end_dt,
       'Y' as active_flg,
       'N' as deleted_flg,
       coalesce(stmp.insert_dttm, localtimestamp) as insert_dttm,
       'dds.ksg_kpg_crit,dds.ksg_kpg' as datasource
  from w_inv_sheme_pay_fs as crt
       left join w_record_crit_id_tmp as stmp on (stmp.record_crit_id = crt.record_crit_id)
       join dds.ksg_kpg as ksg on (ksg.id = crt.ksg_kpg_id)
       join w_inv_mcare_f as m on (m.sl_id = ksg.sl_id)
       join w_nsi_v024_d as v024 on (crt.crit_id = v024.id
                                 and m.day_dt between v024.start_dt and v024.end_dt)
;


analyze w_inv_sheme_pay_f;
