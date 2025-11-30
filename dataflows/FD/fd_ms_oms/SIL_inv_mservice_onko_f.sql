/*
   Заполнение таблицы фактов w_inv_mservice_onko_f - Факт оказания медицинской услуги пациентам с онкозаболеваниями
   Версия: 1
   Дата: 22.04.2024
   Автор: Богословский О.
   Изменения:
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_onk_usl_id_tmp;

insert into w_onk_usl_id_tmp
(
   onk_usl_id,
   insert_dttm
)
select f.onk_usl_id,
       f.insert_dttm
  from w_inv_mservice_onko_f as f
 where exists (select 1
                 from w_inv_mservice_onko_fs as s
                where s.onk_usl_id = f.onk_usl_id);


analyze w_onk_usl_id_tmp;

---

delete from w_inv_mservice_onko_f as f
 where exists (select 1
                 from w_onk_usl_id_tmp as t
                where t.onk_usl_id = f.onk_usl_id);


analyze w_inv_mservice_onko_f;

---

insert into w_inv_mservice_onko_f
(
   onk_usl_id,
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
   smo_cd,
   mo_region_cd,
   mo_w_id,
   mo_id,
   mo_cd,
   lpu_region_cd,
   lpu_w_id,
   lpu_id,
   lpu_cd,
   mkb10_w_id,
   mkb10_id,
   mkb10_cd,
   ---
   n013_w_id,
   n013_id,
   n013_cd,
   n014_w_id,
   n014_id,
   n014_cd,
   n015_w_id,
   n015_id,
   n015_cd,
   n016_w_id,
   n016_id,
   n016_cd,
   n017_w_id,
   n017_id,
   n017_cd,
   ---
   sl_id,
   onk_sl_id,
   pptr_flg,
   start_dt,
   end_dt,
   active_flg,
   deleted_flg,
   insert_dttm,
   datasource
)
select o_usl.onk_usl_id,
       xx.period,
       dt.dt_id as dt_id,
       dt.day_dt as day_dt,
       xx.master_person_w_id,
       xx.master_person_id,
       xx.master_person_enp_hash,
       ---
       xx.smo_region_cd,
       xx.smo_w_id,
       xx.smo_id,
       xx.smo_cd,
       xx.mo_region_cd,
       xx.mo_w_id,
       xx.mo_id,
       xx.mo_cd,
       xx.lpu_region_cd,
       xx.lpu_w_id,
       xx.lpu_id,
       xx.lpu_cd,
       xx.mkb10_w_id,
       xx.mkb10_id,
       xx.mkb10_cd,
       ---
       n013.w_id as n013_w_id,
       n013.id as n013_id,
       n013.business_key as n013_cd,
       n014.w_id as n014_w_id,
       n014.id as n014_id,
       n014.business_key as n014_cd,
       n015.w_id as n015_w_id,
       n015.id as n015_id,
       n015.business_key as n015_cd,
       n016.w_id as n016_w_id,
       n016.id as n016_id,
       n016.business_key as n016_cd,
       n017.w_id as n017_w_id,
       n017.id as n017_id,
       n017.business_key as n017_cd,
       ---
       xx.sl_id,
       o_usl.onk_sl_id,
       case
          when o_usl.pptr_flg = 1 then 'Y'
          else 'N'
       end as pptr_flg,                       -- Признак проведения профилактики тошноты и рвотного рефлекса.
       xx.sl_in_dt as start_dt,
       xx.sl_out_dt as end_dt,
       case
          when xx.sl_out_dt >= current_date then 'Y'
          else 'N'
       end as active_flg,
       'N' as deleted_flg,
       coalesce(stmp.insert_dttm, localtimestamp) as insert_dttm,
       'dds.onk_usl' as datasource
  from w_inv_mservice_onko_fs as o_usl
       join w_inv_mcare_f as xx on (xx.o_sl_id = o_usl.onk_sl_id)
       join w_day_d as dt on (dt.day_dt = xx.sl_out_dt)
       join w_nsi_n013_d as n013 on (n013.id = o_usl.usl_tip_id
                                 and xx.sl_out_dt between n013.start_dt and n013.end_dt)
       join w_nsi_n014_d as n014 on (n014.id = o_usl.hir_tip_id
                                 and xx.sl_out_dt between n014.start_dt and n014.end_dt)
       join w_nsi_n015_d as n015 on (n015.id = o_usl.lek_tip_l_id
                                 and xx.sl_out_dt between n015.start_dt and n015.end_dt)
       join w_nsi_n016_d as n016 on (n016.id = o_usl.lek_tip_v_id
                                 and xx.sl_out_dt between n016.start_dt and n016.end_dt)
       join w_nsi_n017_d as n017 on (n017.id = o_usl.luch_tip_id
                                 and xx.sl_out_dt between n017.start_dt and n017.end_dt)
       left join w_onk_usl_id_tmp as stmp on (stmp.onk_usl_id = o_usl.onk_usl_id)
;


analyze w_inv_mservice_onko_f;
