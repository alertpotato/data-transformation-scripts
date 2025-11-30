/*
   Наполнение витрины w_inv_mcare_ksg_dm - КСГ (Клинико-статистическая группа)
   Версия: 1
   Дата: 22.03.2024
   Автор: Борисенко Ю.
   Изменения:
      версия: 2.0 - 09.04.2024 - Богословский О. - адаптация для работы в DAG
      версия: 3.0 - 03.06.2024 - Земсков С.П. - KMP-3334 - Добавить регионы и округа в витрины
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;

truncate table w_inv_mcare_ksg_dm;

insert into w_inv_mcare_ksg_dm
(
   sl_id,
   period,
   smo_okrug_name,
   smo_region_cd,
   smo_region_name,
   ---
   mo_okrug_name,
   region_cd,
   lpu_okrug_name,
   lpu_cd,
   region_name,
   subject_cd,
   subject_name,
   ---
   usl_ok_cd,
   usl_ok,
   ds1,
   ds1_name,
   mkb_cd_short,
   mkb10_cd,
   ---
   n_ksg,
   ksg_name,
   schem_cd,
   kslp,
   sum_m,
   bztsz,
   ksg_ver,
   ksg_pg_flg,
   koef_z,
   koef_up,
   koef_d,
   koef_u,
   ksg_sl_k_flg,
   onkogem_flg
)
select mcr.sl_id,
       mcr.period,
       smo.okrug_name as smo_okrug_name,           -- KMP-3433
       smo.region_cd as smo_region_cd,
       smo.region_name as smo_region_name,
       ---
       mo.okrug_name as mo_okrug_name,
       mo.region_cd,
       lpu.okrug_name as lpu_okrug_name,           -- KMP-3433
       lpu.lpu_cd,
       mo.region_name,
       lpu.region_cd as subject_cd,
       lpu.region_name as subject_name,
       --
       v006.business_key as usl_ok_cd,             -- Код условия оказания МП
       v006.name as usl_ok,                        -- Наименование вида условия МП
       mkb.cd as ds1,                              -- Диагноз основной
       mkb.name as ds1_name,
       mkb.nosology_rubric_cd as mkb_cd_short,
       left(mcr.mkb10_cd, 3) as mkb10_cd,
       ---
       case
          when csg.business_key in ('-1', '0') then null
          else csg.business_key
       end as n_ksg,
       csg.csg_name as ksg_name,                   -- Наименование кода КСГ
       left(str_v024_cd.v024_cd, 300) as schem_cd,
       mcr.gksg_it_sl as kslp,                     -- Применённый коэффициент сложности лечения пациента
       mcr.sum_m,                                  -- Стоимость случая, выставленная к оплате
       mcr.ksg_bztsz as bztsz,                     -- Базовая ставка
       mcr.ksg_ver,                                -- Модель определения КСГ. Указывается версия модели определения КСГ (год)
       mcr.ksg_pg_flg,                             -- Признак использования подгруппы КСГ. N – подгруппа КСГ не применялась; Y – подгруппа КСГ применялась
       mcr.ksg_koef_z as koef_z,                   -- Коэффициент затратоемкости
       mcr.ksg_koef_up as koef_up,                 -- Управленческий коэффициент
       mcr.ksg_koef_d as koef_d,                   -- Коэффициент дифференциации
       mcr.ksg_koef_u as koef_u,                   -- Коэффициент уровня/подуровня оказания медицинской помощи
       mcr.ksg_sl_k_flg,                           -- Признак использования КСЛП. N – КСЛП не применялся; Y – КСЛП применялся
       case when mcr.mkb10_cd between 'C81' and 'C96' then 'Y'
          else 'N'
       end as onkogem_flg                          -- KMP-3433
  from w_inv_mcare_f as mcr
       left join (
                  select sl_id,
                         string_agg (distinct v024_cd, ';') as v024_cd
                    from w_cpp_mcf_f
                   group by sl_id
                 ) as str_v024_cd on (mcr.sl_id = str_v024_cd.sl_id)
       join w_nsi_v006_d as v006 on (mcr.v006_w_id = v006.w_id)
       join w_nsi_mkb10_d as mkb on (mcr.mkb10_w_id = mkb.w_id)
       left join w_csg_d as csg on (mcr.ksg_w_id = csg.w_id)
       join w_mo_d as mo on (mo.w_id = mcr.mo_w_id)
       join w_smo_d as smo on (smo.w_id = mcr.smo_w_id)
       join w_lpu_d as lpu on (lpu.w_id = mcr.lpu_w_id)
 where mcr.v008_cd != 32            -- Случаи НЕ относятся к высокотехнологичной специализированной медицинской помощи
   and mcr.v006_cd in ('1', '2')    -- Условия оказания: "Стационарно" и "В дневном стационаре"
;


analyze w_inv_mcare_ksg_dm;
