/*
   Наполнение витрины w_inv_mcare_intro_dm - Оказание медицинской помощи. Оплачиваемая и примененная схемы медицинской помощи
   Версия: 1
   Дата: 18.04.2024
   Автор: Борисенко Ю.
   Изменения:
      версия: 2.0 - 25.04.2024 - Богословский О. - адаптация для работы в DAG
      версия: 3.0 - 29.05.2024 - Борисенко Ю. - KMP-3237 - Доработка витрины w_inv_mcare_intro_dm для отчетных форм
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;

truncate table w_inv_mcare_intro_dm;

insert into w_inv_mcare_intro_dm
(
   period,
   mo_okrug_name,
   mo_region_cd,
   mo_region_name,
   smo_okrug_name,
   smo_region_cd,
   smo_region_name,
   lpu_okrug_name,
   lpu_region_cd,
   lpu_region_name,
   lpu_cd,
   lpu_short_name,
   master_person_id,
   day_dt,
   sl_id,
   z_sl_id,
   gender,
   age,
   reason_name,
   mkb10_cd,
   ksg_cd,
   stage_cd,
   metastasis_flg,
   sum_m,
   vmp_tal_flg,
   usl_tip_onko,
   crit_cd,
   crit_name,
   crit_type,
   lek_cd,
   lek_name,
   lek_type,
   usl_ok_cd,
   usl_ok_name,
   det_flg,
   datasource
)
with crit as
(
   select spay.sl_id,
          string_agg(distinct v024.business_key, '_;') as crit_cd,
          string_agg(distinct v024.name, '_;') as crit_name,
          string_agg(distinct v024.intro_type, '_;') as crit_type
     from w_inv_sheme_pay_f as spay
          left join w_nsi_v024_d as v024 on (spay.v024_w_id = v024.w_id)
    where v024.business_key like 'sh%'
      and v024.business_key not like 'sh9%'
    group by spay.sl_id
),
lek as
(   select msf.sl_id,
           string_agg(distinct v024.business_key, '_;') as lek_cd,
           string_agg(distinct v024.name, '_;') as lek_name,
           string_agg(distinct v024.intro_type, '_;') as lek_type
      from w_cpp_mcf_f as msf
           join w_nsi_v024_d as v024 on (msf.v024_w_id = v024.w_id)
     where v024.business_key like 'sh%'
       and v024.business_key not like 'sh9%'
     group by msf.sl_id
),
mser as
(
   select mser.sl_id,
          string_agg(distinct n013.name, ';') as usl_tip_onko
     from w_inv_mservice_onko_f as mser
          join w_nsi_n013_d as n013 on (mser.n013_w_id = n013.w_id)
    group by mser.sl_id
)
select m.period,
       mo.okrug_name as mo_okrug_name,
       mo.region_cd as mo_region_cd,
       mo.region_name as mo_region_name,
       smo.okrug_name as smo_okrug_name,
       smo.region_cd as smo_region_cd,
       smo.region_name as smo_region_name,
       lpu.okrug_name as lpu_okrug_name,
       lpu.region_cd as lpu_region_cd,
       lpu.region_name as lpu_region_name,
       lpu.lpu_cd,
       lpu.lpu_short_name,
       m.master_person_id,
       m.day_dt,
       m.sl_id,
       m.z_sl_id,
       mp.gender,
       coalesce(date_part('year', age(m.day_dt, mp.birth_dt - 1)), -999) as age,
       n018.name as reason_name,             -- Классификатор поводов обращения
       m.mkb10_cd,
       m.ksg_cd,
       n002.stage_cd,                        -- Классификатор стадий заболевания
       m.metastasis_flg,                     -- Признак выявления отдалённых метастазов
       m.sum_m,                              -- Стоимость случая, выставленная к оплате
       case
          when m.v018_id > 0 then 'Y'
          else 'N'
       end as vmp_tal_flg,
       mser.usl_tip_onko,
       crit.crit_cd,
       crit.crit_name,
       crit.crit_type,
       lek.lek_cd,
       lek.lek_name,
       lek.lek_type,
       v006.business_key as usl_ok_cd,
       v006.name as usl_ok_name,
       m.det_flg,
       'w_inv_mcare_onko_f,w_cpp_mcf_f,w_inv_sheme_pay_f'
  from w_inv_mcare_onko_f as m
       join w_nsi_n002_d as n002 on (m.n002_w_id = n002.w_id)
       join w_nsi_n018_d as n018 on (m.n018_w_id = n018.w_id)
       join w_smo_d as smo on (m.smo_w_id = smo.w_id)
       join w_mo_d as mo on (m.mo_w_id = mo.w_id)
       join w_lpu_d as lpu on (m.lpu_w_id = lpu.w_id)
       join w_mperson_d as mp on (m.master_person_id = mp.mperson_id)
       join w_nsi_v006_d as v006 on (m.v006_w_id = v006.w_id)
       left join crit on (m.sl_id = crit.sl_id)
       left join lek on (m.sl_id = lek.sl_id)
       left join mser on (m.sl_id = mser.sl_id)
 where m.n013_id = 2
   and ((m.mkb10_cd between 'C00' and 'C80.9')
    or (m.mkb10_cd between 'D00' and 'D09.9')
    or (m.mkb10_cd between 'C97' and 'C97.9'))
;


analyze w_inv_mcare_intro_dm;
