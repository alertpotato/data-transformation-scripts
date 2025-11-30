/*
   Заполнение таблицы фактов Диспансерное наблюдение
   Версия: 1
   Дата: 18.10.2023
   Автор: Богословский О.
   Изменение:
      версия: 2.0 - 19.01.2024 - Борисенко Ю. - KMP-2518 вставить периоды от дат -> 01.06.2023 -> 01.11.2023
      версия: 3.0 - 26.02.2024 - Богословский О. - отмена задачи KMP-2518
*/

-- select localtimestamp;

set search_path to dma_pre_oms, dma_calc;

--- Пока - полный пересчет на 2023-01-01
truncate table w_inv_dop_f;

insert into w_inv_dop_f
(
  period,
  dt_id,
  day_dt,
  master_person_w_id,
  master_person_id,
  master_person_enp_hash,
  ---
  smo_region_cd,
  smo_w_id,
  smo_id,
  smo_сd,
  ---
  mo_w_id,
  mo_id,
  mo_сd,
  lpu_w_id,
  lpu_id,
  lpu_сd,
  ---
  group_rh_cd,
  ds_id,
  dn_type,
  comorbid,
  rule_type_name,
  set_dt,
  ---
  start_dt,
  end_dt,
  active_flg,
  deleted_flg,
  datasource
)
--подлежащие
select '2023-01-01' as period, -- Отчетный период
       dd.dt_id,
       dd.day_dt,
       mp.w_id,
       coalesce(mp.mperson_id, 0) as master_person_id,
       mp.enp_hash as master_person_enp_hash,
       ---
       case
          when length(dnp.smo_region_cd) > 1 then dnp.smo_region_cd::bigint
          else 0
       end as smo_region_cd,
       coalesce(smo.w_id, 0),
       coalesce(dnp.smo_id, 0),
       coalesce(dnp.smo_cd, '0'),
       ---
       coalesce(mo.w_id, 0),
       coalesce(dnp.attach_mo_id, 0),
       coalesce(dnp.attach_mo_cd, '0'),
       coalesce(lpu.w_id, 0),
       coalesce(lpu.lpu_id, 0),
       coalesce(lpu.lpu_cd, '0'),
       ---
       coalesce(dnp.group_rh_cd, 0),
       coalesce(mkb.id, 0),
       'P',
       0,
       dnp.dn_rule_type_name,
       dnp.trigger_dt,
       ---
       coalesce(dnp.trigger_dt, '0001-01-01'::date),
       '2999-01-01'::date as end_dt,
       'Y',
       'N',
       'dn_patient_export'
  from dma.dn_patient_export as dnp
       join w_day_d as dd on (dd.day_dt = '2023-01-01'::date)
       left join w_mperson_d as mp on (dnp.master_person_id = mp.mperson_id)
       left join w_nsi_mkb10_d as mkb on (dnp.trigger_ds_cd = mkb.cd
                                      and dnp.trigger_dt between mkb.start_dt and mkb.end_dt)
       left join w_lpu_d as lpu on (dnp.trigger_mo_cd = lpu.lpu_cd
                                and dnp.trigger_dt between lpu.start_dt and lpu.end_dt)
       left join w_smo_d as smo on (dnp.smo_id = smo.smo_id)
       left join w_mo_d as mo on (dnp.attach_mo_id = mo.mo_id)
 union all
   --состоящие
select '2023-01-01' as period, -- Отчетный период
       dd.dt_id,
       dd.day_dt,
       mp.w_id,
       coalesce(mp.mperson_id, 0) as master_person_id,
       mp.enp_hash as master_person_enp_hash,
       ---
       case
          when length(dis.smo_region_cd) > 1 then dis.smo_region_cd::bigint
          else 0
       end as smo_region_cd,
       coalesce(smo.w_id, 0),
       coalesce(dis.smo_id, 0),
       coalesce(dis.smo_cd, '0'),
       ---
       coalesce(mo.w_id, 0),
       coalesce(dis.attach_mo_id, 0),
       coalesce(dis.attach_mo_cd, '0'),
       coalesce(lpd.w_id, 0),
       coalesce(lpd.lpu_id, 0),
       coalesce(lpd.lpu_cd, '0'),
       ---
       coalesce(dis.group_rh_cd, 0),
       coalesce(mkb.id, 0),
       'S',
       0,
       'к состоящим не применимо',
       dis.in_dt,
       ---
       coalesce(dis.in_dt, '0001-01-01'::date),
       '2999-01-01'::date as end_dt,
       'Y',
       'N',
       'disp_info_export'
  from disp_info_export as dis
       join w_day_d as dd on (dd.day_dt = '2023-01-01'::date)
       left join w_mperson_d as mp on (dis.master_person_id = mp.mperson_id)
       left join w_nsi_mkb10_d as mkb on (dis.ds1 = mkb.cd
                                      and dis.dschet between mkb.start_dt and mkb.end_dt)
       left join w_lpu_d as lpd on (dis.lpu = lpd.lpu_cd
                                and dis.dschet between lpd.start_dt and lpd.end_dt)
       left join w_smo_d as smo on (dis.smo_id = smo.smo_id)
       left join w_mo_d as mo on (dis.attach_mo_id = mo.mo_id)
;


analyze w_inv_dop_f;
