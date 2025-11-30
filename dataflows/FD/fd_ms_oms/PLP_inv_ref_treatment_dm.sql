/*
   Наполнение витрины w_inv_ref_treatment_dm - Направление на лечение
   Версия: 1
   Дата: 22.03.2024
   Автор: Борисенко Ю
   Изменения:
      версия: 2.0 - 09.04.2024 - Богословский О. - адаптация для работы в DAG
      версия: 3.0 - 31.05.2024 - Земсков С. - KMP-3334 - Добавить регионы и округа в витрины
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;

truncate table w_inv_ref_treatment_dm;

insert into w_inv_ref_treatment_dm
(
   period,
   napr_date,
   smo_okrug_name,
   smo_region_cd,
   smo_region_name,
   mo_okrug_name,
   mo_region_cd,
   mo_region_name,
   napr_mo_cd,
   napr_mo_name,
   napr_region_cd,
   napr_mo_region_name,
   from_subject_cd,
   from_subject_name,
   lpu_okrug_name,
   to_subject_cd,
   to_subject_name,
   ---
   napr_v,
   met_issl,
   napr_usl,
   usl_name,
   sl_id,
   usl_ok_cd,
   usl_ok,
   vmp_flg,
   onkogem_flg,
   master_person_id,
   w,
   age,
   dr
)
select rt.period,
       rt.day_dt as napr_date,                  -- Дата направления
       smo.okrug_name as smo_okrug_name,        -- KMP-3334
       smo.region_cd as smo_region_cd,
       smo.region_name as smo_region_name,
       mo.okrug_name as mo_okrug_name,
       mo.region_cd as mo_region_cd,            -- KMP-3334
       mo.region_name as mo_region_name,        -- KMP-3334
       from_lpu.lpu_cd as napr_mo_cd,
       from_lpu.lpu_short_name as napr_mo_name,
       from_lpu.region_cd as napr_region_cd,
       from_lpu.region_name as napr_mo_region_name,
       lpu.region_cd as from_subject_cd,
       lpu.region_name as from_subject_name,
       lpu.okrug_name as lpu_okrug_name,        -- KMP-3334
       to_lpu.region_cd as to_subject_cd,
       to_lpu.region_name as to_subject_name,
       --
       v028.name as napr_v,                     -- Наименование вида направления
       v029.name as met_issl,                   -- Название метода диагностического исследования
       v001.cd as napr_usl,                     -- Медицинская услуга - код
       v001.mservise_name as usl_name,          -- Наименование медицинской услуги
       mcr.sl_id,
       v006.business_key as usl_ok_cd,          -- Код условия оказания МП
       v006.name as usl_ok,                     -- Наименование условия оказания МП
       case
          when mcr.v008_cd = 32 then 'Y'
          else 'N'
       end as vmp_flg,                          --  KMP-3334
       case
          when mcr.mkb10_cd between 'C81' and 'C96' then 'Y'
          else 'N'
       end as onkogem_flg,                      --  KMP-3334
       mp.mperson_id as master_person_id,
       mp.gender as w,
       date_part('year', (age(mcr.day_dt, mp.birth_dt - 1))) as age,
       mp.birth_year as dr
  from w_inv_ref_treatment_f as rt
       join w_inv_mcare_f as mcr on (rt.sl_id = mcr.sl_id)
       join w_nsi_mkb10_d as mkb on (mcr.mkb10_w_id = mkb.w_id)
       join w_mperson_d as mp on (mp.w_id = mcr.master_person_w_id)
       join w_nsi_v006_d as v006 on (mcr.v006_w_id = v006.w_id)
       join w_nsi_v028_d as v028 on (rt.v028_w_id = v028.w_id)
       join w_nsi_v029_d as v029 on (rt.v029_w_id = v029.w_id)
       join w_nsi_v001_d as v001 on (rt.v001_w_id = v001.w_id)
       join w_mo_d as mo on (mo.w_id = rt.mo_w_id)
       join w_smo_d as smo on (smo.w_id = mcr.smo_w_id)
       join w_lpu_d as from_lpu on (from_lpu.w_id = rt.to_lpu_w_id)
       join w_lpu_d as to_lpu on (to_lpu.w_id = rt.mo_w_id)
       join w_lpu_d as lpu on (lpu.w_id = mcr.mo_w_id)
 where ((mcr.mkb10_cd between 'C00' and 'C97.9')
    or (mcr.mkb10_cd between 'D00' and 'D09.9')
    or (mcr.mkb10_cd between 'D45' and 'D47.9'))
   and mcr.suspected_onk_flg = 'Y'
;


analyze w_inv_ref_treatment_dm;
