/*
   Заполнение промежуточной таблицы w_sanction_tmp
   Версия: 1
   Дата: 10.04.2024
   Автор: Богословский О.
   Изменения:
      версия: 2.0 - 16.07.2024 - Земсков С., Богословский О. - KMP-2958 - Добавить в скрипт заполнения витрины universal_mcare_dm правила ...
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;

truncate table w_sanction_tmp;

insert into w_sanction_tmp
(
   z_sl_id,
   list_dt,
   list_num_act,
   list_sanction_vid_check_name,
   list_sanction_sum,
   list_sanction_straf,
   sum_sanction_sum,
   sum_sanction_straf,
   -- KMP-2958 ---
   sank_mek,
   sank_mee,
   sank_ekmp,
   ---
   qty_sanction,
   qty_app_sanction,
   list_sanction_ist_cd
)
select snk.z_sl_id,
       string_agg(to_char(snk.day_dt, 'dd-mm-yyyy'), ';') as list_dt,
       string_agg(snk.num_act, ';') as list_num_act,
       string_agg(f006.name, ';') as list_sanction_vid_check_name,
       string_agg(snk.sanction_sum::varchar, ';') as list_sanction_sum,
       string_agg(snk.sanction_penalty::varchar, ';') as list_sanction_straf,
       sum(snk.sanction_sum) as sum_sanction_sum,
       sum(snk.sanction_penalty) as sum_sanction_straf,
       -- KMP-2958 ---
       sum(case
              when snk.f006_w_id = 3 then snk.sanction_sum
              else 0
           end) as sank_mek,
       sum(case
              when snk.f006_w_id in (2, 10, 15, 16, 17, 18, 19, 20, 14, 12, 42, 43, 46, 47, 48, 49, 50, 51, 52, 53, 72, 73, 74, 75) then snk.sanction_sum
              else 0
           end) as sank_mee,
       sum(case
              when snk.f006_w_id in (3, 67, 55, 59, 60, 44, 56, 58, 57, 45, 61, 62, 63, 64, 65, 66, 71, 35, 36, 37, 38, 39, 40, 41, 76, 21, 23, 27, 28, 25, 34, 29, 26, 24) then snk.sanction_sum
              else 0
           end) as sank_ekmp,
       ---
       count(snk.num_act) as qty_sanction,
       count(snk.num_act) filter (where snk.sanction_sum != 0.0 or snk.sanction_penalty != 0.0) as qty_app_sanction,
       string_agg(snk.sanction_source_cd::varchar, ';') as list_sanction_ist_cd
  from w_inv_sanction_f as snk
       join w_nsi_f006_d as f006 on (snk.f006_w_id = f006.w_id)
 group by snk.z_sl_id;


analyze w_sanction_tmp;
