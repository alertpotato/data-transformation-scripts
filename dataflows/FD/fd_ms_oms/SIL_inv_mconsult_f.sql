/*
   Заполнение таблицы фактов Проведенные консилиумы
   Версия: 5
   Дата: 19.02.2024
   Автор: Богословский О.
   Изменения:
      версия: 6.0 - 27.06.2024 - Богословский О. - KMP-3768 - Изменить расчет поля smo_region_cd в w_inv_mcare_f
*/

set search_path to dma_pre_oms, dma_calc;


truncate table w_cons_id_tmp;


insert into w_cons_id_tmp
(
   cons_id,
   insert_dttm
)
select f.cons_id,
       f.insert_dttm
  from w_inv_mconsult_f as f
 where exists (select 1
                 from w_inv_mconsult_fs as s
                where s.cons_id = f.cons_id);


analyze w_cons_id_tmp;


---


delete from w_inv_mconsult_f as f
 where exists (select 1
                 from w_cons_id_tmp as t
                where t.cons_id = f.cons_id);


analyze w_inv_mconsult_f;


---


insert into w_inv_mconsult_f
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
   mo_сd,
   cons_id,
   cons_name,
   sl_id,
   start_dt,
   end_dt,
   active_flg,
   deleted_flg,
   datasource,
   insert_dttm
)
select to_date(xx.period_cd || '01', 'yyyymmdd')::varchar(10) as period,
       dt.dt_id,
       xx.cons_dt,
       coalesce(mp.w_id, 0) as master_person_w_id,
       xx.master_person_id,
       coalesce(mp.enp_hash, '0') as master_person_enp_hash,
       mc.smo_region_cd,
       mc.smo_w_id,
       mc.smo_id,
       mc.smo_cd,
       mc.lpu_w_id,
       mc.lpu_id,
       mc.lpu_cd,
       coalesce(mc.mo_w_id, 2) as mo_w_id,
       coalesce(mc.mo_id, 0) as mo_id,
       coalesce(mc.mo_cd, '0') as mo_сd,
       xx.cons_id,
       n019.name as cons_name,
       xx.sl_id,
       xx.cons_dt as start_dt,
       xx.cons_dt as end_dt,
       'Y',
       'N',
       'w_inv_mconsult_fs',
       coalesce(stmp.insert_dttm, localtimestamp) as insert_dttm
  from w_inv_mconsult_fs as xx
       left join w_cons_id_tmp as stmp on (stmp.cons_id = xx.cons_id)
       join w_inv_mcare_f as mc on (mc.sl_id = xx.sl_id)
       join dds.nsi_n019 as n019 on (xx.pr_cons_id = n019.id)
       left join w_mperson_d as mp on (xx.master_person_id = mp.mperson_id)
       join w_day_d as dt on (dt.day_dt = xx.cons_dt)
;


analyze w_inv_mconsult_f;
