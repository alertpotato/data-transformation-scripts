/*
   Вспомогательная таблица 3 для витрины Пациентов из реестра ДН, подлежащие\состоящие
   Версия: 1
   Дата: 25.01.2024
   Автор: Богословский О.
*/

-- select localtimestamp;

set search_path to dma_oms, dma_pre_oms, dma_calc;

truncate table w_inv_dop_dn_smp;

insert into w_inv_dop_dn_smp
(
   day_dt,
   master_person_id,
   dp_flg,
   qty_dn,
   qty_smp
)
select dop.day_dt,
       dop.master_person_id,
       count(distinct mcr.sl_id) filter (where mcr.v025_id = 4 and mcr.sl_out_dt > (date_trunc('month', dop.day_dt) - interval '1 day' - interval '24 month')::date) as dp_flg,
       count(distinct mcr.sl_id) filter (where mcr.v025_id = 4 and dop.set_dt < mcr.sl_out_dt) as qty_dn,   -- диспансерное наблюдение
       count(distinct mcr.sl_id) filter (where mcr.v006_id = 4 and dop.set_dt < mcr.sl_out_dt) as qty_smp   -- вне медицинской организации
  from (
        select dop1.day_dt,
               dop1.master_person_id,
               min(dop1.set_dt) as set_dt
          from w_inv_dop_f as dop1
         where dop1.dn_type = 'S'              -- только у них есть дата постановки на ДН. у подлежащих есть только дата триггера (они не состоят на учете ДН).
         group by dop1.day_dt,
                  dop1.master_person_id
       ) as dop
       left join w_inv_mcare_f as mcr on (mcr.master_person_id = dop.master_person_id
                                      and (date_trunc('year', dop.day_dt - interval '1 day'))::date <= mcr.day_dt
                                      and mcr.day_dt <= (date_trunc('month', dop.day_dt) - interval '1 day')::date)
       join w_nsi_mkb10_d as mkb on (mkb.id = mcr.mkb10_id
                                 and (mkb.cd like 'I%' or mkb.cd like 'C%')
                                 and mkb.group_rh_id > 0)
 group by dop.day_dt,
          dop.master_person_id
;


analyze w_inv_dop_dn_smp;
