/*
   Заполнение таблицы фактов w_inv_sanction_f - Сведения о санкциях
   Версия: 1
   Дата: 18.03.2024
   Автор: Борисенко Ю.
   Изменения:
      версия: 2.0 - 08.04.2024 - Богословский О. - инкрементальное обновление
      версия: 3.0 - 27.06.2024 - Богословский О. - KMP-3768 - Изменить расчет поля smo_region_cd в w_inv_mcare_f
*/

set search_path to dma_pre_oms, dma_calc;

---

truncate table w_sanction_id_tmp;

insert into w_sanction_id_tmp
(
   sanction_id,
   insert_dttm
)
select f.sanction_id,
       f.insert_dttm
  from w_inv_sanction_f as f
 where exists (select 1
                 from w_inv_sanction_fs as s
                where s.sanction_id = f.sanction_id);


analyze w_sanction_id_tmp;

---

delete from w_inv_sanction_f as f
 where exists (select 1
                 from w_sanction_id_tmp as t
                where t.sanction_id = f.sanction_id);


analyze w_inv_sanction_f;

---

insert into w_inv_sanction_f
(
   period,
   dt_id,
   day_dt,
   ---
   smo_region_cd,
   smo_w_id,
   smo_id,
   smo_cd,
   mo_w_id,
   mo_id,
   mo_cd,
   lpu_w_id,
   lpu_id,
   lpu_cd,
   ---
   f006_w_id,
   f006_id,
   f006_cd,
   f014_w_id,
   f014_id,
   f014_cd,
   ---
   sanction_id,
   sanction_cd,
   sanction_sum,
   sanction_penalty,
   sanction_source_cd,
   sanction_comment,
   sl_id,
   z_sl_id,
   num_act,
   ---
   start_dt,
   end_dt,
   active_flg,
   deleted_flg,
   datasource,
   insert_dttm
)
select to_date(san.period_cd || '01', 'yyyymmdd')::varchar(10) as period,
       dt.dt_id,
       dt.day_dt,
       ---
       org.smo_region_cd,
       org.smo_w_id,
       org.smo_id,
       org.smo_cd,
       org.mo_w_id,
       org.mo_id,
       org.mo_cd,
       org.lpu_w_id,
       org.lpu_id,
       org.lpu_cd,
       ---
       f006.w_id as f006_w_id,
       f006.id as f006_id,
       f006.business_key as f006_cd,
       f014.w_id as f014_w_id,
       f014.id as f014_id,
       f014.business_key as f014_cd,
       ---
       san.sanction_id,
       san.s_code as sanction_cd,
       coalesce(san.s_sum, 0) as sanction_sum,
       coalesce(san.straf, 0) as sanction_penalty,
       san.s_ist_cd as sanction_source_cd,
       san.s_com as sanction_com,
       san.sl_id as sl_id,
       san.z_sl_id as z_sl_id,
       san.num_act,
       ---
       san.act_dt as start_dt,
       san.act_dt as end_dt,
       case
          when san.act_dt >= current_date then 'Y'
          else 'N'
       end as active_flg,
       'N' as deleted_flg,
       'dds.sank' as datasource,
       coalesce(stmp.insert_dttm, localtimestamp) as insert_dttm
  from w_inv_sanction_fs as san
       join w_day_d as dt on (san.act_dt = dt.day_dt)
       join w_nsi_f006_d as f006 on (f006.id = san.s_tip_id
                                 and san.act_dt between f006.start_dt and f006.end_dt)
       join w_nsi_f014_d as f014 on (f014.id = san.s_osn_id
                                 and san.act_dt between f014.start_dt and f014.end_dt)
       join (
             select distinct on (z_sl_id)
                    z_sl_id,
                    smo_region_cd,
                    smo_w_id,
                    smo_id,
                    smo_cd,
                    mo_w_id,
                    mo_id,
                    mo_cd,
                    lpu_w_id,
                    lpu_id,
                    lpu_cd
               from w_inv_mcare_f
              order by z_sl_id,
                       w_id desc
            ) as org on (san.z_sl_id = org.z_sl_id)
       left join w_sanction_id_tmp as stmp on (stmp.sanction_id = san.sanction_id)
 where san.period_cd is not null
;


analyze w_inv_sanction_f;
