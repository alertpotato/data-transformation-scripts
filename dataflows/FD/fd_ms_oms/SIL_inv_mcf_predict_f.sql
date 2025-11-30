/*
   Скрипт заполнения таблицы w_inv_mcf_predict_f 'Факт - прогноз использование лекарственных средств' в схеме dma_pre_oms
   Версия: 0.1
   Дата: 11.09.2023
   Автор: Борисенко Ю
   Изменение:
      Версия: 0.3 - 28.10.2023 - Борисенко Ю.
      Версия: 1.0 - 08.12.2023 - Богословский О. - рефакторинг для DAG
      Версия: 5.0 - 14.12.2023 - Борисенко Ю. - исправления по задаче KMP-2235
      Версия: 6.0 - 22.01.2024 - Богословский О. - изменения по задаче KMP-2521
      Версия: 7.0 - 01.03.2024 - Богословский О. - удалено ограничение регионов KMP-2775
*/

-- select localtimestamp;

set search_path to dma_pre_oms, dma_calc;


truncate w_inv_mcf_predict_f restart identity;


insert into w_inv_mcf_predict_f
(
   forecast_day_dt,              -- Дата начала прогнозируемого периода
   period,
   dt_id,
   day_dt,                       -- Дата факта/события
   forecast_master_person_id,    -- индентификатор пациента для виртуальных пациентов префикс reg_
   lpu_region_cd,
   lpu_w_id,
   lpu_id,
   lpu_сd,
   nosology_rubric_cd,
   nosology_rubric_name,
   n013_w_id,
   n013_id,
   n013_cd,
   n020_w_id,
   n020_id,
   n020_cd,
   v024_w_id,
   v024_id,
   v024_cd,
   sl_id,
   sl_dt,
   first_plt_flg,                -- Признак случая, где впервые применили ПЛТ. Y - первый, N - не первый
   sheme_flg,                    -- Признак соответствия выбранной схемы рекомендованной Минздравом
   qty_mgi_norm,                 -- Количество проведений МГИ по норме
   last_mgi_dt,                  -- Дата последнего проведения МГИ
   qty_mgi,
   esklp_id,                     -- Идентификатор справочника цен медпрепарата
   mnf_country_name,             -- Производитель - страна
   manufacturer_name,            -- Производитель ЛС
   lek_form_norm_name,           -- Название нормализованной лекарственной формы
   qty_active_substance,         -- Количество действующего вещества
   volime_active_substance,      -- Сведения о единице измерения дозировки.
   qty_mg_mnn,                   -- Количество медпрепарата, в мг
   qty_pack_mnn,                 -- Количество потребительских единиц, подсчитанных алгоритмом подбора оптимальной упаковки, которое применялось в данном случае, в шт
   cost_mnn_dose,                -- Стоимость медпрепарата
   start_dt,
   end_dt,
   active_flg,
   deleted_flg,
   datasource
)
with v024_1 as
(
 select w_id
   from w_nsi_v024_d
  where id = -1
  limit 1
)
select fore.day_dt_forecast as forecast_day_dt,
       date_trunc('month', dt.day_dt)::varchar(10) as period,
       dt.dt_id,
       dt.day_dt,
       fore.master_person_id as forecast_master_person_id,
       fore.smo_region_cd as lpu_region_cd,
       null as lpu_w_id,
       null as lpu_id,
       null as lpu_сd,
       mkb.nosology_rubric_cd,
       mkb.nosology_short_name,
       n013.w_id as n013_w_id,
       n013.id as n013_id,
       n013.business_key as n013_cd,
       n020.w_id as n020_w_id,
       n020.id as n020_id,
       n020.business_key as n_cd,
       coalesce(v024_newp.w_id, v024_1.w_id) as v024_w_id,
       coalesce(v024_newp.id, -1) as v024_id,
       coalesce(v024_newp.business_key, '-1') as v024_cd,
       fore.sl_id,                              -- Идентификатор случая, виртуальные случаи имеют отрицательное значение
       fore.start_date as sl_in_dt,             -- Дата случая
       'X' as first_plt_flg,                    -- Признак случая, где впервые применили ПЛТ. Y - первый, N - не первый
       'Y' as sheme_flg,                        -- Признак соответствия выбранной схемы рекомендованной Минздравом
       0 as qty_mgi_norm ,                         -- Количество проведений МГИ по норме
       null as last_mgi_dt,                     -- Дата последнего проведения МГИ
       0 as qty_mgi,
       fore.id_prices as esklp_id,              -- Уникальный индентификатор ЛП
       fore.manufacturer_country_name as mnf_country_name,     -- Производитель - страна
       fore.manufacturer_name,
       fore.lek_form_norm_name,                 -- Название нормализованной лекарственной формы
       fore.qty_active_substance,               -- Количество действующего вещества
       fore.volime_active_substance,
       fore.dose_all_mlg as qty_mg_mnn,         -- Количество медпрепарата, в мг
       fore.in_pak as qty_pack_mnn,             -- Количество потребительских единиц, подсчитанных алгоритмом подбора оптимальной упаковки, которое применялось в данном случае, в шт
       fore.price_dose as cost_mnn_dose,        -- Стоимость медпрепарата
       fore.start_date,
       fore.start_date as end_dt,
       'Y' as active_flg,
       'N' as deleted_flg,
       'forecast_prices_pac'
  from dma_lek.piton_ppls_ppls_forecast_prices_pac as fore
       join w_nsi_n013_d as n013 on (n013.business_key = '2')
       join w_day_d as dt on (fore.start_date = dt.day_dt
                          and fore.sl_id < 0)
       join w_nsi_mkb10_d as mkb on (fore.ds = mkb.nosology_rubric_cd
                                 and mkb.nosology_rubric_cd = mkb.cd)
                                 and mkb.nosology_rubric_cd in ('C16', 'C18', 'C19', 'C34', 'C50', 'C61') -- ограничения на период ОПЭ
       join w_nsi_n020_d as n020 on (n020.business_key = fore.regnum
                                 and fore.start_date between n020.start_dt and n020.end_dt)
       left join w_nsi_v024_d as v024_newp on (coalesce(fore.cycle_sh, '0') = v024_newp.business_key
                                           and fore.day_dt_forecast - 1 between v024_newp.start_dt and v024_newp.end_dt)
       left join v024_1 as v024_1 on true
 where fore.qty_active_substance is not null
   and fore.day_dt_forecast = '2023-05-01'::date
;


analyze w_inv_mcf_predict_f;
