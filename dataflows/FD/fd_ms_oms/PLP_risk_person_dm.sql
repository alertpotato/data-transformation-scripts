/*
   Скрипт наполнения таблицы w_risk_person_dm - Витрина - Риски пациентов
   Версия: 1
   Автор: Борисенко Ю.
   Дата: 07.02.2024
   Изменение:
      версия: 2.0 - 07.02.2024 - Борисенко Ю. - KMP-2640 - Риски - наполнения данными
      версия: 3.0 - 14.05.2024 - Богословский О. - адаптация для работы в потоке
      версия: 4.0 - 28.06.2024 - Земсков С. - KMP-3813 - переименовать поля и изменить логику их заполнения w_risk_person_dm
      версия: 5.0 - 11.07.2024 - Земсков С. - KMP-3892 - Добавление в проект рисков региона прикрепления для МО...
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;


truncate table w_risk_person_dm;


insert into w_risk_person_dm
(
   period,
   master_person_id,
   risk_smo_region_cd,           -- KMP-3813
   risk_smo_region_name,         -- KMP-3813
   mo_region_cd,                 -- KMP-3892
   mo_region_name,               -- KMP-3892
   mo_cd,
   mo_short_name,
   attach_snils_doctor,
   risk_id,
   risk_description,
   levels_name,
   risk_class,
   risk_value,
   hniz,
   hniz_dn
)
select rp.period,
       rp.master_person_id,
       mlp.smo_region as risk_smo_region_cd,    -- KMP-3813
       f010.name as risk_smo_region_name,       -- KMP-3813
       mo.region_cd as mo_region_cd,            -- KMP-3892
       mo.region_name as mo_region_name,        -- KMP-3892
       mo.mo_cd,
       mo.mo_short_name as mo_short_name,
       rp.area_num as attach_snils_doctor,
       rp.risk_id,
       rd.risk_description,
       rd.level_name as levels_name,
       rp.risk_class,
       rp.risk_value,
       rp.hniz,
       rp.hniz_dn
  from w_risk_person_f as rp
       join ml_source.persons as mlp on (mlp.master_person_id = rp.master_person_id)   -- KMP-3813
       join dds.nsi_f010 as f010 on (f010.cd = mlp.smo_region)                         -- KMP-3813
       join w_mo_d as mo on (rp.mo_w_id = mo.w_id)
       left join w_risk_d as rd on (rp.risk_id = rd.risk_id
                                and rp.risk_class = rd.level_id
                                and rp.day_dt between rd.start_dt and rd.end_dt)
;


analyze w_risk_person_dm;
