/*
   Заполнение stage-таблицы фактов w_inv_sheme_pay_fs - Оплачиваемая схема медицинской помощи
   Версия: 1
   Дата: 24.04.2024
   Автор: Богословский О.
   Изменения:
*/

set search_path to dma_pre_oms, dma_calc;

truncate table w_inv_sheme_pay_fs;


insert into w_inv_sheme_pay_fs
(
  record_crit_id,
  ksg_kpg_id,
  crit_id,
  master_person_id,
  region_cd,
  period_cd
)
select crt.id,
       crt.ksg_kpg_id,
       crt.crit_id,
       crt.master_person_id,
       crt.region_cd,
       crt.period_cd
  from dds.ksg_kpg_crit as crt
       join dds.ksg_kpg as ksg on (ksg.id = crt.ksg_kpg_id)
 where '{{params.cur_date_dds}}'::date in (crt.update_dttm::date, ksg.update_dttm::date);


analyze w_inv_sheme_pay_fs;
