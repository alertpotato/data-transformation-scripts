/*
   Наполнение витрины w_inv_mservice_dm - Универсальная мультисфера по услугам
   Версия: 1
   Дата: 11.04.2024
   Автор: Борисенко Ю.Б.
   Изменения:
      версия: 2.0 - 15.04.2024 - Богословский О. - адаптация для работы в DAG
      версия: 3.0 - 04.06.2024 - Земсков С. - KMP-3334 - Добавить регионы и округа в витрины
      версия: 4.0 - 13.06.2024 - Земсков С. - KMP-3090 - Добавить признак тромболизиса  в витрины
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;

truncate table w_inv_mservice_dm;

insert into w_inv_mservice_dm
(  year,
   month,
   mo_okrug_name,
   region_mo_cd,
   region_mo_name,
   lpu_okrug_name,
   region_lpu_cd,
   region_lpu_name,
   smo_okrug_name,
   region_smo_cd,
   region_smo_name,
   lpu,
   lpu_name,
   ---
   idserv,
   profil,
   profil_name,
   vid_vme,
   vid_vme_name,
   code_usl,
   det,
   disclaimer_flg,
   date_in,
   date_out,
   ---
   w,
   age,
   ds,
   mkb10_short_name,
   kol_usl,
   tarif,
   sumv_usl,
   prvs,
   specialty_name,
   npl,
   id_person,
   sl_id,
   oplata,
   sump,
   ---
   onkogem_flg,
   vmp_flg,
   trombolisis_flg,
   usl_ok,
   datasource
)
select left(mser.period, 4) as year,
       substr(mser.period, 6, 2) as month,
       mo.okrug_name as mo_okrug_name,
       mo.region_cd as region_mo_cd,
       mo.region_name as region_mo_name,
       lpu.okrug_name as lpu_okrug_name,           -- KMP-3334
       lpu.region_cd as region_lpu_cd,
       lpu.region_name as region_lpu_name,
       smo.okrug_name as smo_okrug_name,            -- KMP-3334
       smo.region_cd as smo_region_cd,
       smo.region_name as smo_region_name,
       lpu.lpu_cd as lpu,
       lpu.lpu_short_name as lpu_name,
       ---
       mser.usl_record_id as idserv,
       v002.business_key as profil,
       v002.mcare_profile_name as profil_name,
       v001.business_key as vid_vme,
       v001.mservise_name as vid_vme_name,
       v001.cd as code_usl,
       mser.det_flg as det,
       mser.disclaimer_flg,
       mser.start_dt as date_in,
       mser.end_dt as date_out,
       ---
       mp.gender as w,
       coalesce(date_part ('year', (age(mser.day_dt, mp.birth_dt - 1))), -999) as age,
       coalesce(mser.mkb10_cd, '-') as ds,
       coalesce(left(mser.mkb10_cd, 3), '---') as mkb10_short_name,
       coalesce(mser.qty_usl, 0.0) as kol_usl,
       coalesce(mser.tarif_usl, 0.0) as tarif,
       mser.sumv_usl,
       v021.business_key as prvs,
       v021.specialty_name,
       coalesce(mser.scope_usl, 0) as npl,
       mser.master_person_id as id_person,
       mser.sl_id,
       mcr.oplata_cd as oplata,
       mcr.sump,
       ---
       case
          when mcr.mkb10_cd between 'C81' and 'C96' then 'Y'
          else 'N'
       end as onkogem_flg,                         -- KMP-3334
       case
          when mcr.v008_cd = 32 then 'Y'
          else 'N'
       end as vmp_flg,                             -- KMP-3334
       case
          when (v006.business_key = 4) and (mser.day_dt >= '2023-01-01'::date) and (mser.tarif_usl >= 36000) then 'Y'
          else 'N'
       end as trombolisis_flg,                     -- KMP-3090
       v006.name as usl_ok,                        -- KMP-3334
       'w_inv_mservice_f, w_inv_mcare_f' as datasource
  from w_inv_mservice_f as mser
       join w_inv_mcare_f as mcr on (mcr.sl_id = mser.sl_id)
       join w_mo_d as mo on (mser.mo_w_id = mo.w_id)
       join w_smo_d as smo on (mser.smo_w_id = smo.w_id)
       join w_lpu_d as lpu on (mser.lpu_w_id = lpu.w_id)
       join w_mperson_d as mp on (mser.master_person_w_id = mp.w_id)
       join w_nsi_v002_d as v002 on (mser.v002_w_id = v002.w_id)
       join w_nsi_v001_d as v001 on (mser.v001_w_id = v001.w_id)
       join w_nsi_v021_d as v021 on (mser.v021_w_id = v021.w_id)
       join w_nsi_v006_d as v006 on (mcr.v006_w_id = v006.w_id)
;


analyze w_inv_mservice_dm;
