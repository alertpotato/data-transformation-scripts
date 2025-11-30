/*
   Заполнение таблицы фактов w_refusal_onko_f - Сведения об имеющихся противопоказаниях и отказах
   Версия: 1
   Дата: 16.04.2024
   Автор: Богословский О.
   Изменения:
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_refusal_id_tmp;

insert into w_refusal_id_tmp
(
   refusal_id,
   insert_dttm
)
select f.refusal_id,
       f.insert_dttm
  from w_refusal_onko_f as f
 where exists (select 1
                 from w_refusal_onko_fs as s
                where s.refusal_id = f.refusal_id);


analyze w_refusal_id_tmp;

---

delete from w_refusal_onko_f as f
 where exists (select 1
                 from w_refusal_id_tmp as t
                where t.refusal_id = f.refusal_id);


analyze w_refusal_onko_f;

---

insert into w_refusal_onko_f
(
   refusal_id,
   onk_sl_id,
   period,
   day_dt,
   n001_w_id,
   n001_id,
   n001_business_key,
   datasource,
   insert_dttm
)
select fs.refusal_id,
       fs.onk_sl_id,
       to_date(fs.period_cd || '01', 'yyyymmdd')::varchar(10) as period,
       dt.day_dt,
       n001.w_id,
       n001.id,
       n001.business_key,
       'dds.b_prot' as datasource,
       coalesce(stmp.insert_dttm, localtimestamp) as insert_dttm
  from w_refusal_onko_fs as fs
       join w_day_d as dt on (fs.prot_dt = dt.day_dt)
       join w_nsi_n001_d as n001 on (fs.prot_id = n001.id
                                 and fs.prot_dt between n001.start_dt and n001.end_dt)
       left join w_refusal_id_tmp as stmp on (stmp.refusal_id = fs.refusal_id)
;


analyze w_refusal_onko_f;
