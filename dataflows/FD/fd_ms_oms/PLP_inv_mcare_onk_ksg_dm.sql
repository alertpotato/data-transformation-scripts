/*
   Витрина Онкобольные - КСГ
   Версия: 1
   Дата: 09.02.2024
   Автор: Борисенко Ю.Б.
   Изменение:
      версия: 2.0 - 26.02.2024 - Богословский О. - корректировка и адаптация к работе в потоке
      версия: 3.0 - 30.05.2024 - Земсков С. - KMP-3356 - Доработка витрины w_inv_mcare_onk_ksg_dm - анализ требований
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;

truncate table w_inv_mcare_onk_ksg_dm;

insert into w_inv_mcare_onk_ksg_dm
(
   period,
   sch_period_year,
   sch_period_month,
   mo_okrug_name,
   mo_region_cd,
   mo_region_name,
   smo_okrug_name,
   smo_region_cd,
   smo_region_name,
   lpu_okrug_name,
   lpu_region_cd,
   lpu_region_name,
   ksg_cd,
   mtr_flg,
   age,
   day_gp,
   sum_all,
   qnt_sl,
   qnt_z_sl,
   qty_uniq_pers
)
select m.period::date,
       left(m.sch_period, 4)::integer as sch_period_year,            -- KMP-3356
       substring(m.sch_period, 6, 2)::integer as sch_period_month,   -- KMP-3356
       mo.okrug_name as mo_okrug_name,                               -- KMP-3356
       mo.region_cd as mo_region_cd,
       mo.region_name as mo_region_name,
       smo.okrug_name as smo_okrug_name,                             -- KMP-3356
       smo.region_cd as smo_region_cd,                               -- KMP-3356
       smo.region_name as smo_region_name,                           -- KMP-3356
       lpu.okrug_name as lpu_okrug_name,                             -- KMP-3356
       lpu.region_cd as lpu_region_cd,                               -- KMP-3356
       lpu.region_name as lpu_region_name,                           -- KMP-3356
       m.ksg_cd,
       case
          when lpu.region_cd != smo.region_cd then 'Y'
          else 'N'
       end::varchar(1) as mtr_flg,                                   -- KMP-3356
       m.age,                                                        -- KMP-3356
       sum(m.sl_out_dt - m.sl_in_dt + 1) as day_gp,
       sum(m.sum_m) as sum_all,
       count(m.sl_id) as qnt_sl,
       count(distinct m.z_sl_id) as qnt_z_sl,
       count(distinct m.master_person_id) as qty_uniq_pers
  from w_inv_mcare_f as m
       join w_mo_d as mo on (m.mo_w_id = mo.w_id)
       join w_smo_d as smo on (m.smo_w_id = smo.w_id)
       join w_lpu_d as lpu on (m.lpu_w_id = lpu.w_id)
 where m.oplata_cd = '1'            -- полная оплата
   and m.v006_id in ('1', '2')      -- условия оказания медицинской помощи: 1 - Круглосуточный стационар 2 - Дневной стационар
   and ((m.mkb10_cd between 'C00' and 'C97.9')
    or (m.mkb10_cd between 'D00' and 'D09.9')
    or (m.mkb10_cd between 'D45' and 'D47.9'))
   and m.reab_flg != '1'
   and (m.ksg_cd in (
                     'st08.001',
                     'st08.002',
                     'st08.003',
                     'st19.001',
                     'st19.002',
                     'st19.003',
                     'st19.004',
                     'st19.005',
                     'st19.006',
                     'st19.007',
                     'st19.008',
                     'st19.009',
                     'st19.010',
                     'st19.011',
                     'st19.012',
                     'st19.013',
                     'st19.014',
                     'st19.015',
                     'st19.016',
                     'st19.017',
                     'st19.018',
                     'st19.019',
                     'st19.020',
                     'st19.021',
                     'st19.022',
                     'st19.023',
                     'st19.024',
                     'st19.025',
                     'st19.026',
                     'st19.037',
                     'st19.038',
                     'st19.075',
                     'st19.076',
                     'st19.077',
                     'st19.078',
                     'st19.079',
                     'st19.080',
                     'st19.081',
                     'st19.082',
                     'st19.084',
                     'st19.085',
                     'st19.086',
                     'st19.087',
                     'st19.088',
                     'st19.089',
                     'st19.090',
                     'st19.091',
                     'st19.092',
                     'st19.093',
                     'st19.094',
                     'st19.095',
                     'st19.096',
                     'st19.097',
                     'st19.098',
                     'st19.099',
                     'st19.100',
                     'st19.101',
                     'st19.102',
                     'st19.122',
                     'st19.123',
                     'st19.124',
                     'st19.125',
                     'st19.126',
                     'st19.127',
                     'st19.128',
                     'st19.129',
                     'st19.130',
                     'st19.131',
                     'st19.132',
                     'st19.133',
                     'st19.134',
                     'st19.135',
                     'st19.136',
                     'st19.137',
                     'st19.138',
                     'st19.139',
                     'st19.140',
                     'st19.141',
                     'st19.142',
                     'st19.143'
                    )
    or (m.ksg_cd in ('ds08.001',
                     'ds08.002',
                     'ds08.003',
                     'ds19.016',
                     'ds19.017',
                     'ds19.028',
                     'ds19.033',
                     'ds19.050',
                     'ds19.051',
                     'ds19.052',
                     'ds19.053',
                     'ds19.054',
                     'ds19.055',
                     'ds19.056',
                     'ds19.057',
                     'ds19.058',
                     'ds19.060',
                     'ds19.061',
                     'ds19.062',
                     'ds19.063',
                     'ds19.064',
                     'ds19.065',
                     'ds19.066',
                     'ds19.067',
                     'ds19.068',
                     'ds19.069',
                     'ds19.070',
                     'ds19.071',
                     'ds19.072',
                     'ds19.073',
                     'ds19.074',
                     'ds19.075',
                     'ds19.076',
                     'ds19.077',
                     'ds19.078',
                     'ds19.097',
                     'ds19.098',
                     'ds19.099',
                     'ds19.100',
                     'ds19.101',
                     'ds19.102',
                     'ds19.103',
                     'ds19.104',
                     'ds19.105',
                     'ds19.106',
                     'ds19.107',
                     'ds19.108',
                     'ds19.109',
                     'ds19.110',
                     'ds19.111',
                     'ds19.112',
                     'ds19.113',
                     'ds19.114',
                     'ds19.115'
                    )
       ))
 group by m.period::date,
       left(m.sch_period, 4)::integer,
       substring(m.sch_period, 6, 2)::integer,
       mo.okrug_name,
       mo.region_cd,
       mo.region_name,
       smo.okrug_name,
       smo.region_cd,
       smo.region_name,
       lpu.okrug_name,
       lpu.region_cd,
       lpu.region_name,
       m.ksg_cd,
       case
          when lpu.region_cd != smo.region_cd then 'Y'
          else 'N'
       end::varchar(1),
       m.age
;


analyze w_inv_mcare_onk_ksg_dm;
