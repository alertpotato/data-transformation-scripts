/*
   Питон расчет прогноза - потребления ЛС в рублях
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


-- Шаг 6. Обновляем поле с номером случая, Для новых пациентов виртуальный индентификатор.
update piton_ppls_ppls_forecast_prices_pac as upd
   set sl_id = src.sl_id
  from (
        select smo_region_cd,
               start_date::date,
               ds,
               grp_code,
               cycle_sh,
               master_person_id,
               row_number() over (order by start_date::date ) * -1 as sl_id
          from piton_ppls_ppls_forecast_prices_pac
         where sl_id is null
         group by smo_region_cd,
                  start_date::date,
                  ds,
                  grp_code,
                  cycle_sh,
                  master_person_id
         order by smo_region_cd,
                  start_date::date,
                  ds,
                  grp_code,
                  cycle_sh,
                  master_person_id
       ) src
 where upd.smo_region_cd = src.smo_region_cd
   and upd.start_date::date = src.start_date::date
   and upd.ds = src.ds
   and upd.grp_code = src.grp_code
   and upd.cycle_sh = src.cycle_sh
   and upd.master_person_id = src.master_person_id
;
