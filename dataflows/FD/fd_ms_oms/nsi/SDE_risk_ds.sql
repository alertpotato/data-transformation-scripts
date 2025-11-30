/*
   Заполнение вспомогательной таблицы dma_calc.w_risk_ds  - Измерение Справочник рисков
   Версия: 1
   Дата: 01.08.2023
   Автор: Богословский О.
   Изменения:
      версия: 2.0 - 08.05.2024 - Богословский О. - переход на инкрементальное обновление
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_risk_ds;

insert into w_risk_ds
(
   level_id,
   level_priority,
   level_name,
   level_lower_bound,
   level_upper_bound,
   risk_id,
   risk_name,
   risk_description,
   model_id,
   model_version,
   model_description,
   group_id,
   group_name,
   group_description
)
select coalesce(rlv.id, 0) as level_id,
       bnd.id_priority as level_priority,
       coalesce(rlv.name, 'Не определено') as level_name,
       bnd.lower_bound as level_lower_bound,
       bnd.upper_bound as level_upper_bound,
       rsk.id as risk_id,
       rsk.name as risk_name,
       rsk.description as risk_description,
       coalesce(rmdd.id_model, 0)  as model_id,
       coalesce(rmdd.version, 0) as model_version,
       coalesce(rmd.description, 'Не определено') as model_description,
       coalesce(rgr.id, 0) as group_id,
       coalesce(rgr.name, 'Не определено') as group_name,
       coalesce(rgr.description, 'Не определено') as group_description
  from ml_nsi.ml_risk as rsk
       left join ml_nsi.ml_risk_models_deployments as rmdd on (rsk.id = rmdd.id_risk)  -- Текущий статус моделей
       left join ml_nsi.ml_risk_bounds as bnd on (bnd.id_risk = rsk.id
                                              and bnd.id_model = rmdd.id_model
                                              and bnd.version = rmdd.version)          -- Пороги риска
       left join ml_nsi.ml_risk_levels as rlv on (rlv.id = bnd.id_priority)            -- Справочник уровней риска
       left join ml_nsi.ml_risk_group as rgr on (rgr.id = rsk.id_risk_group)           -- Справочник группы риска
       left join ml_nsi.ml_risk_models as rmd on (rmd.id_model = rmdd.id_model
                                              and rmd.id_risk = rmdd.id_risk
                                              and rmd.version = rmdd.version)
 where rmdd.id_deployment = (select max(id_deployment)
                               from ml_nsi.ml_risk_models_deployments)                 -- отбираем только модели в проде
;
