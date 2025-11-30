/*
   Обновление таблицы расчета прогноза ПЛП - plp_dds_treatment
   Определение номера цикла, случая в цикле для схем, допускающих перерывы
   Параметры: {{params.period_cd}}, {{params.region_cd}}, {{params.model_cd}}
   Версия: 2
   Дата: 10.11.2023
   Автор: Борисенко Ю., Богословский О.
   Изменения:
      версия: 3.0 - 04.06.2024 - Борисенко Ю. - Изменение расчета в связи с использованием оригинальной схемы (cycle_orig_sh)
*/

set search_path to dma_lek;


with sl_in_sh as
(
   select dztl.id,
          sh_v024_cd,
          row_number() over (partition by master_person_id, ds1, sh_v024_cd order by out_dt) as rnc, -- сквозной номер случая в схеме,
          s2sd.cnt_sh,
          s2sd.code_sh_dotted,
          s2sd.cnt_sh_dotted
     from plp_dds_treatment as dztl
          join sh_2_sh_dotted as s2sd on (s2sd.code_sh = dztl.sh_v024_cd
                                      and coalesce(s2sd.cnt_sh, 0) > 0)
    where model_ver = '{{params.model_cd}}'         --'2024' -- версия модели  '{{params.model_cd}}'
      and not solid_sh_flg
      and period_cd = case {{params.period_cd}}
                         when 0 then period_cd
                         else {{params.period_cd}}
                      end
      and region_cd = case {{params.region_cd}}
                         when 0 then region_cd
                         else {{params.region_cd}}
                      end
),
d1 as
(
   select p.id,
          ceil(cnt_sh_dotted * rnc::float / cnt_sh)::int as ccl_num,
          row_number() over ccl_w as sl_ccl_num,
          sl_in_sh.code_sh_dotted,
          case
             when (row_number() over ccl_w = 1) then round(sum_m * cnt_sh / cnt_sh_dotted, 2)
             else 0.00
          end as ccl_sum_m                         -- стоимость всего цикла присваивается первому случаю
     from plp_dds_treatment as p
          join sl_in_sh on (sl_in_sh.id = p.id)
   window ccl_w as (partition by master_person_id, ds1, sl_in_sh.code_sh_dotted, ceil(cnt_sh_dotted * rnc::float / cnt_sh)::int
                    order by out_dt)
)
update plp_dds_treatment as d0
   set ccl_num = d1.ccl_num,
       sl_ccl_num =  d1.sl_ccl_num,
       cycle_orig_sh = d1.code_sh_dotted,
       ccl_sum_m = d1.ccl_sum_m,
       update_dttm = localtimestamp
  from d1
 where d0.id = d1.id
   and d0.period_cd = case {{params.period_cd}}
                         when 0 then d0.period_cd
                         else {{params.period_cd}}
                      end
   and d0.region_cd = case {{params.region_cd}}
                         when 0 then d0.region_cd
                         else {{params.region_cd}}
                      end
;



update plp_dds_treatment as t0
   set cycle_sh = tgt.cd,
       update_dttm = localtimestamp
  from plp_dds_treatment as t
       join plp_sh2sh as src on (src.cd = t.cycle_orig_sh
                             and t.out_dt between src.start_dt and src.end_dt)
       join plp_sh2sh_link as lnk on (lnk.plp_sh2sh_id = src.id)
       join plp_sh2sh as tgt on (tgt.plp_sh2sh_link_id = lnk.id)
 where t0.id = t.id
   and t0.model_ver = '{{params.model_cd}}' --'2024' -- версия модели
   and t0.cycle_sh is null
   and ('{{params.model_cd}}'||'-01-01')::date between tgt.start_dt and tgt.end_dt -- дата периода ('{{params.model_cd}}'||'-01-01'), для которого определяется код схемы
   and t0.period_cd = case {{params.period_cd}}
                         when 0 then t0.period_cd
                         else {{params.period_cd}}
                      end
   and t0.region_cd = case {{params.region_cd}}
                         when 0 then t0.region_cd
                         else {{params.region_cd}}
                      end
;
