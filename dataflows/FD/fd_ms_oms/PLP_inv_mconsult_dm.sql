/*
   Наполнение витрины w_inv_mconsult_dm - Проведение консилиума (консультаций)
   Версия: 1
   Дата: 22.03.2024
   Автор: Борисенко Ю.
   Изменения:
      версия: 2.0 - 08.04.2024 - Богословский О. - адаптация для работы в DAG
      версия: 3.0 - 25.06.2024 - Богословский О. - KMP-3741 - Добавить округа в витрину по консилиумам - анализ и доработка
      версия: 4.0 - 18.07.2024 - Земсков С. - KMP-3997 - добавить 2 поля в витрину w_inv_mconsult_dm
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;

truncate table w_inv_mconsult_dm;

insert into w_inv_mconsult_dm
(
   period,
   smo_okrug_name,
   smo_region_cd,
   smo_region_name,
   mo_okrug_name,
   mo_region_cd,
   mo_region_name,
   lpu_okrug_name,
   lpu_region_cd,
   lpu_region_name,
   master_person_id,
   w,
   dr,
   age,
   mkb_cd_short,
   ds1,
   ds1_name,
   dt_cons,
   pr_cons,
   pr_cons_name,
   usl_ok_cd,
   usl_ok,
   sl_id,
   first_onko_flg,
   onkogem_flg,
   vmp_flg,
   qty_cons
)
select mcr.period,
       smo.okrug_name as smo_okrug_name,
       smo.region_cd as smo_region_cd,
       smo.region_name as smo_region_name,
       mo.okrug_name as mo_okrug_name,
       mo.region_cd as mo_region_cd,
       mo.region_name as mo_region_name,
       lpu.okrug_name as lpu_okrug_name,
       lpu.region_cd as lpu_region_cd,
       lpu.region_name as lpu_region_name,
       mp.mperson_id as master_person_id,
       mp.gender as w,
       mp.birth_year as dr,
       date_part('year', (age(mcr.day_dt, mp.birth_dt - 1))) as age, -- Возраст пациента на момент оказания МП
       left(mcr.mkb10_cd, 3) as mkb_cd_short,
       mkb.cd as ds1,                           -- Диагноз основной mcare
       mkb.name as ds1_name,                    -- Наименование диагноза основного (МКБ-10)
       cons.day_dt as dt_cons,
       cons.cons_id as pr_cons,
       cons.cons_name as pr_cons_name,
       v006.business_key as usl_ok_cd,          -- Код условия оказания МП
       v006.name as usl_ok,                     -- Наименование вида условия оказания МП медицинской помощи
       cons.sl_id,
       case mcr.v027_id
          when 2 then 'Y'
          else 'N'
       end as first_onko_flg,                   -- Впервые в жизни установленное хроническое заболевание
       -- KMP-3997 ---
       case
          when mcr.mkb10_cd between 'C81' and 'C96' then 'Y'
          else 'N'
       end as onkogem_flg,
       case
          when mcr.v008_cd = 32 then 'Y'
          else 'N'
       end as vmp_flg,
       ---
       count(cons.cons_id) filter (where cons.cons_id is not null) as qty_cons -- количество консультаций
  from w_inv_mconsult_f as cons
       join w_inv_mcare_f as mcr on (cons.sl_id = mcr.sl_id)
       join w_nsi_v006_d as v006 on (mcr.v006_w_id = v006.w_id)
       join w_mperson_d as mp on (mp.w_id = mcr.master_person_w_id)
       join w_nsi_mkb10_d as mkb on (mcr.mkb10_w_id = mkb.w_id)
       join w_mo_d as mo on (mo.w_id = mcr.mo_w_id)
       join w_smo_d as smo on (smo.w_id = mcr.smo_w_id)
       join w_lpu_d as lpu on (lpu.w_id = mcr.lpu_w_id)
 where ((mcr.mkb10_cd between 'C00' and 'C97.9')
    or (mcr.mkb10_cd between 'D00' and 'D09.9')
    or (mcr.mkb10_cd between 'D45' and 'D47.9'))
   and mcr.reab_flg != '1'
 group by mcr.period,
          smo.okrug_name,
          smo.region_cd,
          smo.region_name,
          mo.okrug_name,
          mo.region_cd,
          mo.region_name,
          lpu.okrug_name,
          lpu.region_cd,
          lpu.region_name,
          mp.mperson_id,
          mp.gender,
          mp.birth_year,
          date_part('year', (age(mcr.day_dt, mp.birth_dt - 1))),
          left(mcr.mkb10_cd, 3),
          mkb.cd,
          mkb.name,
          cons.day_dt,
          cons.cons_id,
          cons.cons_name,
          v006.business_key,
          v006.name,
          cons.sl_id,
          case mcr.v027_id
             when 2 then 'Y'
             else 'N'
          end,
          -- KMP-3997 ---
          case
             when mcr.mkb10_cd between 'C81' and 'C96' then 'Y'
             else 'N'
          end,
          case
             when mcr.v008_cd = 32 then 'Y'
             else 'N'
          end;


analyze w_inv_mconsult_dm;
