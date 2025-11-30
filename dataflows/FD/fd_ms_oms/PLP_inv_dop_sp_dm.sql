/*
   Витрина Пациенты из реестра диспансерное наблюдение, подлежащие\состоящие
   Версия: 3
   Дата: 07.12.2023
   Автор: Богословский О.
*/

-- select localtimestamp;

set search_path to dma_oms, dma_pre_oms, dma_calc;

-- Полный пересчет
truncate table w_inv_dop_sp_dm;


insert into w_inv_dop_sp_dm
(
  day_dt,
  master_person_id,
  sost_qtr,
  sost_qtr_name,
  podl_rule_type_name,
  komorbid,
  sost,
  podl,
  sost_n_podl,
  podl_n_sost,
  is_dispanser24_flg,
  qty_dp,
  qty_smp,
  datasource
)
select qtr.day_dt,
       qtr.master_person_id,
       qtr.sost_qtr,
       qtr.sost_qtr_name,
       qtr.podl_rule_type_name,
       ps.komorbid,
       ps.sost,
       ps.podl,
       ps.sost_n_podl,
       ps.podl_n_sost,
       case
          when qtr.dp_flg then 'Y'
          else 'N'
       end::varchar(1) as is_dispanser24_flg,
       coalesce(dn_smp.qty_dn, 0) as qty_dp,
       coalesce(dn_smp.qty_smp, 0) as qty_smp,
       'w_inv_dop_ps,w_inv_dop_qtr,w_inv_dop_dn_smp'
  from w_inv_dop_ps as ps
       join w_inv_dop_qtr as qtr on (ps.day_dt = qtr.day_dt
                                 and ps.master_person_id = qtr.master_person_id
                                 and ps.dp_flg = qtr.dp_flg)
       left join w_inv_dop_dn_smp as dn_smp on (ps.day_dt = dn_smp.day_dt
                                            and ps.master_person_id = dn_smp.master_person_id
                                            and (case
                                                    when ps.dp_flg then 'Y'
                                                    else 'N'
                                                 end)::varchar(1) = (case
                                                                        when dn_smp.dp_flg = 0 then 'Y'
                                                                        else 'N'
                                                                     end)::varchar(1))
;


analyze w_inv_dop_sp_dm;
