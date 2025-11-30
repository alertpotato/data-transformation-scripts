/*
   Обновление таблицы расчета прогноза ПЛП - plp_dds_treatment
   Приведение кодов схем к коду модели, разметка циклов, флаги нагрузочных доз
   Параметры: {{params.period_cd}}, {{params.region_cd}}, {{params.model_cd}}
   Версия: 2
   Дата: 10.11.2023
   Автор: Борисенко Ю., Богословский О.
   Изменения:
      версия: 3.0 - 04.06.2024 - Борисенко Ю. - устаноква solid_sh_flg = false
*/

set search_path to dma_lek;


update plp_dds_treatment as t0
    set solid_sh_flg = false
 where t0.model_ver = '{{params.model_cd}}' --'2024' -- версия модели
   and t0.model_sh_cd is null
   and t0.period_cd = case {{params.period_cd}}
                         when 0 then t0.period_cd
                         else {{params.period_cd}}
                      end
   and t0.region_cd = case {{params.region_cd}}
                         when 0 then t0.region_cd
                         else {{params.region_cd}}
                      end;


update plp_dds_treatment as t0
   set model_sh_cd = tgt.cd,
       solid_sh_flg = false, -- по умолчанию
       update_dttm = localtimestamp
  from plp_dds_treatment as t
       join plp_sh2sh as src on (src.cd = t.sh_v024_cd
                             and t.out_dt between src.start_dt and src.end_dt)
       join plp_sh2sh_link as lnk on (lnk.plp_sh2sh_id = src.id)
       join plp_sh2sh as tgt on (tgt.plp_sh2sh_link_id = lnk.id)
 where t0.id = t.id
   and t0.model_ver = '{{params.model_cd}}' --'2024' -- версия модели
   and t0.model_sh_cd is null
   and ('{{params.model_cd}}'||'-01-01')::date between tgt.start_dt and tgt.end_dt -- дата периода ('{{params.model_cd}}'||'-01-01'), для которого определяется код схемы
   and t0.period_cd = case {{params.period_cd}}
                         when 0 then t0.period_cd
                         else {{params.period_cd}}
                      end
   and t0.region_cd = case {{params.region_cd}}
                         when 0 then t0.region_cd
                         else {{params.region_cd}}
                      end;
