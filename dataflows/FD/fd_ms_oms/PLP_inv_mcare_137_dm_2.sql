/*
   Показатели 2 для Витрины Отчетность по Пр.137 МЗ РФ
   Версия: 1
   Дата: 07.12.2023
   Автор: Борисенко Ю.
   Изменения:
      Версия: 2 - 20.10.2023 - Богословский О.
*/

-- select localtimestamp;

set search_path to dma_oms, dma_pre_oms, dma_calc;

truncate table w_inv_137_2;


insert into w_inv_137_2
(
  period,
  dt_id,
  sch_year,
  sch_month,
  sl_in_dt,
  sl_out_dt,
  master_person_id,
  smo_id,
  mo_id,
  lpu_id,
  oplata_cd,
  ds_id,
  ds_v_cd,
  usl_ok_id,
  cost_add_fl,
  z_sl_id,
  for_pom_id,
  sl_id,
  sum_m,
  sump
)
select zsl.period_cd as period,
       zsl.z_2_dt as dt_id,            -- Дата факта
       sch.year as sch_year,           -- отчетный год
       sch.month as sch_month,         -- отчетный месяц
       sl.in_dt as sl_in_dt,
       sl.out_dt as sl_out_dt,
       zsl.master_person_id,
       sch.plat_id as smo_id,
       sch.mo_id,
       zsl.lpu_id,
       zsl.oplata_cd,                  -- Оплата случая оказания медпомощи: 0 – не принято решение об оплате, 1 – полная, 2 – полный отказ, 3 – частичный отказ.
       sds.ds_id,                      -- Диагноз
       sds.ds_v_cd,                    -- Код вида диагноза (0-Диагноз первичный, 1-Диагноз основной, 2-Диагноз сопутствующего заболевания, 3-Диагноз осложнения заболевания, 9 - Диагноз по которому производилось лечение (РМП) )
       v006.id as usl_ok_id,           -- Код условия оказания медицинской помощи (IDUMP) 1-Стационарно, 2-В дневном стационаре
       case
          when sca.sl_id is null then 0
          else 1
       end as cost_add_fl,             -- флаг признак что были услуги повышаюшие стоимость, из перечня услуг
       zsl.id as z_sl_id,              -- Идентификатор законченного случая)
       zsl.for_pom_id,                 -- добавил для задачи по ДН
       sl.id as sl_id,                 -- Идентификатор случая ::int8
       sl.sum_m,                       -- Стоимость случая выставленная к оплате.
       coalesce(zsl.sump, 0)::numeric(17, 4) as sump  -- Стоимость оказанной медпомощи
  from dds.schet as sch
       join dds.z_sl as zsl on (sch.id = zsl.schet_id)
       join dds.sl as sl on (zsl.id = sl.z_sl_id)
       join w_nsi_v006_d as v006 on (zsl.usl_ok_id = v006.id
                                 and zsl.z_2_dt between v006.start_dt and v006.end_dt)
       join dds.sl_ds as sds on (sl.id = sds.sl_id)
       left join w_inv_137_1 as sca on (sl.id = sca.sl_id);


analyze w_inv_137_2;
