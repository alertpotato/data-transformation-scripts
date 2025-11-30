/*
   Обновление таблицы расчета прогноза ПЛП - plp_dds_treatment
   Установка линий с учетом предшествующего/последующего оперативного (радикального) лечения
   Параметры: {{params.period_cd}}, {{params.region_cd}}, {{params.model_cd}}
   Версия: 2
   Дата: 13.11.2023
   Автор: Борисенко Ю., Богословский О.
   Изменения:
      версия: 3 - 20.11.2023 - Богословский О. - отключен оптимизатор для обхода "multiple updates to a row by the same query is not allowed"
*/

set search_path to dma_lek;

set optimizer = off;


update plp_dds_treatment as d0
   set lek_tip_l = coalesce(t.l2n, d0.lek_tip_l_orig),
       update_dttm = localtimestamp
  from plp_dds_treatment as d1
       left join plp_tmp_un_ct_s as t on (t.id = d1.sl_id
                                      and t.l2n is not null)
 where d0.id = d1.id
   and d0.lek_tip_l is null
   and d1.model_ver = '{{params.model_cd}}'    -- '2023'   -- '{{params.model_cd}}'
   and d1.period_cd = case {{params.period_cd}}
                         when 0 then d1.period_cd
                         else {{params.period_cd}}
                      end
   and d1.region_cd = case {{params.region_cd}}
                         when 0 then d1.region_cd
                         else {{params.region_cd}}
                      end
;


analyze plp_dds_treatment;
