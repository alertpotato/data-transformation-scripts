/*
   Витрина Онкобольные - Стадии
   Версия: 1
   Дата: 09.02.2024
   Автор: Борисенко Ю.Б.
   Изменение:
      версия: 2.0 - 26.02.2024 - Богословский О. - корректировка и адаптация к работе в потоке
*/

-- select localtimestamp;

set search_path to dma_oms, dma_pre_oms, dma_calc;

--- Пока - полный пересчет
truncate table w_inv_mcare_onk_stad_dm;


insert into w_inv_mcare_onk_stad_dm
(
   period,
   region_cd,
   okrug_name,
   region_name,
   mkb_cd_short,
   stage_short_cd,
   qty_sl,
   qty_pers,
   qty_pers_first_chronic_y,
   qty_pers_first_chronic_n,
   cost_summ_m,
   qnt_o_sl
)
select mcr.period::date,
       mo.region_cd,
       mo.okrug_name,
       mo.region_name,
       left(mcr.mkb10_cd, 3) as mkb_cd_short,
       n2.stage_short_cd,
       count(mcr.sl_id) as qty_sl,
       count(distinct mcr.master_person_id) as qty_pers,
       count(distinct mcr.master_person_id) filter (where mcr.v027_w_id = '4') as qty_pers_first_chronic_y,
       count(distinct mcr.master_person_id) filter (where mcr.v027_w_id <> '4') as qty_pers_first_chronic_n,
       sum(mcr.sum_m) as cost_summ_m,
       count(mcr.o_sl_id) as qnt_o_sl
  from w_inv_mcare_f as mcr
       join w_mo_d as mo on (mcr.mo_w_id = mo.w_id)
       left join w_nsi_v027_d as v027 on (v027.w_id = mcr.v027_w_id)
       left join w_nsi_n002_d as n2 on (n2.w_id = mcr.n002_w_id)
 where (mcr.oplata_cd = any('{1}')
    or mcr.sump > 0.01::numeric)
   and ((mcr.mkb10_cd between 'C00' and 'C97.9')
    or (mcr.mkb10_cd between 'D00' and 'D09.9')
    or (mcr.mkb10_cd between 'D45' and 'D47.9'))
   and mcr.reab_flg != '1'
 group by mcr.period::date,
          mo.region_cd,
          mo.okrug_name,
          mo.region_name,
          left(mcr.mkb10_cd, 3),
          n2.stage_short_cd
;


analyze w_inv_mcare_onk_stad_dm;
