/*
   Заполнение таблицы ошибок загрузки фактов из err_inv_mservice_fs
   Версия: 1
   Дата: 20.02.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;

insert into err_inv_mservice_fs
(
   usl_record_id,
   usl_id,
   usl_cd,
   period_cd,
   master_person_id,
   region_cd,
   centr_usl_id,
   sl_id,
   serv_b_id,
   usl_level_cd,
   p_otk_flg,
   npl_cd,
   kol_usl,
   det_flg,
   tarif,
   sumv_usl,
   in_dt,
   out_dt,
   vid_vme_id,
   profil_id,
   prvs_id,
   lpu_id,
   ds_id,
   comentu,
   insert_dttm,
   update_dttm
)
select s.usl_record_id,
       s.usl_id,
       s.usl_cd,
       s.period_cd,
       s.master_person_id,
       s.region_cd,
       s.centr_usl_id,
       s.sl_id,
       s.serv_b_id,
       s.usl_level_cd,
       s.p_otk_flg,
       s.npl_cd,
       s.kol_usl,
       s.det_flg,
       s.tarif,
       s.sumv_usl,
       s.in_dt,
       s.out_dt,
       s.vid_vme_id,
       s.profil_id,
       s.prvs_id,
       s.lpu_id,
       s.ds_id,
       s.comentu,
       s.insert_dttm,
       s.update_dttm
  from w_inv_mservice_fs as s
 where not exists (select 1
                     from w_inv_mservice_fs as usl
                          join w_day_d dt on (dt.day_dt = usl.out_dt)
                          join w_inv_mcare_f as mc on (mc.sl_id = usl.sl_id)
                          join w_nsi_v001_d as v001 on (usl.vid_vme_id = v001.id
                                                    and usl.out_dt between v001.start_dt and v001.end_dt)
                          join w_nsi_v021_d as v021 on (usl.prvs_id = v021.id
                                                    and usl.out_dt between v021.start_dt and v021.end_dt)
                          join w_lpu_d as lpu on (usl.lpu_id = lpu.lpu_id
                                              and usl.out_dt between lpu.start_dt and lpu.end_dt)
                          join w_mo_d as mo on (mo.mo_id = mc.mo_id
                                            and usl.out_dt between mo.start_dt and mo.end_dt)
                    where usl.usl_record_id = s.usl_record_id)
;
