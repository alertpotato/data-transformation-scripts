/*
   Заполнение витрины w_inv_universal_mservice_onko_dm - Универсальная витрина по онкологическим услугам
   Версия: 1
   Дата: 09.04.2024
   Автор: Борисенко Ю.
   Изменения:
      версия: 2.0 - 23.04.2024 - Богословский О. - адаптация для работы в DAG
      версия: 3.0 - 05.06.2024 - Земсков С., Богословский О. - KMP-3334 - Добавить регионы и округа в витрины
      версия: 4.0 - 12.07.2024 - Земсков С. - KMP-3943 - добавить поле sl_id в витрину w_inv_universal_mservice_onko_dm
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;

truncate table w_inv_universal_mservice_onko_dm;

insert into w_inv_universal_mservice_onko_dm
(
   period,
   mo_okrug_name,
   region_mo_cd,
   region_mo_name,
   lpu_okrug_name,
   region_lpu_cd,
   region_lpu_name,
   smo_okrug_name,
   region_smo_cd,
   region_smo_name,
   ---
   lpu,
   lpu_name,
   master_person_id,
   sl_id,
   usl_id,
   usl_ok_cd,
   usl_ok_name,
   ---
   w,
   age,
   dr,
   usl_tip,
   hir_tip,
   lek_tip_l,
   lek_tip_v,
   luch_tip,
   lek_pr,
   qty_sh,
   pptr,
   ---
   ds_osn,
   onkogem_flg,
   vmp_flg,
   datasource
)
with mcf as
(
   select wcmf.sl_id,
          count(distinct wcmf.v024_cd) as qty_sh,
          string_agg(distinct wcmf.v024_cd, ';') as v024_cd
     from w_cpp_mcf_f as wcmf
    where wcmf.v024_cd != '-1'
    group by wcmf.sl_id
)
select usl.period,
       mo.okrug_name as mo_okrug_name,
       mo.region_cd as region_mo_cd,
       mo.region_name as region_mo_name,
       lpu.okrug_name as lpu_okrug_name,           -- KMP-3433
       lpu.region_cd as region_lpu_cd,
       lpu.region_name as region_lpu_name,
       smo.okrug_name as smo_okrug_name,           -- KMP-3433
       smo.region_cd as region_smo_cd,
       smo.region_name as region_smo_name,
       ---
       lpu.lpu_cd as lpu,
       lpu.lpu_short_name as lpu_name,
       mp.mperson_id as master_person_id,
       usl.sl_id,                                  -- KMP-3943
       usl.onk_usl_id as usl_id,
       v006.business_key as usl_ok_cd,             -- Код условия оказания МП
       v006.name as usl_ok_name,                   -- Наименование условия оказания МП
       ---
       mp.gender as w,
       date_part('year', (age(mcr_o.day_dt, mp.birth_dt - 1))) as age,
       mp.birth_year as dr,
       n013.name as usl_tip,                       -- Тип услуги
       n014.name as hir_tip,                       -- Тип хирургического лечения varchar
       n015.name as lek_tip_l,                     -- Линия лекарственной терапии
       n016.name as lek_tip_v,                     -- Цикл лекарственной терапии
       n017.name as luch_tip,                      -- Тип лучевой терапии
       mcf.v024_cd as lek_pr,                      -- Код классификационного критерия/схемы лечения
       mcf.qty_sh as qty_sh,
       usl.pptr_flg as pptr,                       -- Признак проведения профилактики тошноты и рвотного рефлекса
       ---
       mcr.ds_osn,                                 -- KMP-3433
       case
          when mcr_o.mkb10_cd between 'C81' and 'C96' then 'Y'
          else 'N'
       end as onkogem_flg,                         -- KMP-3433
       case
          when mcr_o.v008_cd = 32 then 'Y'
          else 'N'
       end as vmp_flg,                             -- KMP-3433
       'w_inv_mservice_onko_f,w_inv_mcare_onko_f'
  from w_inv_mservice_onko_f as usl
       join w_inv_mcare_f as mcr on (mcr.sl_id = usl.sl_id)
       join w_inv_mcare_onko_f as mcr_o on (mcr_o.o_sl_id = usl.onk_sl_id)
       join w_smo_d as smo on (smo.w_id = usl.smo_w_id)
       join w_mo_d as mo on (usl.mo_w_id = mo.w_id)
       join w_lpu_d as lpu on (lpu.w_id = usl.smo_w_id)
       join w_mperson_d as mp on (mp.w_id = usl.master_person_w_id)
       join w_nsi_v006_d as v006 on (mcr_o.v006_w_id = v006.w_id)
       join w_nsi_n013_d as n013 on (usl.n013_w_id = n013.w_id)
       join w_nsi_n014_d as n014 on (usl.n014_w_id = n014.w_id)
       join w_nsi_n015_d as n015 on (usl.n015_w_id = n015.w_id)
       join w_nsi_n016_d as n016 on (usl.n016_w_id = n016.w_id)
       join w_nsi_n017_d as n017 on (usl.n017_w_id = n017.w_id)
       join mcf on (usl.sl_id = mcf.sl_id)
;


analyze w_inv_universal_mservice_onko_dm;
