/*
   Этап 4 - Питон расчет прогноза - потребления ЛС в мг - Расчет (ч.2)
   Версия: 0.1
   Дата: 14.10.2023
   Автор: Борисенко Ю
   Изменения:
      версия: 1.0 - 15.11.2023 - Богословский О. - полный рефакторинг для DAG
      версия: 2.0 - 21.11.2023 - Богословский О. - замена "union all" на "union"
      версия: 3.0 - 29.11.2023 - Устинов К.
      версия: 4.0 - 20.12.2023 - Борисенко Ю. - KMP-2310 1. строка 20-34 - ограничения на 4 таблицы, удаление даанных вне прогнозного периода
                                                следует исключить шаг 03_02_plp_delete_out_period.sql
      версия: 5.0 - 07.02.2024 - Борисенко Ю. - KMP-2652 -заменить npolis на master_person_id
      версия: 6.0 - 04.06.2024 - Борисенко Ю. - случай прописывается на раннем этапе, антропометрия берется из справочника
      версия: 7.0 - 26.06.2024 - Борисенко Ю. - KMP-3739 - Изменить шаги потока fd_plp_oms
*/

set search_path to dma_lek;

truncate table piton_ppls_ppls_forecast; -- данные накапливаются


insert into piton_ppls_ppls_forecast
(
   src,
   region_cd,
   ds,
   grp_code,
   master_person_id,
   cycle_sh,
   start_date,
   code_sh,
   ed_izm,
   regnum,
   mnn,
   daily_dose_max,
   loading_dose,
   loading_inj_flg,
   qty_inj_all,
   qty_inj_no_loading_dose,
   wei,
   bsa,
   dose_all_mlg,
   price_1ed_median,
   cost_all_mlg,
   route_adm,
   sl_id
)
select sl.src,             -- эра
       sl.region_cd,
       sl.ds,
       sl.grp_code,        -- синтетическая группа
       sl.master_person_id,
       sl.cycle_sh,        -- схема лечения
       sl.start_date,
       pln.code_sh,
       pln.ed_izm,         -- Единицы назначения
       pln.regnum,         -- Идентификатор ЛП ссылка на словарь
       pln.mnn,            -- Международное непатентованное наименование (МНН)
       pln.daily_dose_max, -- Суточная доза в день введения в цикле (MAX)
       pln.loading_dose,   -- Нагрузочная доза
       sl.loading_inj_flg, -- флаг первого применения (введения) первой схемой для пациента. цикл (схемы) -> Nслучай -> Nвведение
       pln.cnt_inj as qty_inj_all, --количество введений в случае по справочнику
       case
          when pln.loading_dose <> 0 and loading_inj_flg = 1 then pln.cnt_inj - 1
          else pln.cnt_inj
       end as qty_inj_no_loading_dose,
       coalesce(anthropo.avg_wei, def_anthropo.wei) as wei, --вес пациента
       coalesce(anthropo.avg_bsa, def_anthropo.bsa) as bsa,--поверхность тела
       case
          when pln.ed_izm  = 'г/м2' then
             ((pln.daily_dose_max * coalesce(anthropo.avg_bsa,def_anthropo.bsa) *
             (case
                 when pln.loading_dose > 0 and loading_inj_flg = 1 then pln.cnt_inj - 1
                 else pln.cnt_inj
              end) * 1000) + pln.loading_dose * loading_inj_flg * coalesce(anthropo.avg_bsa, def_anthropo.bsa) * 1000) --одна нагрузочная доза
             --'г/м2': --d[row['mnn']]=(row['daily_dose_max'])*bsa*row['cnt_inj']*1000+flag*row['loading_dose']*bsa
          when pln.ed_izm  = 'мкг/кг' then
             ((pln.daily_dose_max * coalesce(anthropo.avg_wei, def_anthropo.wei) *
             (case
                 when pln.loading_dose <> 0 and loading_inj_flg = 1 then pln.cnt_inj - 1
                 else pln.cnt_inj
              end) / 1000) + pln.loading_dose * loading_inj_flg * coalesce(anthropo.avg_wei, def_anthropo.wei) / 1000)
             --'мкг/кг': --d[row['mnn']]=(row['daily_dose_max'])*wei*row['cnt_inj']/1000+flag*row['loading_dose']*wei
          when pln.ed_izm  = 'мг/кг' then
             (pln.daily_dose_max *
             (case
                 when pln.loading_dose <> 0 and loading_inj_flg = 1 then pln.cnt_inj-1
                 else pln.cnt_inj
              end) + pln.loading_dose * loading_inj_flg) * coalesce(anthropo.avg_wei, def_anthropo.wei)
             --'мг/кг': --d[row['mnn']]=(row['daily_dose_max']*row['cnt_inj']+flag*row['loading_dose'])*wei
          when pln.ed_izm  = 'г/сут' then
             (pln.daily_dose_max * 1000 *
             (case
                 when pln.loading_dose <> 0 and loading_inj_flg = 1 then pln.cnt_inj - 1
                 else pln.cnt_inj
              end) + pln.loading_dose * loading_inj_flg * 1000)
                --'г/сут': --d[row['mnn']]=(row['daily_dose_max'])*row['cnt_inj']*1000+flag*row['loading_dose']
          when pln.ed_izm  = 'мг/м2' then
             (pln.daily_dose_max *
             (case
                 when pln.loading_dose <> 0 and loading_inj_flg = 1 then pln.cnt_inj - 1
                 else pln.cnt_inj
              end) + pln.loading_dose * loading_inj_flg) * coalesce(anthropo.avg_bsa, def_anthropo.bsa)
                --'мг/м2': --d[row['mnn']]=(row['daily_dose_max']*row['cnt_inj']+flag*row['loading_dose'])*bsa
          when pln.ed_izm  = 'МЕ' then
             (pln.daily_dose_max *
             (case
                 when pln.loading_dose <> 0 and loading_inj_flg = 1 then pln.cnt_inj - 1
                 else pln.cnt_inj
              end) / (2.6 * 10^8) + pln.loading_dose * loading_inj_flg / (2.6 * 10^8))
                --'ME': --d[row['mnn']]=(row['daily_dose_max'])*row['cnt_inj']/(2.6*10**8)+flag*row['loading_dose']
          when pln.ed_izm  = 'МЕ/м2' then
             (pln.daily_dose_max * coalesce(anthropo.avg_bsa,def_anthropo.bsa) *
             (case
                 when pln.loading_dose <> 0 and loading_inj_flg = 1 then pln.cnt_inj - 1
                 else pln.cnt_inj
              end) / (2.6 * 10^8) + pln.loading_dose * loading_inj_flg * coalesce(anthropo.avg_bsa, def_anthropo.bsa) / (2.6 * 10^8))
                --'МЕ/м2': d[row['mnn']]=(row['daily_dose_max'])*bsa*row['cnt_inj']/(2.6*10**8)+flag*row['loading_dose']*bsa
          when pln.ed_izm  = 'мкг' then
             (pln.daily_dose_max *
             (case
                 when pln.loading_dose <> 0 and loading_inj_flg = 1 then pln.cnt_inj - 1
                 else pln.cnt_inj
              end) / 1000 + pln.loading_dose*loading_inj_flg / 1000)
                --'мкг': --d[row['mnn']]=(row['daily_dose_max'])*row['cnt_inj']/1000+flag*row['loading_dose']
          when pln.ed_izm  = 'мкг/м2' then
             (pln.daily_dose_max * coalesce(anthropo.avg_bsa, def_anthropo.bsa) *
             (case
                 when pln.loading_dose <> 0 and loading_inj_flg = 1 then pln.cnt_inj - 1
                 else pln.cnt_inj
              end) / 1000 + pln.loading_dose * loading_inj_flg * coalesce(anthropo.avg_bsa, def_anthropo.bsa) / 1000)
                --'мкг/м2': d[row['mnn']]=(row['daily_dose_max'])*bsa*row['cnt_inj']/1000+flag*row['loading_dose']*bsa
          when pln.ed_izm  = 'мг' then
             (pln.daily_dose_max *
             (case
                 when pln.loading_dose <> 0 and loading_inj_flg = 1 then pln.cnt_inj - 1
                 else pln.cnt_inj
              end) + pln.loading_dose * loading_inj_flg)
                --'мг': d[row['mnn']]=(row['daily_dose_max']*row['cnt_inj']+flag*row['loading_dose'])
          when pln.ed_izm  = 'AUC' then
             (125 * pln.daily_dose_max *
             (case
                 when pln.loading_dose <> 0 and loading_inj_flg = 1 then pln.cnt_inj - 1
                 else pln.cnt_inj
              end) + 125 * pln.loading_dose * loading_inj_flg)
             --'AUC': d[row['mnn']]=125*row['cnt_inj']*(row['daily_dose_max'])+flag*row['loading_dose']
          else 0
       end as dose_all_mlg,            -- использование препарата при введении в милиграммах,
       0 as price_1ed_median,
       0 as cost_all_mlg,
       pln.route_adm as route_adm,     -- Путь введения
       sl.sl_id
  from (
        select '4 - Пациенты ХТ (прогноз)' as src,
               p_new.master_person_id,
               p_new.region_cd::int4 as region_cd,
               p_new.ds,
               p_new.grp_code,
               p_new.cycle_sh,
               p_new.loading_inj_flg,
               p_new.future_start_date_first_sheme as start_date,
               null::bigint as sl_id
          from piton_ppls_new_patient_shema_first as p_new
         union
        select '3 - Пациенты, продолжающие ХТ, переход' as src,
               p_transition.master_person_id::varchar(50) as master_person_id,
               p_transition.region_cd::int4 as region_cd,
               p_transition.ds,
               p_transition.grp_code,
               p_transition.cycle_sh,
               0 as loading_inj_flg,
               p_transition.future_start_date_second_sheme as start_date,
               null::bigint as sl_id
          from piton_ppls_future_df_transition_final as p_transition
         union
         select '5 - Пациенты ХТ (прогноз), переход' as src,
               p_n_transition.master_person_id::varchar(1000) as master_person_id,
               p_n_transition.region_cd::int4 as region_cd,
               p_n_transition.ds,
               p_n_transition.grp_code,
               p_n_transition.cycle_sh,
               0 as loading_inj_flg,
               p_n_transition.future_start_date_second_sheme as start_date,
               null::bigint as sl_id
          from piton_ppls_newbie_df_transition_final as p_n_transition
         union
         select '1 - Пациенты ХТ (факт)' as src,
               trt.master_person_id::varchar(50) as master_person_id,
               trt.region_cd::int4 as region_cd,
               trt.ds1 as ds,
               trt.grp_code as grp_code,
               trt.cycle_orig_sh as cycle_sh,
               case
                  when trt.loading_dose then 1
                  else 0
               end as loading_inj_flg,
               trt.out_dt as start_date,
               trt.sl_id
          from plp_dds_treatment as trt
               where trt.sl_ccl_num = 1 and cycle_orig_sh is not null
               and trt.out_dt >= (select min(out_dt_max)::date from piton_ppls_df)
               and trt.out_dt <= (select max(out_dt_max)::date from piton_ppls_df)
        union
        select '2 - Пациенты, продолжающие ХТ' as src,
               future.master_person_id::varchar(50),
               future.region_cd,
               future.ds,
               future.grp_code,
               future.cycle_sh,
               0 as loading_inj_flg,
               future.start_date as start_date,
               null::bigint as sl_id
          from piton_ppls_future_df as future
       ) as sl
       join onk_plan_dose as pln on (sl.cycle_sh = pln.code_sh) and sl.start_date::date between pln.start_dt and pln.end_dt
       join ppls_anthropometric_params as def_anthropo on sl.start_date::date between def_anthropo.start_dt and def_anthropo.end_dt
       left join ( -- антропометрические данные
                  select master_person_id,
                         round(avg(wei), 0) as avg_wei,              -- ограничить разрядность для средних значений
                         round(avg(hei), 0) as avg_hei,
                         round(avg(bsa)/0.05, 0) * 0.05 as avg_bsa   -- с шагом 0.05
                   from piton_ppls_df
                  group by master_person_id
                 ) as anthropo on (sl.master_person_id = anthropo.master_person_id::varchar(50));


analyze piton_ppls_ppls_forecast;



update piton_ppls_ppls_forecast as upd
   set price_1ed_median = prs.price_1ed_median,
       cost_all_mlg = prs.price_1ed_median * dose_all_mlg
  from (
        select regnum,
               mnn,
               min(price_1ed_median) as price_1ed_median
          from dma_lek.esklp_prices
         group by regnum,
                  mnn
       ) as prs
 where upd.regnum = prs.regnum;


analyze piton_ppls_ppls_forecast;
