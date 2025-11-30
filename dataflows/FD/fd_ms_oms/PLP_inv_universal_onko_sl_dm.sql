/*
   Заполнение витрины w_inv_universal_onko_sl_dm - Универсальная витрина по онкологии
   Версия: 1
   Дата: 09.04.2024
   Автор: Борисенко Ю.
   Изменения:
      версия: 2.0 - 17.04.2024 - Богословский О. - адаптация для работы в DAG
      версия: 3.0 - 23.04.2024 - Богословский О. - KMP-3149 - Добавить два поля w_inv_mcare_onko_f
      версия: 4.0 - 31.05.2024 - Земсков С. - KMP-3334 - Добавить  поля в  w_inv_universal_onko_sl_dm
      версия: 5.0 - 11.06.2024 - Земсков С. - KMP-3514 - Добавление новых полей (правовой статус МО, тип обращения)...
      версия: 6.0 - 21.06.2024 - Богословский О. - KMP-3514 - Добавление новых полей (правовой статус МО, тип обращения)...
      версия: 7.0 - 12.07.2024 - Земсков С. - KMP-3951 - добавить поле plp_sh_v024_cd в витрину w_inv_universal_onko_sl_dm
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;

truncate table w_inv_universal_onko_sl_dm;

insert into w_inv_universal_onko_sl_dm
(
   period,
   mo_okrug_name,
   region_mo_cd,
   region_mo_name,
   smo_okrug_name,
   region_smo_cd,
   region_smo_name,
   lpu_okrug_name,
   region_lpu_cd,
   region_lpu_name,
   ---
   lpu_legal_status,
   lpu_cd,
   lpu_name,
   master_person_id,
   sl_id,
   usl_ok_cd,
   usl_ok_name,
   w,
   age,
   dr,
   ---
   ds1_t,
   visit_type,
   mkb10_cd,
   mkb10_short_name,
   ksg_cd,
   hospital_length,
   stad,
   stage_short_cd,
   ---
   onk_t,
   onk_n,
   onk_m,
   mtstz,
   sod,
   k_fr,
   wei,
   hei,
   bsa,
   ---
   qty_diag,
   qty_diag_rslt,
   diag_date,
   diag_tip,
   diag_code,
   diag_rslt,
   rec_rslt,
   ---
   otk_flg,
   qty_prot,
   prot_p,
   prot_d,
   prot_cd,
   usl_tip,
   summa,
   onkogem_flg,
   vmp_flg,
   plp_sh_v024_cd,
   datasource
)
select mcr_o.period,
       mo.okrug_name as mo_okrug_name,
       mo.region_cd as region_mo_cd,
       mo.region_name as region_mo_name,
       smo.okrug_name as smo_okrug_name,              -- KMP-3433
       smo.region_cd as region_smo_cd,
       smo.region_name as region_smo_name,
       lpu.okrug_name as lpu_okrug_name,              -- KMP-3433
       lpu.region_cd as region_lpu_cd,
       lpu.region_name as region_lpu_name,
       ---
       case
          when coalesce(lpu.vedom_cd, 0) in (12, 13, 14, 15, 38, 40) then 'негосударственные'
          when coalesce(lpu.vedom_cd, 0) in (1, 2, 17, 18, 19, 39, 42) then 'субъектовые'
          when coalesce(lpu.vedom_cd, 0) = 0 then 'Не заполнено'
          else 'ФГБУ'
       end as lpu_legal_status,                        -- KMP-3514
       lpu.lpu_cd,
       lpu.lpu_short_name as lpu_name,
       mcr_o.master_person_id,
       mcr_o.sl_id as sl_id,
       v006.business_key as usl_ok_cd,                -- Код условия оказания МП
       v006.name as usl_ok_name,                      -- Наименование условия оказания МП
       coalesce(mp.gender, 'Не определено') as w,     -- Пол
       coalesce(date_part('year', (age(mcr_o.day_dt, mp.birth_dt - 1))), -999) as age,   -- Возраст
       mp.birth_year as dr,                           -- Год рождения
       ---
       n018.name as ds1_t,                            -- Наименование повода обращения
       case
          when v006.business_key = 3 and (v010.business_key = 30 or v025.id = 10) then 'обращение'
          when v006.business_key = 3 and (v010.business_key = 29 or v025.id in (1, 2, 5)) then 'посещение'
          when v006.business_key = 3 and v010.business_key = 28 then 'медицинская услуга'
          else null
       end as visit_type,                             -- KMP-3514
       mcr_o.mkb10_cd as mkb10_cd,                    -- Диагноз
       left(mcr_o.mkb10_cd, 3) as mkb10_short_name,     -- Основной диагноз (без подрубрики)
       mcr_o.ksg_cd as ksg_cd,                        -- Код КСГ
       coalesce(mcr_o.hospital_length, 0) as hospital_length,    -- Продолжительность госпитализации
       n002.stage_cd as stad,                         -- Стадия заболевания
       n002.stage_short_cd,
       ---
       case
          when n003.cd = '-2' then null
          else n003.cd
       end as onk_t,                                  -- tumor
       case
          when n004.cd = '-2' then null
          else n004.cd
       end as onk_n,                                  -- nodus
       case
          when n005.cd = '-2' then null
          else n005.cd
       end as onk_m,                                  -- metastasis
       mcr_o.metastasis_flg as mtstz,                 -- Признак выявления отдалённых метастазов
       mcr_o.total_focal_dose as sod,                 -- Суммарная очаговая доза
       mcr_o.qty_fractions as k_fr,                   -- Количество фракций проведения лучевой терапии
       mcr_o.wei as wei,                              -- Масса тела (кг)
       mcr_o.hei as hei,                              -- Рост (см)
       mcr_o.bsa as bsa,                              -- Площадь поверхности тела (м2)
       ---
       dgs.qty_diag,                                  -- Кол-во взятий материала
       dgs.qty_diag_rslt,                             -- Кол-во взятий материала с результатами д-ки
       dgs.diag_date,                                 -- Дата взятия материала
       dgs.diag_tip,                                  -- Тип диагностического показателя
       dgs.diag_code,                                 -- Код результата диагностики
       dgs.diag_rslt,                                 -- Код диагностического показателя
       dgs.rec_rslt,                                  -- Признак получения результата диагностики
       ---
       mcr_o.otk_flg as otk_flg,                      -- отказ от лечения случая
       coalesce(rt.qty_contra, 0) as qty_prot,        -- Кол-во регистраций противопоказания или отказа
       rt.contra_period as prot_p,
       rt.contra_day_dt as prot_d,                    -- Дата регистрации противопоказания или отказа
       rt.contra_cd as prot_cd,                       -- Код противопоказания или отказа
       n013.business_key as usl_tip,                  -- Тип услуги
       mcr_o.sum_m as summa,
       case
          when mcr_o.mkb10_cd between 'C81' and 'C96' then 'Y'
          else 'N'
       end as onkogem_flg,                            -- KMP-3433
       case
          when mcr_o.v008_cd = 32 then 'Y'
          else 'N'
       end as vmp_flg,                                -- KMP-3433
       mcr_o.plp_sh_v024_cd,                          -- KMP-3951
       'w_inv_mcare_onko_f' as datasource
  from w_inv_mcare_onko_f as mcr_o
       join w_mo_d as mo on (mo.w_id = mcr_o.mo_w_id)
       join w_smo_d as smo on (smo.w_id = mcr_o.smo_w_id)
       join w_lpu_d as lpu on (lpu.w_id = mcr_o.lpu_w_id)
       join w_nsi_n002_d as n002 on (n002.id = coalesce(mcr_o.n002_id, 0)
                                 and mcr_o.day_dt between n002.start_dt and n002.end_dt)
       join w_nsi_n013_d as n013 on (n013.w_id  = mcr_o.n013_w_id)
       join w_nsi_v006_d as v006 on (v006.w_id = mcr_o.v006_w_id)
       left join w_mperson_d as mp on (mp.mperson_id = mcr_o.master_person_id
                                   and mcr_o.day_dt between mp.start_dt and mp.end_dt)  -- пока LEFT JOIN, т.к. w_mperson_d не обновляется
       left join w_nsi_n003_d as n003 on (n003.w_id = mcr_o.n003_w_id)
       left join w_nsi_n004_d as n004 on (n004.w_id = mcr_o.n004_w_id)
       left join w_nsi_n005_d as n005 on (n005.w_id = mcr_o.n005_w_id)
       left join w_nsi_n018_d as n018 on (n018.w_id = mcr_o.n018_w_id)
       left join w_onk_refusal_tmp as rt on (rt.onk_sl_id = mcr_o.o_sl_id)
       left join w_onk_diagnostic_tmp as dgs on (dgs.onk_sl_id = mcr_o.o_sl_id)
       left join w_nsi_v010_d as v010 on (v010.w_id = mcr_o.v010_w_id)                         -- KMP-3514
       left join w_nsi_v025_d as v025 on (v025.w_id = mcr_o.v025_w_id)                         -- KMP-3514
;


analyze w_inv_universal_onko_sl_dm;
