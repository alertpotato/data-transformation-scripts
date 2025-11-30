/*
   Расчет прогноза - потребления ЛП в рублях
   Версия: 0.1
   Дата: 25.10.2023
   Автор: Борисенко Ю
   Изменения:
      версия: 3 - 17.11.2023 - Богословский О. - полный рефакторинг для DAG
      версия: 5 - 19.11.2023 - Богословский О. - разделение этапа на части
      версия: 6 - 29.11.2023 - Устинов К. - полное изменение логики
      версия: 7 - 14.12.2023 - Богословский О. - разделение этапа на части, оптимизация
      версия: 8 - 07.02.2024 - Борисенко Ю. - KMP-2652 -заменить npolis на master_person_id
*/

set search_path to dma_lek;

truncate table piton_ppls_statistic_hosp_ds_pac;


-- Шаг 7. Определение вида медицинской помощи у новых пациентов.
insert into piton_ppls_statistic_hosp_ds_pac
(
   day_dt_forecast,
   smo_region_cd,
   ds,
   grp_code,
   cycle_sh,
   qty_cheme,
   qty_full_hospital,
   qty_day_hospital
)
select pac.day_dt_forecast,
       pac.smo_region_cd,
       pac.ds,
       pac.grp_code,
       pac.cycle_sh,
       count(distinct pac.sl_id) as qty_cheme,
       floor(count(distinct pac.sl_id) * max(ds.pr_full_hospital)) as qty_full_hospital, --ceil - наименьшее целое, floor - наибольшее целое
       count(distinct pac.sl_id) - floor(count(distinct pac.sl_id) * max(ds.pr_full_hospital)) as qty_day_hospital
  from piton_ppls_ppls_forecast_prices_pac as pac
       join piton_ppls_statistic_hosp_ds_df as ds on (pac.smo_region_cd = ds.region_cd
                                                  and pac.ds = ds.ds
                                                  and pac.grp_code = ds. grp_code
                                                  and pac.cycle_sh = ds.cycle_sh)
 where pac.master_person_id like 'reg%' --установка вида только для новичков
 group by pac.day_dt_forecast,
          pac.smo_region_cd,
          pac.ds,
          pac.grp_code,
          pac.cycle_sh
;


analyze piton_ppls_statistic_hosp_ds_pac;
