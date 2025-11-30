/*
   Заполнение stage-таблицы расчетных фактов ПЛС dma_calc.w_inv_mcare_n013
   Версия: 5
   Дата: 12.12.2023
   Автор: Богословский О.
*/

-- select localtimestamp;

set search_path to dma_pre_oms, dma_calc;


truncate table w_inv_mcare_n013;


insert into w_inv_mcare_n013
(
  sl_id,
  osl_id,
  n013_w_id,
  n013_id,
  n013_business_key,
  n013_rank,
  n013_name,
  n013_start_dt,
  n013_end_dt,
  row_num
)
select t.sl_id,
       t.osl_id,
       t.w_id,
       t.n013_id,
       t.business_key,
       t.rank,
       t.name,
       t.start_dt,
       t.end_dt,
       t.row_num
  from (select mc.sl_id,
               mc.osl_id,
               n013.w_id,
               n013.id as n013_id,
               n013.business_key,
               n013.rank,
               n013.name,
               n013.start_dt,
               n013.end_dt,
               row_number() over (partition by mc.sl_id order by n013.rank asc) as row_num
          from w_inv_mcare_fs as mc
               join dds.onk_usl as o_usl on (o_usl.onk_sl_id = mc.osl_id) -- Сведения об услуге при лечении онкологического заболевания
               join w_nsi_n013_d as n013 on (n013.id = o_usl.usl_tip_id)
       ) t
 where t.row_num = 1;


analyze w_inv_mcare_n013;
