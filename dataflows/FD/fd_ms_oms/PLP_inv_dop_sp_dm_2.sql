/*
   Вспомогательная таблица 2 для витрины Пациентов из реестра ДН, подлежащие\состоящие
   Версия: 1
   Дата: 25.01.2024
   Автор: Богословский О.
*/

-- select localtimestamp;

set search_path to dma_oms, dma_pre_oms, dma_calc;

truncate table w_inv_dop_qtr;

insert into w_inv_dop_qtr
(
   day_dt,
   master_person_id,
   dp_flg,
   sost_qtr,
   sost_qtr_name,
   podl_rule_type_name
)
select vv.day_dt,
       vv.master_person_id,
       not exists (select mcr.w_id
                     from w_inv_mcare_f as mcr
                    where mcr.v025_id = 4
                      and mcr.sl_out_dt >= (date_trunc('month', vv.day_dt) - interval '1 day' - interval '24 month')::date
                      and mcr.sl_out_dt <= (date_trunc('month', vv.day_dt) - interval '1 day')::date
                      and mcr.master_person_id = vv.master_person_id
                  ) as dp_flg,
       min(vv.sost_qtr) as sost_qtr,
       min(vv.sost_qtr_name) as sost_qtr_name,
       max(vv.podl_rule_type_name) as podl_rule_type_name
  from (
         select dop.day_dt,            -- Дата СНИМКА
                dop.master_person_id,
                (extract(year from dop.set_dt )*10 + extract(quarter from dop.set_dt )) as sost_qtr,
                (extract(quarter from dop.set_dt) || ' квартал ' || extract(year from dop.set_dt )) as sost_qtr_name,
                null as podl_rule_type_name
           from w_inv_dop_f dop
          where dop.smo_id != -1
            and dop.dn_type = 'S'
          union
         select dop.day_dt,            -- Дата СНИМКА
                dop.master_person_id,
                null as sost_qtr,
                null as sost_qtr_name,
                first_value(dop.rule_type_name) over (partition by dop.master_person_id order by dop.set_dt) as podl_rule_type_name
           from w_inv_dop_f dop
          where dop.smo_id != -1
                and dop.dn_type = 'P'
       ) as vv
 group by vv.day_dt, --   date   Дата СНИМКА
          vv.master_person_id,
          not exists (select mcr.w_id
                        from w_inv_mcare_f as mcr
                       where mcr.v025_id = 4
                         and mcr.sl_out_dt >= (date_trunc('month', vv.day_dt) - interval '1 day' - interval '24 month')::date
                         and mcr.sl_out_dt <= (date_trunc('month', vv.day_dt) - interval '1 day')::date
                         and mcr.master_person_id = vv.master_person_id
                     )
;


analyze w_inv_dop_qtr;
