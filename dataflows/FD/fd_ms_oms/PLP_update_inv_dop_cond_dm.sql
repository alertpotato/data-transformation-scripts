/*
   Витрина Хронические состояния пациента
   Версия: 1
   Дата: 19.10.2023
   Автор: Богословский О.
   Изменение:
      Версия 2 - 08.12.2023 - Борисенко Ю. - изменения по требованиям задач: KMP-2103 и KMP-2104
      Версия 3 - 13.12.2023 - Борисенко Ю. - изменение требований, добавлено поле grh.cd для группировки (KMP-2290)
*/

-- select localtimestamp;

set search_path to dma_oms, dma_pre_oms, dma_calc;


update w_inv_dop_cond_dm upd
   set rule_name_group_xniz = src.rule_name_group_xniz
  from (
        select t.day_dt,
               t.group_rh_cd,
               t.rule_name_group_xniz
          from (
                select dop.day_dt,
                       grh.cd as group_rh_cd,
                       dop.rule_type_name as rule_name_group_xniz,
                       row_number() over (partition by grh.cd, grh.profile order by dop.set_dt asc) as row_num
                  from w_inv_dop_f as dop
                       join dds.dma_nsi_group_rh as grh on (dop.group_rh_cd = grh.id)
                 where dop.smo_id != -1
                   and dop.dn_type != 'S'
               ) as t
        where t.row_num = 1
       ) as src
 where upd.day_dt = src.day_dt
   and upd.group_rh_cd = src.group_rh_cd
;
