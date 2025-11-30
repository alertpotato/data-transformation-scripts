/*
   Заполнение таблицы фактов w_inv_mcare_onko_f - Оказание медицинской помощи онкобольным
   Версия: 1
   Дата: 25.01.2023.
   Автор: Борисенко Ю.
   Изменения:
      версия: 2.0 - 22.02.2024 - Богословский О. - корректировка для работы в потоке
      версия: 3.0 - 27.03.2024 - Богословский О. - KMP-2931 - ограничение where xx.osl_id !=0
      версия: 4.0 - 04.04.2024 - Богословский О. - KMP-2992 - Расширить атрибутный состав таблиц фактов w_inv_mcare_f и w_inv_mcare_onko_f
      версия: 5.0 - 23.04.2024 - Борисенко Ю. - KMP-3149 - Добавить два поля w_inv_mcare_onko_f
      версия: 6.0 - 22.05.2024 - Борисенко Ю. - KMP-3368 - Создать таблицу w_inv_mcare_fmo_dm и поставить на заполнение потоком
      версия: 7.0 - 29.05.2024 - Борисенко Ю. - KMP-3237 - Доработка витрины w_inv_mcare_intro_dm для отчетных форм
      версия: 8.0 - 19.06.2024 - Богословский О. - переход на INNER JOIN со справочником w_mperson_d
      версия: 9.0 - 27.06.2024 - Богословский О. - KMP-3768 - Изменить расчет поля smo_region_cd в w_inv_mcare_f
      версия: 10.0 - 05.07.2024 - Богословский О. - KMP-3757 - Проверка и добавление амбулаторного типа приёма в витрину онко_случаев
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_onko_sl_id_tmp;

insert into w_onko_sl_id_tmp
(
   sl_id,
   insert_dttm
)
select f.sl_id,
       f.insert_dttm
  from w_inv_mcare_onko_f as f
 where exists (select 1
                 from w_inv_mcare_fs as s
                where s.sl_id = f.sl_id);


analyze w_onko_sl_id_tmp;


---


delete from w_inv_mcare_onko_f as f
 where exists (select 1
                 from w_onko_sl_id_tmp as t
                where t.sl_id = f.sl_id);


analyze w_inv_mcare_onko_f;


---


insert into w_inv_mcare_onko_f
(
   --1+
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
   mo_сd,
   --2+
   mkb10_w_id,
   mkb10_id,
   mkb10_cd,
   v002_w_id,
   v002_id,
   v002_cd,
   v006_w_id,
   v006_id,
   v006_cd,
   v008_w_id,
   v008_id,
   v008_cd,
   v009_w_id,
   v009_id,
   v009_cd,
   --3+
   v010_w_id,
   v010_id,
   v010_bk,
   v014_w_id,
   v014_id,
   v014_cd,
   v016_w_id,
   v016_id,
   v016_cd,
   v017_w_id,
   v017_id,
   v017_cd,
   v018_w_id,
   v018_id,
   v018_cd,
   v018_mh_w_id,
   v018_mh_id,
   v018_mh_cd,
   v019_w_id,
   v019_id,
   v019_cd,
   --4+
   v021_w_id,
   v021_id,
   v021_cd,
   v025_w_id,
   v025_id,
   v025_cd,
   ksg_w_id,
   ksg_id,
   ksg_cd,
   cpg_w_id,
   cpg_id,
   cpg_cd,
   v027_w_id,
   v027_id,
   v027_cd,
   disp_id,
   disp_mame,
   mcare_disp2_flg,
   hospital_length,
   --5+
   z_sl_id,
   o_sl_id,
   sl_id,
   reab_flg,
   med_brigade_mobile_flg,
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
   --6+
   sl_in_dt,
   sl_out_dt,
   n013_w_id,
   n013_id,
   n013_cd,
   n018_w_id,
   n018_id,
   n018_cd,
   n002_w_id,
   n002_id,
   n002_cd,
   n003_w_id,
   n003_id,
   n003_cd,
   n004_w_id,
   n004_id,
   n004_cd,
   n005_w_id,
   n005_id,
   n005_cd,
   --7
   metastasis_flg,
   total_focal_dose,
   qty_fractions,
   wei,
   hei,
   bsa,
   plp_model_ver,
   plp_model_sh_cd,
   plp_cycle_sh,
   plp_stad,
   plp_onk_t,
   plp_onk_n,
   plp_onk_m,
   plp_lek_tip_l_usl,
   plp_lek_tip_l,
   plp_grp_code,
   plp_sh_v024_cd,
   plp_solid_sh_flg,
   plp_ccl_num,
   plp_sl_ccl_num,
   plp_loading_dose,
   plp_lek_tip_v,
   plp_ccl_sum_m,
   plp_is_valid,
   --8
   start_dt,
   end_dt,
   active_flg,
   deleted_flg,
   datasource,
   --9
   mo_region_cd,
   lpu_region_cd,
   otk_flg,
   vmp_tal_dt,
   vmp_tal_num,
   kmk_cd,
   age,
   det_flg
)
select --1+
       to_date(xx.period_cd || '01', 'yyyymmdd')::varchar(10) as period,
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
       lpu.lpu_cd as lpu_cd,
       coalesce(mo.w_id, 2) as mo_w_id,
       coalesce(mo.mo_id, 0) as mo_id,
       coalesce(mo.mo_cd, '0') as mo_сd,
       --2+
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
       --3+
       v010.w_id as v010_w_id,
       v010.id as v010_id,
       v010.business_key as v010_bk,
       v014.w_id as v014_w_id,
       v014.id as v014_id,
       v014.business_key as v014_cd,
       v016.w_id as v016_w_id,
       v016.id as v016_id,
       v016.business_key as v016_cd,
       v017.w_id as v017_w_id,
       v017.id as v017_id,
       v017.business_key as v017_cd,
       v018.w_id as v018_w_id,
       v018.id as v018_id,
       v018.business_key as v018_cd,
       v018mh.w_id as v018_mh_w_id,
       v018mh.id as v018_mh_id,
       v018mh.business_key as v018_mh_cd,
       v019.w_id as v019_w_id,
       v019.id as V019_id,
       v019.business_key as V019_cd,
       --4+
       v021.w_id as V021_w_id,
       v021.id as V021_id,
       v021.business_key as V021_cd,
       v025.w_id as v025_w_id,
       v025.id as v025_id,
       v025.business_key as v025_cd,
       csg.w_id as ksg_w_id,
       csg.id as ksg_id,
       csg.business_key as  ksg_cd,
       cpg.w_id as cpg_w_id,
       cpg.id as cpg_id,
       cpg.business_key as cpg_cd,
       v027.w_id as v027_w_id,
       v027.id as v027_id,
       v027.business_key as v027_cd,
       dn.id as disp_id,
       dn.name as disp_mame,
       xx.p_disp2_flg as mcare_disp2_flg,
       coalesce (xx.kd, 0) as hospital_length,
       --5+
       xx.z_sl_id as z_sl_id,
       xx.osl_id as o_sl_id,
       xx.sl_id as sl_id,
       xx.reab_flg as reab_flg,
       xx.vbr_flg as med_brigade_mobile_flg,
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
       --6+
       xx.in_dt as sl_in_dt,
       xx.out_dt as sl_out_dt,
       2 as n013_w_id,                          -- KMP-3757
       0 as n013_id,
       -2 as n013_cd,
       n018.w_id as n018_w_id,
       n018.id as n018_id,
       n018.business_key as n018_cd,
       n002.w_id as n002_w_id,
       n002.id as n002_id,
       n002.business_key as n002_cd,
       n003.w_id as n003_w_id,
       n003.id as n003_id,
       n003.business_key as n003_cd,
       n004.w_id as n004_w_id,
       n004.id as n004_id,
       n004.business_key as n004_cd,
       n005.w_id as n005_w_id,
       n005.id as n005_id,
       n005.business_key as n005_cd,
       --7+
       xx.mtstz_flg as metastasis_flg,
       xx.sod as total_focal_dose,
       xx.k_fr as  qty_fractions,
       xx.wei as wei,
       xx.hei as hei,
       xx.bsa as bsa,
       xx.model_ver as plp_model_ver,
       xx.model_sh_cd as plp_model_sh_cd,
       xx.cycle_sh as plp_cycle_sh,
       xx.stad as plp_stad,
       xx.onk_t as plp_onk_t,
       xx.onk_n as plp_onk_n,
       xx.onk_m as plp_onk_m,
       xx.lek_tip_l_orig as plp_lek_tip_l_usl,
       xx.lek_tip_l as plp_lek_tip_l,
       xx.grp_code as plp_grp_code,
       xx.sh_v024_cd as plp_sh_v024_cd,
       xx.solid_sh_flg as plp_solid_sh_flg,
       xx.ccl_num as plp_ccl_num,
       xx.sl_ccl_num as plp_sl_ccl_num,
       xx.loading_dose as plp_loading_dose,
       xx.lek_tip_v as plp_lek_tip_v,
       xx.ccl_sum_m as plp_ccl_sum_m,
       xx.is_valid as plp_is_valid,
       --8
       xx.in_dt as start_dt,
       xx.out_dt as end_dt,
       'Y' as active_flg,
       'N' as deleted_flg,
       'dma_calc.w_inv_mcare_fs' as datasource,
       --9
       mo.region_cd as mo_region_cd,
       lpu.region_cd as lpu_region_cd,
       case xx.p_otk_flg
          when 1 then 'Y'
          else 'N'
       end as otk_flg,
       xx.vmp_tal_dt as vmp_tal_dt,
       xx.vmp_tal_num as vmp_tal_num,
       xx.kmk_cd,
       coalesce(date_part('year', (age(xx.in_dt, mp.birth_dt - 1))), -999) as age,
       case xx.det_flg
          when 1 then 'Y'
          else 'N'
       end as det_flg
  from w_inv_mcare_fs as xx
       join w_day_d as dt on (dt.day_dt = xx.out_dt)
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
       left join w_nsi_n002_d as n002 on (coalesce(xx.osl_stad_id, 0) = n002.id
                                      and xx.out_dt between n002.start_dt and n002.end_dt)
       left join w_nsi_n003_d as n003 on (coalesce(xx.onk_t_id, 0) = n003.id
                                      and xx.out_dt between n003.start_dt and n003.end_dt)
       left join w_nsi_n004_d as n004 on (coalesce(xx.onk_n_id, 0) = n004.id
                                      and xx.out_dt between n004.start_dt and n004.end_dt)
       left join w_nsi_n005_d as n005 on (coalesce(xx.onk_m_id, 0) = n005.id
                                      and xx.out_dt between n005.start_dt and n005.end_dt)
       left join w_nsi_n018_d as n018 on (coalesce (xx.osl_reason_treatment, 0) = n018.id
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
       join w_nsi_v025_d as v025 on (coalesce(xx.p_cel_id, 0) = v025.id
                                 and xx.out_dt between v025.start_dt and v025.end_dt)
       left join w_nsi_v027_d as v027 on (xx.c_zab_id = v027.id
                                      and xx.out_dt between v027.start_dt and v027.end_dt)
       left join dds.nsi_dn as dn on (xx.dn_id = dn.id)
 where xx.osl_id != 0
;


analyze w_inv_mcare_onko_f;
