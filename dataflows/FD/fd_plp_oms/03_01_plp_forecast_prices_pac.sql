/*
   Расчет прогноза - потребления ЛП в рублях
   Версия: 0.1
   Дата: 25.10.2023
   Автор: Борисенко Ю
   Изменения:
      версия: 3.0 - 17.11.2023 - Богословский О. - полный рефакторинг для DAG
      версия: 4.0 - 19.11.2023 - Богословский О. - разделение этапа на части
      версия: 5.0 - 29.11.2023 - Устинов К. - полное изменение логики
      версия: 6.0 - 14.12.2023 - Богословский О. - разделение этапа на части, оптимизация
      версия: 7.0 - 16.01.2024 - Борисенко. KMP-2455
      версия: 8.0 - 07.02.2024 - Борисенко Ю. - KMP-2652 -заменить npolis на master_person_id
      версия: 9.0 - 04.06.2024 - Борисенко Ю. - прередаем pppf.sl_id для его использования, а не обновления
*/

set search_path to dma_lek;

truncate table piton_ppls_ppls_forecast_prices_pac; -- данные накапливаются?


--- Шаг 3. Сформировать piton_ppls_ppls_forecast_prices_pac;
insert into piton_ppls_ppls_forecast_prices_pac
(
   day_dt_forecast,
   src,
   smo_region_cd,
   ds,
   grp_code,
   master_person_id,
   cycle_sh,
   start_date,
   price_reg_dt,
   manufacturer_country_name,
   manufacturer_name,
   regnum,
   mnn,
   mnn_in_unit,
   dose_all_mlg,
   dose_mlg,
   dose_in_mlg,
   dose_remained_mlg,
   in_pak,
   in_pak_mlg,
   price_one_dose,
   price_dose,
   min_price_dose_flg,
   lek_form_norm_name,     -- Название нормализованной лекарственной формы
   qty_active_substance,   -- Количество действующего вещества
   volime_active_substance,
   id_prices,
   sl_id
)
select '2023-05-01'::date, -- из параметров/константы
       pppf.src,
       pppf.region_cd as smo_region_cd,
       pppf.ds,
       pppf.grp_code,
       pppf.master_person_id,
       pppf.cycle_sh,
       pppf.start_date::date as start_date,
       dz.price_reg_dt,
       dz.manufacturer_country_name,
       dz.manufacturer_name,
       pppf.regnum,
       dz.mnn,
       dz.mnn_in_unit,
       case
          when dz.mnn_in_unit = min(mnn_in_unit) over w_sl_no_ord -- для минимальной упаковки учитываем остаток
               then mnn_in_unit * dz.mnn_unit4doze_cor + dz.dose_all_mlg - sum(mnn_in_unit * dz.mnn_unit4doze_cor) over w_sl
          else mnn_in_unit * dz.mnn_unit4doze_cor
       end as dose_all_mlg,
       pppf.dose_all_mlg as dose_mlg,
       sum(mnn_in_unit * dz.mnn_unit4doze_cor) over w_sl  as dose_in_mlg,
       greatest(0, dz.dose_all_mlg - sum(mnn_in_unit * dz.mnn_unit4doze_cor) over w_sl) as dose_remained_mlg,
       dz.mnn_unit4doze_cor as in_pak,
       mnn_in_unit * dz.mnn_unit4doze_cor as in_pak_mlg,
       dz.price_one_dose,
       dz.price_one_dose * dz.mnn_unit4doze_cor as price_dose,
       'Y' as min_price_dose_flg,
       dz.lf_norm_name as lek_form_norm_name,
       dz.dosage_dosage_num as qty_active_substance,
       dz.dosage_unit_name as volime_active_substance,
       dz.id as id_prices,
       pppf.sl_id
  from piton_ppls_ppls_forecast as pppf
       inner join plp_dz_comb as dz on (dz.regnum = pppf.regnum
                                    and pppf.dose_all_mlg = dz.dose_all_mlg
                                    and pppf.start_date between dz.start_dt and dz.end_dt
                                    and pppf.route_adm = dz.route_adm
                                    and dz.mnn_unit4doze_cor > 0)
window w_sl as (partition by pppf.src, pppf.region_cd, pppf.ds, pppf.grp_code, pppf.master_person_id, pppf.start_date, pppf.cycle_sh, pppf.regnum, pppf.dose_all_mlg, pppf.loading_inj_flg
                order by dz.mnn_in_unit desc ),
       w_sl_no_ord as (partition by pppf.src, pppf.region_cd, pppf.ds, pppf.grp_code, pppf.master_person_id, pppf.start_date, pppf.cycle_sh, pppf.regnum, pppf.dose_all_mlg, pppf.loading_inj_flg)
;

analyze piton_ppls_ppls_forecast_prices_pac;
