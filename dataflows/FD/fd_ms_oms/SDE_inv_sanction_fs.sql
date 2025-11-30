/*
Заполнение stage-таблицы фактов w_inv_sanction_fs - Сведения о санкциях
   Версия: 1
   Дата: 08.04.2024
   Автор: Богословский О.
   Изменения:
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_inv_sanction_fs;

insert into w_inv_sanction_fs
(
  sanction_id,
  z_sl_id,
  s_code,
  s_sum,
  s_tip_id,
  sl_id,
  s_osn_id,
  act_dt,
  num_act,
  s_com,
  s_ist_cd,
  straf,
  region_cd,
  period_cd
)
select id,
       z_sl_id,
       s_code,
       s_sum,
       s_tip_id,
       sl_id,
       s_osn_id,
       act_dt,
       num_act,
       s_com,
       s_ist_cd,
       straf,
       region_cd,
       period_cd
  from dds.sank
 where '{{params.cur_date_dds}}'::date = update_dttm::date;


analyze w_inv_sanction_fs;
