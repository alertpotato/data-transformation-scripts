/*
   Заполнение таблицы ошибок загрузки фактов err_risk_ranking_fs
   Версия: 1
   Дата: 19.07.2024
   Автор: Богословский О.
*/

set search_path to dma_pre_oms, dma_calc;


insert into err_risk_ranking_fs
(
   predict_pd,
   attach_snils_doctor,
   det_flag,
   nsi_mo_id,
   mo_cd,
   ranking_date,
   rank_value,
   risk_class,
   risk_id,
   insert_dttm,
   update_dttm
)
select s.predict_pd,
       s.attach_snils_doctor,
       s.det_flag,
       s.nsi_mo_id,
       s.mo_cd,
       s.ranking_date,
       s.rank_value,
       s.risk_class,
       s.risk_id,
       s.insert_dttm,
       s.update_dttm
  from w_risk_ranking_fs as s
 where not exists (select 1
                     from w_risk_ranking_fs as rnk
                          join w_day_d as dt on (dt.day_dt = rnk.ranking_date)
                          join ml_nsi.ml_risk_levels as lvl on (lvl.id = rnk.risk_class)
                          join w_mo_d as mo on (rnk.nsi_mo_id = mo.mo_id
                                            and rnk.ranking_date between mo.start_dt and mo.end_dt)
                    where rnk.predict_pd = s.predict_pd
                      and rnk.attach_snils_doctor = s.attach_snils_doctor
                      and rnk.det_flag = s.det_flag
                      and rnk.mo_cd = s.mo_cd)
;
