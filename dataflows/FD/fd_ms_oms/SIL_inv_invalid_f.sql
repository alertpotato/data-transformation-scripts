/*
   Заполнение таблицы фактов w_inv_invalid_f - Реестр назначения инвалидности пациентам
   Версия: 1
   Дата: 12.03.2024
   Автор: Борисенко Ю.
   Изменения:
      версия: 2.0 - 23.04.2024 - Борисенко Ю. - KMP-2851 Доработка требований к таблице фактов w_inv_invalid_f
      версия: 3.0 - 26.04.2024 - Богословский О. - адаптация для работы в ETL-потоке
*/

set search_path to dma_pre_oms, dma_calc;


truncate table w_inv_record_id_tmp;


insert into w_inv_record_id_tmp
(
   inv_record_id,
   insert_dttm
)
select f.inv_record_id,
       f.insert_dttm
  from w_inv_invalid_f as f
 where exists (select 1
                 from w_inv_invalid_fs as s
                where s.inv_record_id = f.inv_record_id);


analyze w_inv_record_id_tmp;


---


delete from w_inv_invalid_f as f
 where exists (select 1
                 from w_inv_record_id_tmp as t
                where t.inv_record_id = f.inv_record_id);


analyze w_inv_invalid_f;


---


insert into w_inv_invalid_f
(
   inv_record_id,
   period,
   dt_id,
   day_dt,
   master_person_w_id,
   master_person_id,
   master_person_enp_hash,
   person_id,
   det_flg,
   inv_group,
   start_dt,
   end_dt,
   active_flg,
   deleted_flg,
   datasource,
   insert_dttm
)
with mp_zero as
(
   select w_id,
          mperson_id,
          enp_hash
     from w_mperson_d
    where mperson_id = 0
    order by end_dt desc, w_id desc
    limit 1
)
select inv.inv_record_id,
       to_date(inv.period_cd || '01', 'yyyymmdd')::varchar(10) as period,
       dt.dt_id,
       dt.day_dt,
       coalesce(mp.w_id, mp_zero.w_id) as master_person_w_id,
       coalesce(mp.mperson_id, mp_zero.mperson_id) as master_person_id,
       coalesce(mp.enp_hash, mp_zero.enp_hash) as master_person_enp_hash,
       inv.person_id,
       case
          when inv.inv_group = 4 then 'Y'
          else 'N'
       end as det_flg,
       coalesce(inv.inv_group, 0) as inv_group,
       inv.start_dt,
       inv.end_dt,
       case
          when inv.end_dt >= current_date then 'Y'
          else 'N'
       end as active_flg,
       'N' as deleted_flg,
       'dds.person_inv' as datasource,
       coalesce(stmp.insert_dttm, localtimestamp) as insert_dttm
  from w_inv_invalid_fs as inv
       left join w_inv_record_id_tmp as stmp on (stmp.inv_record_id = inv.inv_record_id)
       join w_day_d as dt on (dt.day_dt = inv.start_dt)
       left join w_mperson_d as mp on (inv.master_person_id = mp.mperson_id
                                   and inv.start_dt between mp.start_dt and mp.end_dt)
       join mp_zero on true
;


analyze w_inv_invalid_f;
