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
set optimizer = off;


-- Шаг 8. Продолжение
update piton_ppls_ppls_forecast_prices_pac as upd
   set usl_ok_cd = src.usl_ok_cd
  from (
        with t as
        (
         select pac.day_dt_forecast,
                pac.src,
                pac.smo_region_cd,
                pac.ds,
                pac.grp_code,
                pac.master_person_id,
                pac.cycle_sh,
                pac.sl_id,
                ds.qty_full_hospital,
                row_number() over (partition by pac.day_dt_forecast, pac.smo_region_cd, pac.ds, pac.grp_code, pac.cycle_sh order by pac.sl_id) as rn
           from piton_ppls_ppls_forecast_prices_pac as pac
                join piton_ppls_statistic_hosp_ds_pac as ds on (pac.smo_region_cd = ds.smo_region_cd
                                                            and pac.ds = ds.ds
                                                            and pac.grp_code = ds. grp_code
                                                            and pac.cycle_sh = ds.cycle_sh)
          where pac.master_person_id like 'reg%' --установка вида только для новичков
          group by pac.day_dt_forecast,
                   pac.src,
                   pac.smo_region_cd,
                   pac.ds,
                   pac.grp_code,
                   pac.master_person_id,
                   pac.cycle_sh,
                   pac.sl_id,
                   ds.qty_full_hospital
          order by pac.day_dt_forecast,
                   pac.smo_region_cd,
                   pac.ds,
                   pac.grp_code,
                   pac.cycle_sh,
                   pac.sl_id
        )
        select day_dt_forecast,
               src,
               smo_region_cd,
               ds,
               grp_code,
               master_person_id,
               cycle_sh,
               sl_id,
               case
                  when rn <= qty_full_hospital then 1
                  else 2
               end as usl_ok_cd   --2 В дневном стационаре
          from t
         order by day_dt_forecast,
                  smo_region_cd,
                  ds,
                  grp_code,
                  cycle_sh,
                  rn
       ) src
 where upd.day_dt_forecast = src.day_dt_forecast
   and upd.smo_region_cd = src.smo_region_cd
   and upd.ds = src.ds
   and upd.grp_code = src.grp_code
   and upd.cycle_sh = src.cycle_sh
   and upd.sl_id = src.sl_id
;
