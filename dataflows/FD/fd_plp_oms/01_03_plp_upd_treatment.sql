/*
   Обновление таблицы расчета прогноза ПЛП - plp_dds_treatment
   Присвоение схем циклов (если схема подразумевает перерывы между случаями ("схема с точкой"), то должен быть учтен один случай
   Схемы с точкой и mt безусловно не могут прерываться
   Параметры: {{params.period_cd}}, {{params.region_cd}}, {{params.model_cd}}
   Версия: 2
   Дата: 10.11.2023
   Автор: Борисенко Ю., Богословский О.
   Изменения:
      версия: 3.0 - 04.06.2024 - Борисенко Ю. - обработка оригинальной схемы лечения
*/

set search_path to dma_lek;


update plp_dds_treatment as t0
   set cycle_orig_sh = sh_v024_cd,
       solid_sh_flg = true,
       sl_ccl_num = 1,                    -- случаай может быть только 1,
       ccl_sum_m = sum_m,                 -- стоимость сцикла равна стоимости случая
       update_dttm = localtimestamp
 where model_ver = '{{params.model_cd}}'  -- '2023' -- версия модели
   and cycle_orig_sh is null
   and sh_v024_cd is not null
   and (sh_v024_cd like '%.%'
    or sh_v024_cd like 'mt%')
   and period_cd = case {{params.period_cd}}
                      when 0 then period_cd
                      else {{params.period_cd}}
                   end
   and region_cd = case {{params.region_cd}}
                      when 0 then region_cd
                      else {{params.region_cd}}
                   end
;
