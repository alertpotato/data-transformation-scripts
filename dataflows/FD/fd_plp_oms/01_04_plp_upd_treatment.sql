/*
   Обновление таблицы расчета прогноза ПЛП - plp_dds_treatment
   Если нет соответсвия с точкой/без точки, то схема не прерывается
   Параметры: {{params.period_cd}}, {{params.region_cd}}, {{params.model_cd}}
   Версия: 2
   Дата: 10.11.2023
   Автор: Борисенко Ю., Богословский О.
   Изменения:
      версия: 3.0 - 04.06.2024 - Борисенко Ю. - обработка оригинальной схемы лечения
      версия: 4.0 - 26.06.2024 - Борисенко Ю. - KMP-3739 - Изменить шаги потока fd_plp_oms
*/

set search_path to dma_lek;


with ndsh as
(
   select distinct nv024.cd,
                   nv024d.cd as dcd,
                   nv024.start_dt,
                   nv024.end_dt
     from dds.nsi_v024 as nv024
          left join dds.nsi_v024 as nv024d on ((nv024.start_dt, nv024.end_dt) overlaps (nv024d.start_dt, nv024d.end_dt)
                                           and nv024d.cd like btrim(nv024.cd) || '.%')
    where nv024.cd ~ '^sh[0-8]\d+\s*$'
      and nv024d.cd is null
)
update plp_dds_treatment as d
   set cycle_orig_sh = ndsh.cd,
       solid_sh_flg = true,
       sl_ccl_num = 1,                                -- случай может быть только 1
       ccl_sum_m = s.sum_m,                           -- стоимость цикла равна стоимости случая
       update_dttm = localtimestamp
  from plp_dds_treatment as s
       join ndsh on (ndsh.cd = s.sh_v024_cd
                 and s.out_dt between ndsh.start_dt and ndsh.end_dt)
 where s.id = d.id
   and s.model_ver = '{{params.model_cd}}'              --'2024' -- версия модели '{{params.model_cd}}'
   and s.sh_v024_cd is not null
   and s.cycle_orig_sh is null
   and not s.solid_sh_flg
   and s.period_cd = case {{params.period_cd}}
                      when 0 then s.period_cd
                      else {{params.period_cd}}
                   end
   and s.region_cd = case {{params.region_cd}}
                      when 0 then s.region_cd
                      else {{params.region_cd}}
                   end
;
