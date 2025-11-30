/*
   Заполнение таблицы фактов w_risk_person_f - Риски пациентов
   Версия: 1
   Дата: 05.02.2024
   Автор: Борисенко Ю.
   Изменения:
      версия: 2.0 - 13.05.2024 - Богословский О. - адаптация для работы в ETL-потоке
      версия: 3.0 - 17.07.2024 - Богословский О. - KMP-3895 - Персональные риски, изменить поток в факт
*/

set search_path to dma_pre_oms, dma_calc;


truncate table w_risk_person_f;


insert into w_risk_person_f
(
   period,
   dt_id,
   day_dt,
   mo_w_id,
   mo_id,
   mo_cd,
   area_num,
   master_person_w_id,
   master_person_id,
   master_person_enp_hash,
   ---
   risk_w_id,
   risk_id,
   risk_class,
   hniz,
   hniz_dn,
   risk_value,
   ---
   start_dt,
   end_dt,
   active_flg,
   deleted_flg,
   datasource
)
with mo_null as
(
   select w_id,
          mo_id,
          mo_cd
     from w_mo_d
    where mo_id = 0
      and active_flg = 'Y'
),
mpers_null as
(
   select w_id,
          mperson_id,
          enp_hash
     from w_mperson_d
    where mperson_id = 0
      and active_flg = 'Y'
)
select to_date(rpr.predict_pd::text || '01', 'yyyymmdd')::varchar(10) as period,
       dt.dt_id,
       dt.day_dt,
       mo_null.w_id as mo_w_id,
       mo_null.mo_id,
       mo_null.mo_cd,
       'Нет врача' as area_num,
       coalesce(per.w_id, n_per.w_id) as master_person_w_id,
       coalesce(per.mperson_id, n_per.mperson_id) as master_person_id,
       coalesce(per.enp_hash, n_per.enp_hash) as master_person_enp_hash,
       ---
       rskd.w_id as risk_w_id,
       rskd.risk_id,
       rskd.level_priority as risk_class,
       coalesce(cgr.hniz, 'Не заполнено') as hniz,
       coalesce(cgr.hniz_dn, 'Не заполнено') as hniz_dn,
       rpr.risk_value,
       ---
       (date_trunc('month', dt.day_dt) - interval '1 month')::date - 1 as start_dt,
       date_trunc('month', dt.day_dt) as end_dt,
       'Y' as active_flg,
       'N' as deleted_flg,
       'ml.risk_prediction, ml_source.persons_cohort' as datasource
  from ml.risk_prediction as rpr
       join w_day_d as dt on (dt.day_dt = to_date(rpr.predict_pd::text || '01', 'yyyymmdd'))
       left join w_mperson_d as per on (per.mperson_id = rpr.master_person_id
                                    and dt.day_dt between per.start_dt and per.end_dt)
       join mpers_null as n_per on true
       join mo_null on true
       join w_risk_d as rskd on (rskd.risk_id = rpr.id_risk
                             and coalesce(rpr.risk_class, 0) = rskd.level_id
                             and dt.day_dt between rskd.start_dt and rskd.end_dt)
       left join (
                  select distinct   -- временно distinct т.к. данные в источнике задвоенны
                         master_person_id,
                         case
                            when (cohort_2001 = true or cohort_3001 = true) then 'БСК; '
                            else ''
                         end ||     -- cohort_2001 Подлежат ДН по ССЗ -> БСК / cohort_3001 остоят на ДН по ССЗ -> БСК
                               case
                                  when cohort_5001 = true then 'СД'
                                  else ''
                               end        -- Наличие экстренной госпитализации при Сахарном диабете -> СД
                                   as hniz,
                         -- поле "ДН по ХНИС" логика расчета в скрипте как выше: cohort_3001 БСК, cohort_5002 СД as hniz_dn
                         case
                            when cohort_3001 = true then 'БСК; '
                            else ''
                         end ||
                               case
                                  when cohort_5002 = true then 'СД; '
                                  else ''
                               end as hniz_dn
                    from ml_source.persons_cohort
                   where cohort_2001 = true
                      or cohort_3001 = true
                      or cohort_5001 = true
                 ) as cgr on (rpr.master_person_id = cgr.master_person_id)
;


analyze w_risk_person_f;
