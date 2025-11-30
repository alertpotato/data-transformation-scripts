/*
   Обновление таблицы расчета прогноза ПЛП - plp_dds_treatment
   Установка флага нагрузочной дозы
   Параметры: {{params.period_cd}}, {{params.region_cd}}, {{params.model_cd}}
   Версия: 2
   Дата: 10.11.2023
   Автор: Борисенко Ю., Богословский О.
   Изменения:
      версия 3.0 - 13.06.2024 - Устинов К. - KMP-3543 - Актуализация скрипта дага fd_plp_oms
*/

set search_path to dma_lek;


with opd_sh as
(
   select opd.code_sh
     from onk_plan_dose as opd
    where coalesce(opd.loading_dose, 0) > 0
    group by opd.code_sh
)
update plp_dds_treatment as t0
   set loading_dose = true,
       update_dttm = localtimestamp
 where t0.model_ver = '{{params.model_cd}}'  --'2023' -- версия модели
   and cycle_orig_sh is not null
   and lek_tip_v = 1
   and ccl_num = 1
   and exists (select 1
                 from opd_sh
                where opd_sh.code_sh = t0.cycle_orig_sh)
   and t0.period_cd = case {{params.period_cd}}
                         when 0 then t0.period_cd
                         else {{params.period_cd}}
                      end
   and t0.region_cd = case {{params.region_cd}}
                         when 0 then t0.region_cd
                         else {{params.region_cd}}
                      end
;
