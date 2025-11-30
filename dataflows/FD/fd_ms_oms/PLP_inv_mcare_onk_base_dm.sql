/*
   Витрина Онкобольные - Общие сведения
   Версия: 1
   Дата: 09.02.2024
   Автор: Борисенко Ю.Б.
   Изменение:
      версия: 2.0 - 26.02.2024 - Богословский О. - корректировка и адаптация к работе в потоке
      версия: 3.0 - 13.05.2024 - Борисенко Ю. - KMP-3086 Доработка витрины w_inv_mcare_onk_base_dm
*/

-- select localtimestamp;

set search_path to dma_oms, dma_pre_oms, dma_calc;

--- Пока - полный пересчет
truncate table w_inv_mcare_onk_base_dm;


insert into w_inv_mcare_onk_base_dm
(
   period,
   sch_period_year,
   sch_period_month,
   smo_region_cd,
   smo_region_name,
   smo_okrug_name,
   lpu_region_cd,
   lpu_region_name,
   lpu_okrug_name,
   region_cd,
   okrug_name,
   region_name,
   mo_cd,
   mo_short_name,
   gender,
   usl_ok,
   reason_name,
   tip_lech_name,
   stage,
   gr_mkb,
   vmp_smp,
   mkb_cd,
   age,
   pattern_name,
   ksg_cd,
   prinad,
   mtr_flg,
   qty_persons_lpt,
   kd,
   qty_sl,
   sum_sum_m,
   qty_z_sl
)
select mcr.period::date,
       extract(year from mcr.sch_period::date) as sch_period_year,      -- Год из шапки счёта
       extract(month from mcr.sch_period::date) as sch_period_month,    -- Месяц из шапки счёта
       smo.region_cd as smo_region_cd,
       smo.region_name as smo_region_name,
       smo.okrug_name as smo_okrug_name,
       lpu.region_cd as lpu_region_cd,
       lpu.region_name as lpu_region_name,
       lpu.okrug_name as lpu_okrug_name,
       mo.region_cd,
       mo.okrug_name,
       mo.region_name,
       mo.mo_cd,
       mo.mo_short_name,
       mp.gender as w,                  -- Пол пациента
       v006.name as usl_ok,             -- Условия оказания
       n018.name as reason_name,        -- Наименование повода обращения
       n013.name as tip_lech_name,      -- Классификатор типов лечения
       n002.stage_cd as stage,
       case
          when left(mcr.mkb10_cd, 3) in ('C81', 'C82', 'С83', 'C84', 'C85', 'C86', 'C87', 'C88', 'C89', 'C90', 'C91', 'C92', 'C93', 'C94', 'C95', 'C96') then 'онкогем'
          else 'онко'
       end as gr_mkb,
       case
          when mcr.v008_cd = '32' then 'ВМП'
          when mcr.v008_cd in ('3', '31', '33') then 'СМП'
          else 'Не применялось'
       end as vmp_smp,                  -- Признак применения СМП/ВМП
       left(mcr.mkb10_cd, 3) as mkb_cd,
       date_part('year', (age(mcr.day_dt, mp.birth_dt - 1))) as age, -- возраст пациента на момент оказания случая. Полный год наступает на следующий день после ДР
       v027.name as pattern_name,       -- Характер заболевания
       case
          when mcr.ksg_cd = '0' then null
          else mcr.ksg_cd
       end as ksg_cd,
       case
          when okfs.cd = '12' then 'ФГУ'
          when okfs.cd in ('13', '14') then 'СУБКТ'
          else 'Не гос.'
       end as prinad,
       case
          when smo.region_cd != lpu.region_cd then 'Y'
          else 'N'
       end as mtr_flg,
       count(mp.w_id) filter (where n013.id = 2) as qty_persons_lpt,    -- Посчитанное количество пациентов с противоопухолевой лекарственной терапией
       sum(mcr.sl_out_dt - mcr.sl_in_dt + 1) as kd,      -- Длительность случая
       count(mcr.sl_id) as qty_sl,                       -- Посчитанные случаи
       sum(mcr.sum_m) as sum_m,                          -- Стоимость случая, выставленная к оплате
       count(mcr.z_sl_id) as qty_z_sl
  from w_inv_mcare_f as mcr
       join w_mo_d as mo on (mcr.mo_w_id = mo.w_id)
       join w_smo_d as smo on (mcr.smo_w_id = smo.w_id)
       join w_lpu_d as lpu on (mcr.lpu_w_id = lpu.w_id)
       join w_mperson_d as mp on (mp.w_id = mcr.master_person_w_id)
       join w_nsi_v006_d as v006 on (mcr.v006_w_id = v006.w_id)
       join w_nsi_n002_d as n002 on (coalesce(mcr.n002_id, 0) = n002.id
                                 and mcr.day_dt between n002.start_dt and n002.end_dt)
       left join w_nsi_n018_d as n018 on (n018.w_id = mcr.n018_w_id)
       left join dds.nsi_f030 as f30 on (mo.mo_cd = f30.mo_cd
                                     and mcr.sl_out_dt between mo.start_dt and mo.end_dt)
       left join dds.nsi_okfs as okfs on (okfs.id = f30.okfs_id)
       left join w_nsi_v027_d as v027 on (v027.w_id = mcr.v027_w_id)
       join w_nsi_n013_d as n013 on (n013.id = mcr.n013_id)
 where (mcr.oplata_cd = any('{1}')
    or sump > 0.01::numeric)                       -- Код оплаты = полная оплата
   and mcr.v006_id in ('1', '2')                   -- условия оказания медицинской помощи: 1 = Стационар 2 = дневной стационар
   and ((mcr.mkb10_cd between 'C00' and 'C97.9')
    or (mcr.mkb10_cd between 'D00' and 'D09.9')
    or (mcr.mkb10_cd between 'D45' and 'D47.9'))
   and mcr.reab_flg != '1'                         -- Признак реабилитации не равен 1.
 group by mcr.period::date,
          extract(year from mcr.sch_period::date), -- Год из шапки счёта.
          extract(month from mcr.sch_period::date),-- numeric  Атрибут  Месяц
          smo.region_cd,
          smo.region_name,
          smo.okrug_name,
          lpu.region_cd,
          lpu.region_name,
          lpu.okrug_name,
          mo.region_cd,
          mo.okrug_name,
          mo.region_name,
          mo.mo_cd,
          mo.mo_short_name,
          mp.gender,
          v006.name,
          n018.name,
          n013.name,
          n002.stage_cd,
          case
             when left(mcr.mkb10_cd, 3) in ('C81', 'C82', 'С83', 'C84', 'C85', 'C86', 'C87', 'C88', 'C89', 'C90', 'C91', 'C92', 'C93', 'C94', 'C95', 'C96') then 'онкогем'
             else 'онко'
          end,
          case
             when mcr.v008_cd = '32' then 'ВМП'
             when mcr.v008_cd in ('3', '31', '33') then 'СМП'
             else 'Не применялось'
          end,
          left(mcr.mkb10_cd, 3),
          date_part('year', (age(mcr.day_dt, mp.birth_dt - 1))),
          v027.name,
          case
             when mcr.ksg_cd = '0' then null
             else mcr.ksg_cd
          end,
          case
             when okfs.cd = '12' then 'ФГУ'
             when okfs.cd in ('13', '14') then 'СУБКТ'
             else 'Не гос.'
          end,
          case
             when smo.region_cd != lpu.region_cd then 'Y'
             else 'N'
          end
;


analyze w_inv_mcare_onk_base_dm;
