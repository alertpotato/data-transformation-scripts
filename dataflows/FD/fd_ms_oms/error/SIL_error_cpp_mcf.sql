/*
   Заполнение таблицы ошибок загрузки фактов из w_cpp_mcf_fs
   Версия: 1
   Дата: 28.02.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

insert into err_cpp_mcf_fs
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
select s.sl_id,
       s.z_sl_id,
       s.period_cd,
       s.onk_usl_id,
       s.inj_dt,
       s.oplata_cd,
       s.master_person_id,
       s.regnum_id,
       s.o_sheme_cd,
       s.lpu_id,
       s.mkb_id,
       s.usl_ok_id,
       s.insert_dttm,
       s.update_dttm
  from w_cpp_mcf_fs as s
 where not exists (select 1
                     from w_cpp_mcf_fs as lek
                          join w_day_d as dt on (dt.day_dt = lek.inj_dt)
                          join w_mperson_d mp on (lek.master_person_id = mp.mperson_id
                                              and lek.inj_dt between mp.start_dt and mp.end_dt)
                          join w_nsi_n020_d as n020 on (n020.id = lek.regnum_id
                                                    and lek.inj_dt between n020.start_dt and n020.end_dt)
                          join w_nsi_v024_d as v024 on (v024.business_key  = lek.o_sheme_cd
                                                    and lek.inj_dt between v024.start_dt and v024.end_dt)
                          join w_lpu_d as lpu on (lpu.lpu_id = lek.lpu_id
                                              and lek.inj_dt between lpu.start_dt and lpu.end_dt)
                          join w_nsi_mkb10_d as mkb on (mkb.id = lek.mkb_id
                                                    and lek.inj_dt between mkb.start_dt and mkb.end_dt)
                          join w_nsi_v006_d as v006 on (lek.usl_ok_id = v006.id
                                                    and lek.inj_dt between v006.start_dt and v006.end_dt)
 where lek.sl_id = s.sl_id)
;
