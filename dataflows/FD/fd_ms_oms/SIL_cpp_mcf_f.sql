/*
   Заполнение таблицы фактов ПЛС
   Версия: 3
   Дата: 15.01.2024
   Автор: Богословский О.
   Изменения:
      Версия: 4.0 - 28.02.2024 - Богословский О. - инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;


truncate table w_cpp_mcf_sl_id_tmp;


insert into w_cpp_mcf_sl_id_tmp
(
   sl_id,
   insert_dttm
)
select f.sl_id,
       f.insert_dttm
  from w_cpp_mcf_f as f
 where exists (select 1
                 from w_cpp_mcf_fs as s
                where s.sl_id = f.sl_id);


analyze w_cpp_mcf_sl_id_tmp;


---


delete from w_cpp_mcf_f as f
 where exists (select 1
                 from w_cpp_mcf_sl_id_tmp as t
                where t.sl_id = f.sl_id);


analyze w_cpp_mcf_f;


---


insert into w_cpp_mcf_f
(
  period,
  dt_id,
  day_dt,
  ---
  z_sl_id,
  sl_id,
  onk_usl_id,
  ---
  master_person_w_id,
  master_person_id,
  master_person_enp_hash,
  ---
  lpu_w_id,
  lpu_id,
  lpu_cd,
  mkb10_w_id,
  mkb10_id,
  mkb10_cd,
  ---
  v024_w_id,
  v024_id,
  v024_cd,
  scheme_name,
  n020_w_id,
  n020_id,
  n020_cd,
  ---
  v006_w_id,
  v006_id,
  v006_cd,
  oplata_cd,
  start_dt,
  end_dt,
  active_flg,
  deleted_flg,
  datasource
)
select to_date(lek.period_cd::varchar(6) || '01', 'yyyymmdd')::varchar(10),
       dt.dt_id,
       lek.inj_dt as day_dt,                 -- Дата введения лекарственного препарата
       ---
       lek.z_sl_id,
       lek.sl_id,
       lek.onk_usl_id,
       ---
       mp.w_id as master_person_w_id,
       mp.mperson_id as master_person_id,
       mp.enp_hash as master_person_enp_hash,
       ---
       lpu.w_id as lpu_w_id,
       lpu.lpu_id,
       lpu.lpu_cd,
       mkb.w_id as mkb10_w_id,
       mkb.id as mkb10_id,
       mkb.cd as mkb10_cd,
       ---
       v024.w_id as v024_w_id,
       v024.id as v024_id,
       v024.business_key as v024_cd,
       v024.name as scheme_name,
       n020.w_id as n020_w_id,
       n020.id as n020_id,
       n020.business_key as n020_cd,
       ---
       v006.w_id as v006_w_id,                   -- условия оказания
       v006.id as v006_id,
       v006.business_key as v006_cd,
       lek.oplata_cd,                            -- Оплата случая оказания медпомощи: 0 – не принято решение об оплате, 1 – полная, 2 – полный отказ, 3 – частичный отказ.
       lek.inj_dt as start_dt,
       lek.inj_dt as end_dt,
       'Y',
       'N',
       'dma_calc.w_cpp_mcf_fs'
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
;


analyze w_cpp_mcf_f;
