/*
   Заполнение таблицы фактов Оказание медицинской помощи
   Версия: 5
   Дата: 06.12.2023
   Автор: Богословский О.
   Изменения:
      версия: 6.0 - 20.12.2023 - Богословский О. - добавлены новые поля для справочника nsi_v018
      версия: 7.0 - 24.01.2024 - Борисенко Ю. - KMP-2492 "Полные дубликаты записей в справочнике w_nsi_v018_d"
      версия: 8.0 - 07.02.2024 - Богословский О. - инкрементальное обновление
      версия: 9.0 - 12.03.2024 - Борисенко Ю. - KMP-2734 - создание универсальной мультисферы для отчетов 260 приказа
      версия: 10.0 - 04.04.2024 - Богословский О. - KMP-2992 - Расширить атрибутный состав таблиц фактов w_inv_mcare_f и w_inv_mcare_onko_f
      версия: 11.0 - 22.05.2024 - Борисенко Ю. - KMP-3368 - Создать таблицу w_inv_mcare_fmo_dm и поставить на заполнение потоком
      версия: 12.0 - 19.06.2024 - Богословский О. - переход на INNER JOIN со справочником w_mperson_d
      версия: 13.0 - 27.06.2024 - Богословский О. - KMP-3768 - Изменить расчет поля smo_region_cd в w_inv_mcare_f
      версия: 14.0 - 05.07.2024 - Богословский О. - KMP-3757 - Проверка и добавление амбулаторного типа приёма в витрину онко_случаев
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_sl_id_tmp;

insert into w_sl_id_tmp
(
   sl_id,
   insert_dttm
)
select f.sl_id,
       f.insert_dttm
  from w_inv_mcare_f as f
 where exists (select 1
                 from w_inv_mcare_fs as s
                where s.sl_id = f.sl_id);


analyze w_sl_id_tmp;

---

delete from w_inv_mcare_f as f
 where exists (select 1
                 from w_sl_id_tmp as t
                where t.sl_id = f.sl_id);


analyze w_inv_mcare_f;

---

insert into w_inv_mcare_f
(
   period,
   dt_id,
   day_dt,
   master_person_w_id,
   master_person_id,
   master_person_enp_hash,
   smo_region_cd,
   smo_w_id,
   smo_id,
   smo_cd,
   lpu_w_id,
   lpu_id,
   lpu_cd,
   mo_w_id,
   mo_id,
   mo_cd,
   -- 2
   mkb10_w_id,
   mkb10_id,
   mkb10_cd,
   V002_w_id,
   V002_id,
   V002_cd,
   v006_w_id,
   v006_id,
   v006_cd,
   v008_w_id,
   v008_id,
   v008_cd,
   V009_w_id,
   V009_id,
   V009_cd,
   v010_w_id,
   v010_id,
   v010_bk,
   -- 3
   v014_w_id,
   v014_id,
   v014_cd,
   v016_w_id,
   v016_id,
   v016_cd,
   v017_w_id,
   v017_id,
   v017_cd,
   v019_w_id,
   v019_id,
   v019_cd,
   v021_w_id,
   v021_id,
   v021_cd,
   -- 4
   v025_w_id,
   v025_id,
   v025_cd,
   ksg_w_id,
   ksg_id,
   ksg_cd,
   cpg_w_id,
   cpg_id,
   cpg_cd,
   -- 5
   v027_w_id,
   v027_id,
   v027_cd,
   n002_w_id,
   n002_id,
   n002_cd,
   n013_w_id,
   n013_id,
   n013_cd,
   n018_w_id,
   n018_id,
   n018_cd,
   -- 6
   disp_id,
   disp_mame,
   mcare_disp2_flg,
   hospital_length,
   z_sl_id,
   reab_flg,
   med_brigade_mobile_flg,
   sl_id,
   sl_in_dt,
   sl_out_dt,
   o_sl_id,
   mcare_name,
   oplata_cd,
   sump,
   sumv,
   tarif,
   sum_m,
   ksg_ver,
   ksg_pg_flg,
   ksg_koef_z,
   ksg_koef_up,
   ksg_bztsz,
   ksg_koef_d,
   ksg_koef_u,
   ksg_sl_k_flg,
   gksg_it_sl,
   -- 7
   v018_w_id,
   v018_id,
   v018_cd,
   v018_mh_w_id,
   v018_mh_id,
   v018_mh_cd,
   -- добавляемые поля по KMP-2734
   otk_flg,
   num_history,
   transfer_cd,
   det_flg,
   plan_hospital_dt,
   suspected_onk_flg,
   transfer_name,
   v020_w_id,
   v020_id,
   v020_cd,
   v012_w_id,
   v012_id,
   v012_cd,
   dokt_id,
   referral_dt,
   z_sl_in_dt,
   z_sl_out_dt,
   -- 8
   in_hosp_transfer,
   qty_mp,
   metastases_flg,
   total_focal_dose,
   qty_fractions,
   ds_osn_first_flg,
   ds_per,
   ds_osn,
   ds_sop,
   ds_osl,
   qty_ds_per,
   qty_ds_osn,
   qty_ds_sop,
   qty_ds_osl,
   os_sl_cd,
   sch_period,
   vmp_tal_dt,
   vmp_tal_num,
   -- служебные поля
   filename,
   start_dt,
   end_dt,
   active_flg,
   deleted_flg,
   insert_dttm,
   datasource,
   mo_region_cd,
   lpu_region_cd,
   kmk_cd,
   age
)
select to_date(xx.period_cd || '01', 'yyyymmdd')::varchar(10) as period,
       dt.dt_id as dt_id,
       dt.day_dt as day_dt,
       mp.w_id as master_person_w_id,
       mp.mperson_id as master_person_id,
       mp.enp_hash as master_person_enp_hash,
       smo.region_cd::smallint as smo_region_cd,
       smo.w_id as smo_w_id,
       smo.smo_id as smo_id,
       smo.smo_cd as smo_cd,
       lpu.w_id as lpu_w_id,
       lpu.lpu_id as lpu_id,
       lpu.lpu_cd as lpu_сd,
       coalesce(mo.w_id, 2) as mo_w_id,
       coalesce(mo.mo_id, 0) as mo_id,
       coalesce(mo.mo_cd, '0') as mo_cd,
       -- 2
       mkb.w_id as mkb10_w_id,
       mkb.id as mkb10_id,
       mkb.cd as mkb10_cd,
       V002.w_id as v002_w_id,
       V002.id as v002_id,
       V002.business_key as v002_cd,
       v006.w_id as v006_w_id,
       v006.id as v006_id,
       v006.business_key as v006_cd,
       v008.w_id as v008_w_id,
       v008.id as v008_id,
       v008.business_key as v008_cd,
       v009.w_id as v009_w_id,
       v009.id as v009_id,
       v009.business_key as v009_cd,
       v010.w_id as v010_w_id,
       v010.id as v010_id,
       v010.business_key as v010_bk,
       -- 3
       v014.w_id as v014_w_id,
       v014.id as v014_id,
       v014.business_key as v014_cd,
       v016.w_id as v016_w_id,
       v016.id as v016_id,
       v016.business_key as v016_cd,
       v017.w_id as v017_w_id,
       v017.id as v017_id,
       v017.business_key as v017_cd,
       v019.w_id as v019_w_id,
       v019.id as V019_id,
       v019.business_key as V019_cd,
       v021.w_id as V021_w_id,
       v021.id as V021_id,
       v021.business_key as V021_cd,
       -- 4
       v025.w_id as v025_w_id,
       v025.id as v025_id,
       v025.business_key as v025_cd,
       csg.w_id as ksg_w_id,
       csg.id as ksg_id,
       csg.business_key as  ksg_cd,
       cpg.w_id as cpg_w_id,
       cpg.id as cpg_id,
       cpg.business_key as cpg_cd,
       -- 5
       v027.w_id as v027_w_id,
       v027.id as v027_id,
       v027.business_key as v027_cd,
       n002.w_id as n002_w_id,
       n002.id as n002_id,
       n002.business_key as n002_cd,
       2 as n013_w_id,                                      -- KMP-3757
       0 as n013_id,
       -2 as n013_cd,
       n018.w_id as n018_w_id,
       n018.id as n018_id,
       n018.business_key as n018_cd,
       -- 6
       dn.id as disp_id,
       dn.name as disp_mame,
       xx.p_disp2_flg as mcare_disp2_flg,
       xx.kd as hospital_length,
       xx.z_sl_id  as z_sl_id,
       xx.reab_flg as reab_flg,
       xx.vbr_flg as med_brigade_mobile_flg,
       xx.sl_id as sl_id,                                   -- Ключевое поле для поиска дубликатов!
       xx.in_dt as sl_in_dt,
       xx.out_dt as sl_out_dt,
       xx.osl_id as o_sl_id,
       'Не заполнено' as mcare_name,
       xx.oplata_cd as oplata_cd,
       xx.sump,
       xx.sumv,
       xx.tarif,
       xx.sum_m,
       xx.ver_ksg as ksg_ver,
       xx.ksg_pg_flg,
       xx.koef_z as ksg_koef_z,
       xx.koef_up as ksg_koef_up,
       xx.bztsz as ksg_bztsz,
       xx.koef_d as ksg_koef_d,
       xx.koef_u as ksg_koef_u,
       xx.sl_k_flg as ksg_sl_k_flg,
       xx.it_sl as gksg_it_sl,
       -- 7
       v018.w_id as v018_w_id,                              -- справочник ФОМС
       v018.id as v018_id,
       v018.business_key as v018_cd,
       v018mh.w_id as v018_mh_w_id,                         -- справочник минздрава
       v018mh.id as v018_mh_id,
       v018mh.business_key as v018_mh_cd,
       -- добавляемые поля по KMP-2734
       case xx.p_otk_flg
          when 1 then 'Y'
          else 'N'
       end as otk_flg,
       xx.nhistory as num_history,
       xx.p_per_cd as transfer_cd,
       case xx.det_flg
          when 1 then 'Y'
          else 'N'
       end as det_flg,
       xx.tal_p_dt as plan_hospital_dt,
       case xx.ds_onk_flg
          when 1 then 'Y'
          else 'N'
       end as suspected_onk_flg,
       case xx.p_per_cd
          when 1 then 'Самостоятельно'
          when 2 then 'СМП - скорая мед помощь.'
          when 3 then 'Перевод из другой МО'
          when 4 then 'Перевод внутри МО с другого профиля'
          else 'Не определено'
       end as transfer_name,
       v020.w_id as v020_w_id,
       v020.id as v020_id,
       v020.business_key as v020_cd,      -- Профиль койки
       v012.w_id as v012_w_id,
       v012.id as v012_id,
       v012.business_key as v012_cd,
       xx.dokt_id,                        -- Код врача, закрывшего талон (историю болезни)
       xx.npr_dt as referral_dt,          -- Дата направления на лечение (диагностику, консультацию, госпитализацию)
       xx.z_sl_in_dt,                     -- Дата начала лечения ЗЛ
       xx.z_sl_out_dt,                    -- Дата окончания лечения ЗЛ
       -- 8
       xx.vb_p_flg as in_hosp_transfer,   -- Признак внутрибольничного перевода
       xx.ed_col as qty_mp,               -- Количество единиц оплаты медицинской помощи
       xx.mtstz_flg as  metastases_flg,   -- Признак выявления отдалённых метастазов
       xx.sod as total_focal_dose,        -- Суммарная очаговая доза
       xx.k_fr as qty_fractions,          -- Количество фракций проведения лучевой терапии
       xx.ds_osn_first_flg,
       xx.ds_per,
       xx.ds_osn,
       xx.ds_sop,
       xx.ds_osl,
       xx.qty_ds_per,
       xx.qty_ds_osn,
       xx.qty_ds_sop,
       xx.qty_ds_osl,
       xx.os_sl_cd,
       xx.sch_year::varchar || '-' ||
                            case
                               when length((xx.sch_month)::varchar) < 2 then '0' || xx.sch_month::varchar
                               else xx.sch_month::varchar
                            end
                            || '-01' as sch_period,
       xx.vmp_tal_dt as vmp_tal_dt,
       xx.vmp_tal_num as vmp_tal_num,
       -- служебные поля
       xx.xml_filename as filename,
       xx.in_dt as start_dt,
       xx.out_dt as end_dt,
       'Y' as active_flg,
       'N' as deleted_flg,
       coalesce(stmp.insert_dttm, localtimestamp) as insert_dttm,
       'dma_calc.w_inv_mcare_fs' as datasource,
       mo.region_cd as mo_region_cd,
       lpu.region_cd as lpu_region_cd,
       xx.kmk_cd,
       coalesce(date_part('year', (age(xx.in_dt, mp.birth_dt - 1))), -999) as age
  from w_inv_mcare_fs as xx
       join w_day_d as dt on (dt.day_dt = xx.out_dt)
       left join w_sl_id_tmp as stmp on (stmp.sl_id = xx.sl_id)
       left join w_nsi_mkb10_d as mkb on (xx.ds_id = mkb.id
                                      and xx.out_dt between mkb.start_dt and mkb.end_dt)
       -- изменения по КМП-3047 - СМО, МО, ЛПУ
       join w_smo_d as smo on (case
                                  when xx.smo_id = 0 then smo.smo_id = xx.plat_id -- плательщик СМО ФОМС (старая схема)
                                  else smo.smo_id = xx.smo_id                     -- застрахован в СМО (целевая схема)
                               end
                           and xx.out_dt between smo.start_dt and smo.end_dt)
       join w_mo_d as mo on (xx.mo_cd = mo.mo_cd
                         and xx.out_dt between mo.start_dt and mo.end_dt)
       join w_lpu_d as lpu on (xx.lpu_id = lpu.lpu_id
                           and xx.out_dt between lpu.start_dt and lpu.end_dt)
       ---
       join w_mperson_d as mp on (xx.sl_master_person_id = mp.mperson_id
                              and xx.out_dt between mp.start_dt and mp.end_dt)
       left join w_csg_d as csg on (xx.ksg_id = csg.id
                                and xx.out_dt between csg.start_dt and csg.end_dt)
       left join w_nsi_cpg_d as cpg on (xx.kpg_id = cpg.id
                                    and xx.out_dt between cpg.start_dt and cpg.end_dt)
       left join w_nsi_n002_d as n002 on (xx.osl_stad_id = n002.id
                                      and xx.out_dt between n002.start_dt and n002.end_dt)
       left join w_nsi_n018_d as n018 on (xx.osl_reason_treatment = n018.id
                                      and xx.out_dt between n018.start_dt and n018.end_dt)
       left join w_nsi_v002_d as v002 on (xx.profil_id = v002.id
                                      and xx.out_dt between v002.start_dt and v002.end_dt)
       join w_nsi_v006_d as v006 on (xx.usl_ok_id = v006.id
                                 and xx.out_dt between v006.start_dt and v006.end_dt)
       join w_nsi_v008_d as v008 on (xx.vidpom_id = v008.id
                                 and xx.out_dt between v008.start_dt and v008.end_dt)
       left join w_nsi_v009_d as v009 on (xx.rslt_id = v009.id
                                      and xx.out_dt between v009.start_dt and v009.end_dt)
       join w_nsi_v010_d as v010 on (xx.sp_id = v010.id
                                 and xx.out_dt between v010.start_dt and v010.end_dt)
       left join w_nsi_v014_d as v014 on (xx.for_pom_id = v014.id
                                      and xx.out_dt between v014.start_dt and v014.end_dt)
       join w_nsi_v016_d as v016 on (coalesce(xx.disp_id, 0) = v016.id
                                 and xx.out_dt between v016.start_dt and v016.end_dt)
       left join w_nsi_v017_d as v017 on (xx.rslt_d_id = v017.id
                                      and xx.out_dt between v017.start_dt and v017.end_dt)
       left join w_nsi_v018_d as v018 on (xx.vid_hmp_id = v018.id
                                      and xx.out_dt between v018.start_dt and v018.end_dt)
       left join w_nsi_v018_mh_d as v018mh on (xx.vid_hmp_u_id = v018mh.id
                                           and xx.out_dt between v018mh.start_dt and v018mh.end_dt)
       left join w_nsi_v019_d as v019 on (xx.metod_hmp_id = v019.id
                                      and xx.out_dt between v019.start_dt and v019.end_dt)
       left join w_nsi_v021_d as v021 on (xx.prvs_id = v021.id
                                      and xx.out_dt between v021.start_dt and v021.end_dt)
       join w_nsi_v025_d as v025 on (v025.id = coalesce(xx.p_cel_id, 0)
                                 and xx.out_dt between v025.start_dt and v025.end_dt)
       left join w_nsi_v027_d as v027 on (xx.c_zab_id = v027.id
                                      and xx.out_dt between v027.start_dt and v027.end_dt)
       left join dds.nsi_dn as dn on (xx.dn_id = dn.id)
       left join w_nsi_v020_d as v020 on (xx.profile_k_id = v020.id
                                      and (xx.out_dt between v020.start_dt and v020.end_dt))
       left join w_nsi_v012_d as v012 on (xx.ishod_id = v012.id
                                      and (xx.out_dt between v012.start_dt and v012.end_dt))
;


analyze w_inv_mcare_f;
