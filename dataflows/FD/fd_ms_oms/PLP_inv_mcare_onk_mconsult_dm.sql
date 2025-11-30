/*
   Витрина Онкобольные - Консультации
   Версия: 1
   Дата: 09.02.2024
   Автор: Борисенко Ю.Б.
   Изменение:
      версия: 2.0 - 26.02.2024 - Богословский О. - корректировка и адаптация к работе в потоке
*/

-- select localtimestamp;

set search_path to dma_oms, dma_pre_oms, dma_calc;

--- Пока - полный пересчет
truncate table w_inv_mcare_onk_mconsult_dm;


insert into w_inv_mcare_onk_mconsult_dm
(
   period,
   region_cd,
   okrug_name,
   region_name,
   mkb_cd_short,
   cons_name,
   usl_ok_id,
   usl_ok,
   qnt_sl,
   qty_first_onko,
   qty_cons
)
select mcr.period::date,
       mo.region_cd,
       mo.okrug_name,
       mo.region_name,
       left(mcr.mkb10_cd, 3) as mkb_cd_short,
       cons.cons_name,
       v006.business_key as usl_ok_id,
       v006.name as usl_ok,
       count(distinct mcr.sl_id) as qnt_sl,
       count(distinct mcr.sl_id) filter (where mcr.v027_id = 2) as qty_first_onko,  -- Впервые установленное хроническое заболевание
       count(cons.cons_id) filter (where cons.cons_id is not null) as qty_cons      -- количество консультаций
  from w_inv_mconsult_f as cons
       join w_inv_mcare_f as mcr on (cons.sl_id = mcr.sl_id)
       join w_mo_d as mo on (mo.w_id = mcr.mo_w_id)
       join w_nsi_v006_d as v006 on (mcr.v006_w_id = v006.w_id)
 where ((mcr.mkb10_cd between 'C00' and 'C97.9')
    or (mcr.mkb10_cd between 'D00' and 'D09.9')
    or (mcr.mkb10_cd between 'D45' and 'D47.9'))
   and mcr.reab_flg != '1'
 group by mcr.period::date,
          mo.region_cd,
          mo.okrug_name,
          mo.region_name,
          left(mcr.mkb10_cd, 3),
          cons.cons_name,
          v006.business_key,
          v006.name
;


analyze w_inv_mcare_onk_mconsult_dm;
