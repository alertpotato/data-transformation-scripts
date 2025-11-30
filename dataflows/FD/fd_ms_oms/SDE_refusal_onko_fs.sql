/*
Заполнение stage-таблицы фактов w_refusal_onko_fs - Сведения об имеющихся противопоказаниях и отказах
   Версия: 1
   Дата: 16.04.2024
   Автор: Богословский О.
   Изменения:
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_refusal_onko_fs;

insert into w_refusal_onko_fs
(
   refusal_id,
   onk_sl_id,
   prot_id,
   prot_dt,
   master_person_id,
   region_cd,
   period_cd
)
select id,
       onk_sl_id,
       prot_id,
       prot_dt,
       master_person_id,
       region_cd,
       period_cd
  from dds.b_prot
 where '{{params.cur_date_dds}}'::date = update_dttm::date;


analyze w_refusal_onko_fs;
