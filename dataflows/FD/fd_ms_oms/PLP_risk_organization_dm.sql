/*
   Скрипт наполнения таблицы w_risk_organization_dm - Витрина - Организационные риски
   Версия: 1
   Автор: Богословский О.
   Дата: 19.07.2024
   Изменение:
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;


truncate table w_risk_organization_dm;


insert into w_risk_organization_dm
(
   ranking_date,
   region_cd,
   region_name,
   mo_cd,
   mo_full_name,
   attach_snils_doctor,
   ml_risk,
   qty_mo,
   qty_att,
   attach_area_count,
   org_risk_rank_area,
   risk_class,
   em_sl_persent,
   for_pom_2_persent,
   persons_count,
   average_age,
   cardio_dn_persent,
   onko_dn_persent,
   sd_dn_persent,
   busy_rate_persent,
   cardio_sl_per_terapy,
   sd_sl_per_terapy,
   nevrolog_sl_per_terapy,
   onko_sl_per_terapy
)
with ranking as
(
select rnk.day_dt as ranking_date,
       mo.region_cd,
       mo.region_name,
       mo.mo_cd,
       mo.mo_short_name,
       rnk.area_num as attach_snils_doctor,
       count(distinct mo.mo_cd) as qty_mo,
       count(distinct rnk.area_num) as attach_area_count,
       max(rnk.rank_value) as org_risk_rank_area,
       max(rnk.risk_class) as risk_class
  from w_risk_ranking_f as rnk
       join w_mo_d as mo on (rnk.mo_cd = mo.mo_cd
                         and rnk.day_dt between mo.start_dt and mo.end_dt)
 where rnk.det_flag != 'Y'
 group by rnk.day_dt,
          mo.region_cd,
          mo.region_name,
          mo.mo_cd,
          mo.mo_short_name,
          rnk.area_num
),
features as
(
select ar.ranking_date,
       mo.region_cd,
       mo.region_name,
       mo.mo_cd,
       mo.mo_short_name,
       coalesce(ar.attach_snils_doctor, '0') as attach_snils_doctor,
       ar.em_sl_persent,
       ar.for_pom_2_persent,
       ar.persons_count,
       ar.average_age,
       ar.cardio_dn_persent,
       ar.onko_dn_persent,
       ar.sd_dn_persent,
       ar.busy_rate_persent,
       ar.cardio_sl_per_terapy,
       ar.sd_sl_per_terapy,
       ar.nevrolog_sl_per_terapy,
       ar.onko_sl_per_terapy
  from ml.org_area_features as ar
       left join w_mo_d as mo on (ar.ogrn = mo.ogrn
                              and ar.ranking_date between start_dt and end_dt)
   where not ar.det_flag
),
att as
(
select erzl.period::date as ranking_date,
       mo.region_cd,
       mo.region_name,
       mo.mo_cd,
       mo.mo_short_name,
       erzl.snils_doctor as attach_snils_doctor,
       qty_oip as qty
  from w_mo_attach_count as erzl
       join w_mo_d as mo on (mo.mo_cd = erzl.mo_code
                         and erzl.period::date between mo.start_dt and mo.end_dt)
)
select ranking.ranking_date,
       ranking.region_cd::smallint as region_cd,
       ranking.region_name,
       ranking.mo_cd,
       ranking.mo_short_name,
       ranking.attach_snils_doctor,
       null as ml_risk,                      -- Суммарный ml риск
       ranking.qty_mo,                       -- Количество МО (в разрезе Региона)
       coalesce(att.qty, 0) as qty_att,      -- Количество прикрепленных по ЕРЗЛ (в разрезе участка)
       ranking.attach_area_count,            -- Количество прикрепленных по рискам (в разрезе участка)
       ranking.org_risk_rank_area,           -- Организационный риск МО - значение ранга участка
       ranking.risk_class,                   -- Уровень риска участка
       features.em_sl_persent,               -- Процент экстренных случаев (экстренные госпитализации) по прикрепленным пациентам
       features.for_pom_2_persent,           -- Процент неотложных случаев (амбулаторно) по прикрепленным
       features.persons_count,               -- Прикрепленных к участку
       features.average_age,                 -- Cредний возраст прикрепленных
       features.cardio_dn_persent,           -- Процент пациентов на ДН по БСК
       features.onko_dn_persent,             -- Процент пациентов на ДН по Онкологии
       features.sd_dn_persent,               -- Процент пациентов на ДН по сахарный диабет
       features.busy_rate_persent,           -- Процент занятых ставок организации
       features.cardio_sl_per_terapy,        -- Отношение количества посещений кардиолога на 10 посещений терапевта
       features.sd_sl_per_terapy,            -- Отношение количества посещений эндокринолога на 10 посещений терапевта
       features.nevrolog_sl_per_terapy,      -- Отношение количества посещений невролога на 10 посещений терапевта
       features.onko_sl_per_terapy           -- Отношение количества посещений онколога на 10 посещений терапевта
  from ranking
       left join features on (ranking.ranking_date = features.ranking_date
                          and ranking.region_cd = features.region_cd
                          and ranking.region_name = features.region_name
                          and ranking.mo_cd = features.mo_cd
                          and ranking.mo_short_name = features.mo_short_name
                          and ranking.attach_snils_doctor = features.attach_snils_doctor)
       left join att on (ranking.ranking_date = (att.ranking_date + interval '1 month')::date
                     and ranking.region_cd = att.region_cd
                     and ranking.region_name = att.region_name
                     and ranking.mo_cd = att.mo_cd
                     and ranking.mo_short_name = att.mo_short_name
                     and ranking.attach_snils_doctor= att.attach_snils_doctor)
;


analyze w_risk_organization_dm;
