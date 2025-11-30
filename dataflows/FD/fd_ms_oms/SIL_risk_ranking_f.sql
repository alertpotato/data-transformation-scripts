/*
   Заполнение таблицы фактов w_risk_ranking_f - Организационные риски участков
   Версия: 1
   Дата: 19.07.2024
   Автор: Богословский О.
   Изменения:
*/

set search_path to dma_pre_oms, dma_calc;


truncate table w_ranking_id_tmp;


insert into w_ranking_id_tmp
(
   predict_pd,
   attach_snils_doctor,
   det_flag,
   mo_cd,
   insert_dttm
)
select f.period,
       f.area_num,
       f.det_flag,
       f.mo_cd,
       f.insert_dttm
  from w_risk_ranking_f as f
 where exists (select 1
                 from w_risk_ranking_fs as s
                where s.predict_pd = f.period
                  and s.attach_snils_doctor = f.area_num
                  and s.det_flag = f.det_flag
                  and s.mo_cd = f.mo_cd);


analyze w_ranking_id_tmp;


---


delete from w_risk_ranking_f as f
 where exists (select 1
                 from w_ranking_id_tmp as t
                where t.predict_pd = f.period
                  and t.attach_snils_doctor = f.area_num
                  and t.det_flag = f.det_flag
                  and t.mo_cd = f.mo_cd);


analyze w_risk_ranking_f;


---


insert into w_risk_ranking_f
(
   period,
   dt_id,
   day_dt,
   mo_w_id,
   mo_id,
   mo_cd,
   area_num,
   det_flag,
   rank_value,
   risk_class,
   risk_description,
   start_dt,
   end_dt,
   active_flg,
   deleted_flg,
   datasource,
   insert_dttm
)
select rnk.predict_pd as period,
       dt.dt_id,
       dt.day_dt,
       mo.w_id as mo_w_id,
       mo.mo_id,
       mo.mo_cd,
       rnk.attach_snils_doctor as area_num,
       rnk.det_flag,
       rnk.rank_value,
       rnk.risk_class,
       lvl.name as risk_description,
       (date_trunc('month', dt.day_dt) - interval '1 month')::date as start_dt,
       date_trunc('month', dt.day_dt)::date - 1 as end_dt,
      'Y' as active_flg,
      'N' as deleted_flg,
      'ml.org_area_ranking, ml_nsi.ml_risk_levels' as datasource,
       coalesce(stmp.insert_dttm, localtimestamp) as insert_dttm
  from w_risk_ranking_fs as rnk
       join w_day_d as dt on (dt.day_dt = rnk.ranking_date)
       join ml_nsi.ml_risk_levels as lvl on (lvl.id = rnk.risk_class)
       join w_mo_d as mo on (rnk.nsi_mo_id = mo.mo_id
                         and rnk.ranking_date between mo.start_dt and mo.end_dt)
       left join w_ranking_id_tmp as stmp on (stmp.predict_pd = rnk.predict_pd
                                          and stmp.attach_snils_doctor = rnk.attach_snils_doctor
                                          and stmp.det_flag = rnk.det_flag
                                          and stmp.mo_cd = rnk.mo_cd)
;


analyze w_risk_ranking_f;
