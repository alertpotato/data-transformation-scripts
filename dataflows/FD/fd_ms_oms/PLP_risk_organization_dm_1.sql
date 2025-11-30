/*
   Скрипт наполнения промежуточной таблицы w_mo_attach_count
   Версия: 1
   Автор: Богословский О.
   Дата: 22.07.2024
   Изменение:
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;

truncate table w_mo_attach_count;

insert into w_mo_attach_count
(
   period,
   mo_code,
   snils_doctor,
   qty_oip
)
select erzl_a.period,
       erzl_a.mo_code,
       coalesce(erzl_a.snils_doctor, '0') as snils_doctor,
       count(distinct erzl_a.oip) as qty_oip
  from w_erzl_attached_fs as erzl_a
 where erzl_a.mo_code is not null
group by erzl_a.period,
         erzl_a.mo_code,
         coalesce(erzl_a.snils_doctor, '0')
;


analyze w_mo_attach_count;
