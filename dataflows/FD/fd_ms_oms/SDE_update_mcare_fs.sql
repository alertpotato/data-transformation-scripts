/*
   Обновление stage-таблицы фактов w_inv_mcare_fs
   Версия: 1
   Дата: 27.03.2024
   Автор: Богословский О.
   Изменения:
*/

set search_path to dma_pre_oms, dma_calc;


update w_inv_mcare_fs as xx
   set ds_osn_first_flg = case t.ds_osn_first_flg
                             when 1 then 'Y'
                             else 'N'
                          end,
       ds_per = t.ds_per,
       ds_osn = t.ds_osn,
       ds_sop = t.ds_sop,
       ds_osl = t.ds_osl,
       qty_ds_per = coalesce(t.qty_ds_per, 0),
       qty_ds_osn = coalesce(t.qty_ds_osn, 0),
       qty_ds_sop = coalesce(t.qty_ds_sop, 0),
       qty_ds_osl = coalesce(t.qty_ds_osl, 0)
  from w_diagnosis_tmp as t
 where t.sl_id = xx.sl_id;

