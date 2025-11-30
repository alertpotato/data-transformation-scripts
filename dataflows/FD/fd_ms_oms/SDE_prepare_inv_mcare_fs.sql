/*
   Подготовка к заполнению stage-таблицы фактов w_inv_mcare_fs - Оказание медицинской помощи
   Версия: 1
   Дата: 27.03.2024
   Автор: Богословский О.
   Изменения:
      версия: 2.0 - 29.03.2024 - Богословский О. - добавлена очистка w_delta_sl_id
      версия: 3.0 - 02.05.2024 - Богословский О. - добавлена выборка из dds.sl_ds
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_diagnosis_tmp;

-- вспомогательная таблица
insert into w_diagnosis_tmp
(
  sl_id,
  ds_osn_first_flg,
  ds_per,
  ds_osn,
  ds_sop,
  ds_osl,
  qty_ds_per,
  qty_ds_osn,
  qty_ds_sop,
  qty_ds_osl
)
with upd_sl as
(
   select id as sl_id
     from dds.sl
    where update_dttm::date = '{{params.cur_date_dds}}'::date
    union
   select sl_id
     from dds.sl_ds
    where update_dttm::date = '{{params.cur_date_dds}}'::date
)
select sl.id as sl_id,
       max(slds.ds_pr_flg) filter (where slds.ds_v_cd = '1')::smallint as ds_osn_first_flg,
       string_agg(mkb.cd,';') filter (where slds.ds_v_cd = '0') as ds_per, -- primary diagnosis per_cd0
       string_agg(mkb.cd,';') filter (where slds.ds_v_cd = '1') as ds_osn, -- main diagnosis osn_cd1
       string_agg(mkb.cd,';') filter (where slds.ds_v_cd = '2') as ds_sop, -- concomitant diagnosis
       string_agg(mkb.cd,';') filter (where slds.ds_v_cd = '3') as ds_osl, -- diagnosis is complicated
       count(1) filter (where slds.ds_v_cd = '0') as qty_ds_per,
       count(1) filter (where slds.ds_v_cd = '1') as qty_ds_osn,
       count(1) filter (where slds.ds_v_cd = '2') as qty_ds_sop,
       count(1) filter (where slds.ds_v_cd = '3') as qty_ds_osl
  from dds.sl as sl
       join upd_sl on (upd_sl.sl_id = sl.id)
       join dds.sl_ds as slds on (slds.sl_id = upd_sl.sl_id)
       join dds.nsi_mkb10 as mkb on (mkb.id = coalesce(slds.ds_id, 0)
                                 and sl.out_dt between mkb.start_dt and mkb.end_dt)
 group by sl.id;


analyze w_diagnosis_tmp;


---

truncate table w_delta_sl_id;

-- вспомогательная таблица
insert into w_delta_sl_id
(
   sl_id
)
select sl.id
  from dds.sl as sl
 where sl.update_dttm::date = '{{params.cur_date_dds}}'::date
 union
select sl.id
  from dds.sl as sl
       join dds.z_sl as z_sl on (z_sl.id = sl.z_sl_id)
 where z_sl.update_dttm::date = '{{params.cur_date_dds}}'::date
 union
select ds.sl_id
  from dds.sl_ds as ds
 where ds.sl_id is not null
   and ds.update_dttm::date = '{{params.cur_date_dds}}'::date;


analyze w_delta_sl_id;



insert into w_delta_sl_id
(
   sl_id
)
select sl.id
  from dds.sl as sl
       join dds.z_sl as z_sl on (z_sl.id = sl.z_sl_id)
       join dds.schet as sch on (sch.id = z_sl.schet_id)
 where sch.update_dttm::date = '{{params.cur_date_dds}}'::date
   and not exists (select 1
                     from w_delta_sl_id as d
                    where d.sl_id = sl.id);


analyze w_delta_sl_id;
