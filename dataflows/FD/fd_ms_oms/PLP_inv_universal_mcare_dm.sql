/*
   Заполнение витрины w_inv_universal_mcare_dm - Универсальная витрина медицинской помощи для ТФОМС
   Версия: 1
   Дата: 12.03.2024
   Автор: Борисенко Ю
   Изменения:
      версия: 2.0 - 19.03.2024 - Богословский О. - адаптация для работы в DAG
      версия: 3.0 - 03.04.2024 - Богословский О. - исключена группировка в связи с отсутствием источника данных (w_inv_invalid_f)
      версия: 4.0 - 10.04.2024 - Борисенко. Ю., Богословский О. - KMP-2802 Создание витрин - расширение атрибутного состава
      версия: 5.0 - 23.04.2024 - Борисенко Ю. - KMP-2851 - Доработка требований к таблице фактов w_inv_invalid_f
      версия: 6.0 - 08.05.2024 - Богословский О. - KMP-3271 - Переименование w_inv_mcare_universal_dm
      версия: 7.0 - 04.06.2024 - Земсков С.П. - KMP-3334 - Добавить регионы и округа в витрины
      версия: 8.0 - 11.06.2024 - Земсков С.П. - KMP-3514 - Добавление новых полей (правовой статус МО, тип обращения) в витрины...
      версия: 9.0 - 21.06.2024 - Богословский О. - KMP-3514 - Добавление новых полей (правовой статус МО, тип обращения)...
      версия: 10.0 - 05.07.2024 - Богословский О. - KMP-3757 - Проверка и добавление амбулаторного типа приёма в витрину онко_случаев
      версия: 11.0 - 16.07.2024 - Земсков С., Богословский О. - KMP-2958 - Добавить в скрипт заполнения витрины universal_mcare_dm правила ...
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;

truncate table w_inv_universal_mcare_dm;

insert into w_inv_universal_mcare_dm
(
   period,
   year,
   month,
   date_1,
   date_2,
   date_z_1,
   date_z_2,
   tal_p,
   kd,
   ---
   smo_okrug_name,
   smo_region_name,
   smo_region_cd,
   st_okato,
   smo_cd,
   region_cd,
   mo_okrug_name,
   region_name,
   mo_short_name,
   lpu_legal_status,
   lpu_okrug_name,
   lpu_region_cd,
   subject_name,
   lpu,
   ---
   master_person_id,
   dr,
   age,
   w,
   sl_id,
   os_sluch,
   os_sluch_name,
   ---
   npr_date,
   nhistory,
   tal_num,
   p_otk,
   p_per,
   p_per_name,
   det,
   ds_onk,
   mkb_short,
   ---
   ds1_pr,
   ds0,
   ds1,
   ds2,
   ds3,
   qty_ds0,
   qty_ds1,
   qty_ds2,
   qty_ds3,
   ---
   profile,
   usl_ok,
   vidpom,
   rslt,
   sp_oplata,
   ishod,
   disp,
   rslt_d,
   pr_d_n,
   mcare_disp2_flg,
   for_pom,
   profile_k,
   profile_k_name,
   ---
   vid_hmp,
   vid_hmp_name,
   metod_hmp,
   metod_hmp_name,
   iddoct,
   prvs,
   vers_spec,
   p_cel,
   c_zab,
   ---
   stad,
   onk_t,
   onk_n,
   onk_m,
   tip_lech,
   ds1_t,
   visit_type,
   ---
   vbr,
   n_kpg,
   csg_name,
   ksg_ver,
   ksg_cd,
   ksg_pg,
   koef_z,
   koef_up,
   bztsz,
   koef_d,
   koef_u,
   sl_k,
   it_sl,
   ---
   wei,
   hei,
   bsa,
   mtstz,
   reab,
   k_fr,
   ---
   oplata,
   sump,
   sum_p,         -- KMP-2958
   sumv,
   tarif,
   sum_m,
   vb_p,
   ed_col,
   sod,
   ---
   onkogem_flg,
   vmp_flg,
   ---
   inv,
   list_sanction_dt,
   list_sanction_num_act,
   list_sanction_vid_check_name,
   list_sanction_sum,
   list_sanction_straf,
   sum_sanction_sum,
   sum_sanction_straf,
   -- KMP-2958 ---
   sank_mek,
   sank_mee,
   sank_ekmp,
   ---
   list_sanction_source_cd,
   qty_sanction,
   qty_app_sanction,
   qty_cons
)
select mcr.period,
       substring(mcr.sch_period, 1, 4)::smallint as year,
       substring(mcr.sch_period, 6, 2)::smallint as month,
       mcr.sl_in_dt as date_1,
       mcr.sl_out_dt as date_2,
       mcr.z_sl_in_dt as date_z_1,
       mcr.z_sl_out_dt as date_z_2,
       mcr.plan_hospital_dt as tal_p,                 -- Дата планируемой госпитализации
       mcr.hospital_length as kd,                     -- Продолжительность госпитализации
       ---
       smo.okrug_name as smo_okrug_name,              -- KMP-3334
       smo.region_name as smo_region_name,
       smo.region_cd as smo_region_cd,                -- KMP-3334
       mcr.smo_region_cd as st_okato,                 -- !!! дубликат smo_region_cd
       smo.smo_cd,
       mo.region_cd,
       mo.okrug_name as mo_okrug_name,                -- KMP-3334
       mo.region_name,
       mo.mo_short_name as mo_short_name,
       case
          when coalesce(lpu.vedom_cd, 0) in (12, 13, 14, 15, 38, 40) then 'негосударственные'
          when coalesce(lpu.vedom_cd, 0) in (1, 2, 17, 18, 19, 39, 42) then 'субъектовые'
          when coalesce(lpu.vedom_cd, 0) = 0 then 'Не заполнено'
          else 'ФГБУ'
       end as lpu_legal_status,                        -- KMP-3514
       lpu.okrug_name as lpu_okrug_name,              -- KMP-3334
       lpu.region_cd as lpu_region_cd,                -- KMP-3334
       lpu.region_name as subject_name,
       lpu.lpu_cd as lpu,
       ---
       mcr.master_person_id,
       mp.birth_dt as dr,
       date_part('year', (age(mcr.day_dt, mp.birth_dt - 1))) as age, -- Возраст пациента на момент оказания случая. Полный год наступает на следующий день после ДР
       mp.gender as w,
       mcr.sl_id as sl_id,
       mcr.os_sl_cd as os_sluch,
       case mcr.os_sl_cd
          when 1 then '1 – медицинская помощь оказана новорожденному ребенку до государственной регистрации рождения при многоплодных родах'
          when 2 then '2 – в документе, удостоверяющем личность пациента /родителя (представителя) пациента, отсутствует отчество)'
          else 'Не определено'
       end as os_sluch_name,
       ---
       mcr.referral_dt as npr_date,
       mcr.num_history as nhistory,
       mcr.vmp_tal_num as tal_num,
       mcr.otk_flg as p_otk,
       mcr.transfer_cd as p_per,
       mcr.transfer_name as p_per_name,
       mcr.det_flg as det,
       mcr.suspected_onk_flg as ds_onk,
       left(mcr.mkb10_cd, 3) as mkb_short,
       ---
       mcr.ds_osn_first_flg as ds1_pr,
       mcr.ds_per as ds0,
       mcr.ds_osn as ds1,
       mcr.ds_sop as ds2,
       mcr.ds_osl as ds3,
       mcr.qty_ds_per as qty_ds0,
       mcr.qty_ds_osn as qty_ds1,
       mcr.qty_ds_sop as qty_ds2,
       mcr.qty_ds_osl as qty_ds3,
       ---
       v002.mcare_profile_name as profile,
       v006.name as usl_ok,
       v008.name as vidpom,
       v009.mcare_result_name as rslt,
       v010.name as sp_oplata,
       v012.name as ishod,
       v016.name as disp,
       v017.result_dispans_name as rslt_d,
       mcr.disp_mame as pr_d_n,
       mcr.mcare_disp2_flg as mcare_disp2_flg,
       v014.name as for_pom,
       v020.id as profile_k,
       v020.name as profile_k_name,
       ---
       case v018.business_key
          when '-2' then null
          else v018.business_key
       end as vid_hmp,
       v018.vmp_name as vid_hmp_name,
       v019.business_key as metod_hmp,
       v019.vmp_method_name as metod_hmp_name,
       mcr.dokt_id as iddoct,
       v021.specialty_name as prvs,
       v021.position_name as vers_spec,
       v025.name as p_cel,
       v027.name as c_zab,
       ---
       n002.stage_cd as stad,
       case n003.cd
          when '-2' then null
          else n003.cd
       end as onk_t,
       case n004.cd
          when '-2' then null
          else n004.cd
       end as onk_n,
       case n005.cd
          when '-2' then null
          else n005.cd
       end as onk_m,
       mcr.mcare_name as tip_lech,           -- KMP-3757
       n018.name as ds1_t,
       case
          when v006.business_key = 3 and (v010.business_key = 30 or v025.id = 10) then 'обращение'
          when v006.business_key = 3 and (v010.business_key = 29 or v025.id in (1, 2, 5)) then 'посещение'
          when v006.business_key = 3 and v010.business_key = 28 then 'медицинская услуга'
          else null
       end as visit_type,                    -- KMP-3514
       ---
       mcr.med_brigade_mobile_flg as vbr,    -- Признак мобильной мед.бригады
       mcr.cpg_cd as n_kpg,
       csg.csg_name as csg_name,
       mcr.ksg_ver as ksg_ver,
       mcr.ksg_cd as ksg_cd,
       mcr.ksg_pg_flg as ksg_pg,
       mcr.ksg_koef_z as koef_z,             -- Коэффициент затратоёмкости
       mcr.ksg_koef_up as koef_up,           -- Управленческий коэффициент
       mcr.ksg_bztsz as bztsz,               -- Базовая ставка
       mcr.ksg_koef_d as koef_d,             -- коэффициент дифференциации
       mcr.ksg_koef_u as koef_u,             -- Коэффициент уровня/подуровня
       mcr.ksg_sl_k_flg as sl_k,             -- признак КСЛП
       mcr.gksg_it_sl as it_sl,              -- Применённый коэффициент сложности лечения пациента
       ---
       mcr_o.wei as wei,
       mcr_o.hei as hei,
       mcr_o.bsa as bsa,
       mcr_o.metastasis_flg as mtstz,        -- Признак выявления отдалённых метастазов
       mcr_o.reab_flg as reab,
       mcr_o.qty_fractions as k_fr,          -- Количество фракций проведения лучевой терапии
       ---
       mcr.oplata_cd as oplata,              -- код оплаты 1 - полная 2 - полный отказ 3 - частичный отказ
       mcr.sump,                             -- фактическая стоимость
       mcr.sum_m - snk.sank_mek - snk.sank_mee - snk.sank_ekmp as sum_p,      -- KMP-2958
       mcr.sumv,                             -- затраты на оказанную МП
       mcr.tarif,                            -- Тариф (случай)
       mcr.sum_m,                            -- Выставленная стоимость
       mcr.in_hosp_transfer as vb_p,         -- Признак внутрибольничного перевода
       mcr.qty_mp as ed_col,                 -- Количество единиц оплаты медицинской помощи
       mcr.total_focal_dose as sod,          -- Суммарная очаговая доза
       ---
       case
          when mcr.mkb10_cd between 'C81' and 'C96' then 'Y'
          else 'N'
       end as onkogem_flg,                   -- KMP-3334
       case
          when mcr.v008_cd = 32 then 'Y'
          else 'N'
       end as vmp_flg,                       -- KMP-3433
       ---
       string_agg(inv.inv_group::varchar(1), ';') as inv,          -- KMP-2851
       -- KMP-2802 ---
       left(snk.list_dt, 300) as list_sanction_dt,                 -- даты санкций
       left(snk.list_num_act, 300) as list_sanction_num_act,       -- номера актов санкций,
       left(snk.list_sanction_vid_check_name, 300) as list_sanction_vid_check_name,
       left(snk.list_sanction_sum, 300) as list_sanction_sum,      -- перечисление сумм санкций
       left(snk.list_sanction_straf, 300) as list_sanction_straf,  -- перечисление сумм штрафа
       coalesce(snk.sum_sanction_sum, 0) as sum_sanction_sum,      -- сумма санкций
       coalesce(snk.sum_sanction_straf, 0) as sum_sanction_straf,  -- сумма штрафов
       -- KMP-2958 ---
       coalesce(snk.sank_mek, 0) as sank_mek,
       coalesce(snk.sank_mee, 0) as sank_mee,
       coalesce(snk.sank_ekmp, 0) as sank_ekmp,
       ---
       left(snk.list_sanction_ist_cd, 300) as list_sanction_source_cd,  -- список штрафов
       coalesce(sum(snk.qty_sanction), 0) as qty_sanction,         -- количество актов санкций
       coalesce(sum(snk.qty_app_sanction), 0) as qty_app_sanction, -- количество актов санкций с применением штрафа
       coalesce(sum(con.qty_cons),0) as qty_cons                   -- количество консультаций
  from w_inv_mcare_f as mcr
       left join w_inv_mcare_onko_f as mcr_o on (mcr_o.sl_id = mcr.sl_id)
       join w_smo_d as smo  on (smo.w_id = mcr.smo_w_id)
       join w_mo_d as mo   on (mo.w_id = mcr.mo_w_id)
       join w_lpu_d as lpu  on (lpu.w_id = mcr.lpu_w_id)
       join w_mperson_d as mp on (mp.w_id = mcr.master_person_w_id)
       left join w_nsi_v006_d as v006 on (v006.w_id = mcr.v006_w_id)
       left join w_nsi_v002_d as v002 on (v002.w_id = mcr.v002_w_id)
       -- left join w_nsi_n013_d as n013 on (n013.w_id = mcr.n013_w_id)      -- KMP-3757
       left join w_nsi_n018_d as n018 on (n018.w_id = mcr.n018_w_id)
       left join w_nsi_n002_d as n002 on (n002.w_id = mcr.n002_w_id)
       left join w_nsi_v008_d as v008 on (v008.w_id = mcr.v008_w_id)
       left join w_nsi_v009_d as v009 on (v009.w_id = mcr.v009_w_id)
       left join w_nsi_v010_d as v010 on (v010.w_id = mcr.v010_w_id)
       left join w_nsi_v012_d as v012 on (v012.w_id = mcr.v012_w_id)
       left join w_nsi_v014_d as v014 on (v014.w_id = mcr.v014_w_id)
       left join w_nsi_v016_d as v016 on (v016.w_id = mcr.v016_w_id)
       left join w_nsi_v017_d as v017 on (v017.w_id = mcr.v017_w_id)
       left join w_nsi_v018_d as v018 on (v018.w_id = mcr.v018_w_id)
       left join w_nsi_v019_d as v019 on (v019.w_id = mcr.v019_w_id)
       left join w_nsi_v020_d as v020 on (v020.w_id = mcr.v020_w_id)
       left join w_nsi_v021_d as v021 on (v021.w_id = mcr.v021_w_id)
       left join w_nsi_v025_d as v025 on (v025.w_id = mcr.v025_w_id)
       left join w_nsi_v027_d as v027 on (v027.w_id = mcr.v027_w_id)
       left join w_nsi_n003_d as n003 on (n003.w_id = mcr_o.n003_w_id)
       left join w_nsi_n004_d as n004 on (n004.w_id = mcr_o.n004_w_id)
       left join w_nsi_n005_d as n005 on (n005.w_id = mcr_o.n005_w_id)
       left join w_csg_d as csg on (csg.w_id = mcr.ksg_w_id)
       left join w_sanction_tmp as snk on mcr.z_sl_id = snk.z_sl_id
       left join (
                  select sl_id,
                         count(cons_id) as qty_cons
                   from w_inv_mconsult_f
                  group by sl_id
                 ) as con on mcr.sl_id = con.sl_id
       -- KMP-2851
       left join w_inv_invalid_f as inv on (mcr.master_person_id = inv.master_person_w_id
                                        and mcr.day_dt between inv.start_dt and inv.end_dt)
 group by mcr.period,
          substring(mcr.sch_period, 1, 4)::smallint,
          substring(mcr.sch_period, 6, 2)::smallint,
          mcr.sl_in_dt,
          mcr.sl_out_dt,
          mcr.z_sl_in_dt,
          mcr.z_sl_out_dt,
          mcr.plan_hospital_dt,
          mcr.hospital_length,
          ---
          smo.okrug_name,
          smo.region_name,
          smo.region_cd,
          mcr.smo_region_cd,
          smo.smo_cd,
          mo.region_cd,
          mo.okrug_name,
          mo.region_name,
          mo.mo_short_name,
          case
             when coalesce(lpu.vedom_cd, 0) in (12, 13, 14, 15, 38, 40) then 'негосударственные'
             when coalesce(lpu.vedom_cd, 0) in (1, 2, 17, 18, 19, 39, 42) then 'субъектовые'
             when coalesce(lpu.vedom_cd, 0) = 0 then 'Не заполнено'
             else 'ФГБУ'
          end,
          lpu.okrug_name,
          lpu.region_cd,
          lpu.region_name,
          lpu.lpu_cd,
          mcr.master_person_id,
          mp.birth_dt,
          date_part('year', (age(mcr.day_dt, mp.birth_dt - 1))),
          mp.gender,
          mcr.sl_id,
          mcr.os_sl_cd,
          case mcr.os_sl_cd
             when 1 then '1 – медицинская помощь оказана новорожденному ребенку до государственной регистрации рождения при многоплодных родах'
             when 2 then '2 – в документе, удостоверяющем личность пациента /родителя (представителя) пациента, отсутствует отчество)'
             else 'Не определено'
          end,
          ---
          mcr.referral_dt,
          mcr.num_history,
          mcr.vmp_tal_num,
          mcr.otk_flg,
          mcr.transfer_cd,
          mcr.transfer_name,
          mcr.det_flg,
          mcr.suspected_onk_flg,
          left(mcr.mkb10_cd, 3),
          ---
          mcr.ds_osn_first_flg,
          mcr.ds_per,
          mcr.ds_osn,
          mcr.ds_sop,
          mcr.ds_osl,
          mcr.qty_ds_per,
          mcr.qty_ds_osn,
          mcr.qty_ds_sop,
          mcr.qty_ds_osl,
          ---
          v002.mcare_profile_name,
          v006.name,
          v008.name,
          v009.mcare_result_name,
          v010.name,
          v012.name,
          v016.name,
          v017.result_dispans_name,
          mcr.disp_mame,
          mcr.mcare_disp2_flg,
          v014.name,
          v020.id,
          v020.name,
          ---
          case v018.business_key
             when '-2' then null
             else v018.business_key
          end,
          v018.vmp_name,
          v019.business_key,
          v019.vmp_method_name,
          mcr.dokt_id,
          v021.specialty_name,
          v021.position_name,
          v025.name,
          v027.name,
          ---
          n002.stage_cd,
          case n003.cd
             when '-2' then null
             else n003.cd
          end,
          case n004.cd
             when '-2' then null
             else n004.cd
          end,
          case n005.cd
             when '-2' then null
             else n005.cd
          end,
          mcr.mcare_name,
          n018.name,
          case
             when v006.business_key = 3 and (v010.business_key = 30 or v025.id = 10) then 'обращение'
             when v006.business_key = 3 and (v010.business_key = 29 or v025.id in (1, 2, 5)) then 'посещение'
             when v006.business_key = 3 and v010.business_key = 28 then 'медицинская услуга'
             else null
          end,
          ---
          mcr.med_brigade_mobile_flg,
          mcr.cpg_cd,
          csg.csg_name,
          mcr.ksg_ver,
          mcr.ksg_cd,
          mcr.ksg_pg_flg,
          mcr.ksg_koef_z,
          mcr.ksg_koef_up,
          mcr.ksg_bztsz,
          mcr.ksg_koef_d,
          mcr.ksg_koef_u,
          mcr.ksg_sl_k_flg,
          mcr.gksg_it_sl,
          ---
          mcr_o.wei,
          mcr_o.hei,
          mcr_o.bsa,
          mcr_o.metastasis_flg,
          mcr_o.reab_flg,
          mcr_o.qty_fractions,
          ---
          mcr.oplata_cd,
          mcr.sump,
          mcr.sum_m - snk.sank_mek - snk.sank_mee - snk.sank_ekmp,
          mcr.sumv,
          mcr.tarif,
          mcr.sum_m,
          ---
          mcr.in_hosp_transfer,
          mcr.qty_mp,
          mcr.total_focal_dose,
          case
             when mcr.mkb10_cd between 'C81' and 'C96' then 'Y'
             else 'N'
          end,
          case
             when mcr.v008_cd = 32 then 'Y'
             else 'N'
          end,
          left(snk.list_dt, 300),
          left(snk.list_num_act, 300),
          left(snk.list_sanction_vid_check_name, 300),
          left(snk.list_sanction_sum, 300),
          left(snk.list_sanction_straf, 300),
          coalesce(snk.sum_sanction_sum, 0),
          coalesce(snk.sum_sanction_straf, 0),
          coalesce(snk.sank_mek, 0),
          coalesce(snk.sank_mee, 0),
          coalesce(snk.sank_ekmp, 0),
          left(snk.list_sanction_ist_cd, 300)
;


analyze w_inv_universal_mcare_dm;
