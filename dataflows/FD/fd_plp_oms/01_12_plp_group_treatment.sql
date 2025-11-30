/*
   Обновление таблицы расчета прогноза ПЛП - plp_dds_treatment
   Установка кодов групп и флага соответсвия КР
   Параметры: {{params.period_cd}}, {{params.region_cd}}, {{params.model_cd}}
   Версия: 2
   Дата: 13.11.2023
   Автор: Борисенко Ю., Богословский О.
*/

set search_path to dma_lek;


with ds2pfx(ds1, pfx) as
( -- префиксы группы для диагнозов
     values
     ('C16'::text, 'C16'::text),
     ('C18'::text, 'C18'::text),
     ('C19'::text, 'C19'::text),
     ('C34'::text, 'C34'::text),
     ('C50'::text, 'C50'::text),
     ('C61'::text, 'C61'::text)
)
update plp_dds_treatment as d0
   set grp_code = case
                     when d.ds1_t_cd = any ('{1, 2}') then ds2pfx.pfx || '_5_1'
                     when d.ds1_t_cd = any ('{0, 3, 4, 5, 6}') then
                         case
                             when d.stad = any ('{0, I, Нет}') then
                                 case
                                     when coalesce(d.lek_tip_l, 1) = any ('{1, 2, 3, 4}') then ds2pfx.pfx || '_1_1'
                                     when coalesce(d.lek_tip_l, 1) = any ('{5, 7}') then ds2pfx.pfx || '_1_2'
                                     when coalesce(d.lek_tip_l, 1) = any ('{6, 8}') then ds2pfx.pfx || '_1_3'
                                     else ds2pfx.pfx || '_1_E'
                                 end
                             when d.stad = 'II' then
                                 case
                                     when coalesce(d.lek_tip_l, 1) = any ('{1, 2, 3, 4}') then ds2pfx.pfx || '_2_1'
                                     when coalesce(d.lek_tip_l, 1) = any ('{5, 7}') then ds2pfx.pfx || '_2_2'
                                     when coalesce(d.lek_tip_l, 1) = any ('{6, 8}') then ds2pfx.pfx || '_2_3'
                                     else ds2pfx.pfx || '_2_E'
                                 end
                             when d.stad = 'III' then
                                 case
                                     when coalesce(d.lek_tip_l, 1) = any ('{1, 2, 3, 4}') then ds2pfx.pfx || '_3_1'
                                     when coalesce(d.lek_tip_l, 1) = any ('{5, 7}') then ds2pfx.pfx || '_3_2'
                                     when coalesce(d.lek_tip_l, 1) = any ('{6, 8}') then ds2pfx.pfx || '_3_3'
                                     else ds2pfx.pfx || '_3_E'
                                 end
                             when d.stad = 'IV' then
                                 case
                                     when d.onk_m::text = 'M0'::text then ds2pfx.pfx || '_4_1'
                                     when d.onk_m::text = 'M1'::text then ds2pfx.pfx || '_4_2'
                                     else ds2pfx.pfx || '_4_E'::text
                                 end
                             else ds2pfx.pfx || '_5_1'
                         end
                     else ds2pfx.pfx || '_9_E'
                  end,
       is_valid = (exists (select srf.id
                             from dma_lek.sh_reference srf
                            where srf.mkb_10 = d.ds1
                              and srf.sh_code = d.cycle_sh)
                  ),
       update_dttm = localtimestamp

  from plp_dds_treatment as d
       inner join ds2pfx on (ds2pfx.ds1 = d.ds1)
 where d.grp_code is null
   and d0.id = d.id
   and d.model_ver = '{{params.model_cd}}'    --'2023'  -- '{{params.model_cd}}'
   and d.period_cd = case {{params.period_cd}}
                        when 0 then d.period_cd
                        else {{params.period_cd}}
                     end
   and d.region_cd = case {{params.region_cd}}
                        when 0 then d.region_cd
                        else {{params.region_cd}}
                     end
;
