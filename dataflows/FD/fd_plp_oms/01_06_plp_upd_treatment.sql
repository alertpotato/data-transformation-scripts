/*
   Обновление таблицы расчета прогноза ПЛП - plp_dds_treatment
   Определение номера цикла для непрерывной схемы
   Параметры: {{params.period_cd}}, {{params.region_cd}}, {{params.model_cd}}
   Версия: 2
   Дата: 10.11.2023
   Автор: Борисенко Ю., Богословский О.
*/

set search_path to dma_lek;


with sl_in_sh as
(
   select dztl.id,
          row_number () over (partition by master_person_id, ds1, model_sh_cd order by out_dt) as rnc -- цикла
     from plp_dds_treatment as dztl
    where model_ver = '{{params.model_cd}}'              --'2023' -- версия модели '{{params.model_cd}}'
      and solid_sh_flg
      and period_cd = case {{params.period_cd}}
                         when 0 then period_cd
                         else {{params.period_cd}}
                      end
      and region_cd = case {{params.region_cd}}
                         when 0 then region_cd
                         else {{params.region_cd}}
                      end
)
update plp_dds_treatment t
   set ccl_num = rnc,
       update_dttm = localtimestamp
  from sl_in_sh
 where sl_in_sh.id = t.id
   and t.period_cd = case {{params.period_cd}}
                        when 0 then t.period_cd
                        else {{params.period_cd}}
                     end
   and t.region_cd = case {{params.region_cd}}
                        when 0 then t.region_cd
                        else {{params.region_cd}}
                     end
;
