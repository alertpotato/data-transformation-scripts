/*
   Заполнение вспомогательной таблицы фактов Диспансерное наблюдение dma_calc.disp_info_export - из disp_info
   Версия: 2
   Дата: 18.10.2023
   Автор: Богословский О.
   Изменения:
      Версия: 3.0 - 11.01.2024 - Богословский О. - адаптация к переносу на УС ОМС
      Версия: 4.0 - 29.01.2024 - Богословский О. - удалена hash_enp_local, как источник
*/

-- select localtimestamp;

set search_path to dma_pre_oms, dma_calc;

truncate table disp_info_export;             -- dma_calc

insert into disp_info_export
(
   master_person_id,
   enp,
   oip,
   smo_id,
   smo_cd,
   smo_region_cd,
   attach_mo_id,
   attach_mo_cd,
   region_cd,
   ---
   schet_filename,
   nschet,
   dschet,
   idcase,
   sl_id,
   nhistory,
   ds1,
   lpu,
   in_dt,
   out_dt,
   ---
   group_rh_id,
   group_rh_cd,
   group_rh_profile_id,
   group_rh_profile,
   group_rh_name
)
select v.master_person_id,
       v.enp,
       v.oip,
       v.smo_id,
       v.smo_cd,
       v.smo_region_cd,
       v.attach_mo_id,
       v.attach_mo_cd,
       v.region_cd,
       ---
       v.schet_filename,
       v.nschet,
       v.dschet,
       v.idcase,
       v.sl_id,
       v.nhistory,
       v.ds1,
       v.lpu,
       v.in_dt,
       v.out_dt,
       ---
       v.group_rh_id,
       v.group_rh_cd,
       v.group_rh_profile_id,
       v.group_rh_profile,
       v.group_rh_name
  from (select disp_i.master_person_id,
               null as enp, -- hs.enp1 as enp,
               case
                  when length(cp.oip) > 1 then cp.oip
                  else null
               end as oip,
               cp.smo_id,
               cp.smo_cd,
               cp.smo_region_cd,
               cp.attach_mo_id,
               cp.attach_mo_cd,
               mo.region_cd,
               ---
               s01zl.zglv_filename as schet_filename,
               s01zl.nschet,
               scht_last.schet_dt as dschet,
               zsl_last.case_b_id as idcase,
               sl_last.sl_b_id as sl_id,
               sl_last.nhistory,
               disp_i.ds_cd as ds1,
               disp_i.mo_cd as lpu,
               disp_i.in_dt,
               disp_i.out_dt,
               ---
               grh.id as group_rh_id,
               grh.cd as group_rh_cd,
               grh.profil_id as group_rh_profile_id,
               grh.profile as group_rh_profile,
               grh.group_rh_name,
               row_number() over (partition by disp_i.master_person_id, grh.cd order by disp_i.in_dt) as rnum
          from dma.disp_info as disp_i
               join dma.disp_person as disp_p on (disp_i.master_person_id = disp_p.master_person_id
                                              and disp_p.death_dt is null)
               left join dds.sl as sl_last on (disp_i.master_person_id = sl_last.master_person_id
                                           and disp_i.sl_id = sl_last.id)
               left join dds.z_sl as zsl_last on (disp_i.master_person_id = sl_last.master_person_id
                                              and disp_i.z_sl_id = zsl_last.id)
               -- left join fdw_hash_enp_local as hs on (hs.enp2 = disp_p.enp)                           -- dma_calc
               left join dma_pre.cpp_patient as cp on (cp.master_person_id = disp_i.master_person_id)
               left join w_mo_d as mo on (mo.mo_id = cp.attach_mo_id)                                 -- dma_pre_oms
               left join dds.schet as scht_last on (zsl_last.schet_id = scht_last.id)
               left join dds.schet_src_ids as ssi on (ssi.schet_id = scht_last.id)
               left join dds.src01_zl_list s01zl on (s01zl.id = ssi.src01_zl_list_id)
               left join dds.dma_nsi_group_rh as grh on (grh.id = disp_i.group_id)
       ) v
 where v.rnum = 1;

-- Query OK, 1433223 rows affected (execution time: 34,031 sec; total time: 34,047 sec) -- 18.10.2023


analyze disp_info_export;
