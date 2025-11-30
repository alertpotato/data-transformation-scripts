/*
   Вспомогательная таблица 1 для витрины Пациентов из реестра ДН, подлежащие\состоящие
   Версия: 1
   Дата: 25.01.2024
   Автор: Богословский О.
*/

-- select localtimestamp;

set search_path to dma_oms, dma_pre_oms, dma_calc;

truncate table w_inv_dop_ps;

insert into w_inv_dop_ps
(
   day_dt,
   master_person_id,
   dp_flg,
   komorbid,
   sost,
   podl,
   sost_n_podl,
   podl_n_sost
)
select dop.day_dt,
       dop.master_person_id,
       not exists (select mcr.w_id
                     from w_inv_mcare_f as mcr
                    where mcr.v025_id = 4
                      and mcr.sl_out_dt >= (date_trunc('month', dop.day_dt) - interval '1 day' - interval '24 month')::date
                      and mcr.sl_out_dt <= (date_trunc('month', dop.day_dt) - interval '1 day')::date
                      and mcr.master_person_id = dop.master_person_id
                  ) as dp_flg,
       max(dop.comorbid) as komorbid,
       max(case when dop.dn_type ='S' then 1 else 0 end) as sost,
       max(case when dop.dn_type ='P' then 1 else 0 end) as podl,
       max(case when dop.dn_type ='S' and dn_type_dabl.dubl_flg is null then 1 else 0 end) as sost_n_podl,
       max(case when dop.dn_type ='P' and dn_type_dabl.dubl_flg is null then 1 else 0 end) as podl_n_sost
  from w_inv_dop_f as dop
       left join ( --выявление состоящих и подлежащих одновременно
                  select distinct dop1.master_person_id,
                                  dop1.dt_id,
                                  1::smallint as dubl_flg
                    from w_inv_dop_f as dop1
                         join w_inv_dop_f as dop2 on (dop1.master_person_id = dop2.master_person_id
                                                  and dop1.dt_id = dop2.dt_id
                                                  and dop2.dn_type = 'S'
                                                  and dop1.dn_type = 'P'
                                                  and dop1.day_dt = dop2.day_dt)
                 ) as dn_type_dabl on (dop.master_person_id = dn_type_dabl.master_person_id
                                   and dop.dt_id = dn_type_dabl.dt_id)
 where dop.smo_id != -1
 group by dop.day_dt,
          dop.master_person_id,
          not exists (select mcr.w_id
                        from w_inv_mcare_f as mcr
                       where mcr.v025_id = 4
                         and mcr.sl_out_dt >= (date_trunc('month', dop.day_dt) - interval '1 day' - interval '24 month')::date
                         and mcr.sl_out_dt <= (date_trunc('month', dop.day_dt) - interval '1 day')::date
                         and mcr.master_person_id = dop.master_person_id
                     )
;


analyze w_inv_dop_ps;
