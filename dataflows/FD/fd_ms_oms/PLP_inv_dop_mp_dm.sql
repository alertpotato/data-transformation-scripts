/*
   Витрина Госпитализации в круглосуточный стационар пациента
   Версия: 1
   Дата: 19.10.2023
   Автор: Богословский О.
   Изменение:
      версия: 2.0 - 19.01.2024 - Борисенко Ю. - KMP-2518 вставить периоды от дат -> 01.06.2023 -> 01.11.2023
      версия: 3.0 - 26.02.2024 - Богословский О. - отмена задачи KMP-2518
*/

select localtimestamp;

set search_path to dma_oms, dma_pre_oms, dma_calc;


--- Пока - полный пересчет
truncate table w_inv_dop_mp_dm;


insert into w_inv_dop_mp_dm
(
   day_dt,
   master_person_id,
   name_t,
   qty_hosp,
   cost_hosp
)
select '2023-01-01'::date,  -- mcr.day_dt
       mcr.master_person_id,
       v014.name,
       count(distinct mcr.sl_id) as qty_hosp,
       sum(distinct mcr.sump) as cost_hosp
  from w_inv_mcare_f as mcr
       join w_nsi_v014_d as v014 on (mcr.v014_id = v014.id
                                 and mcr.v014_id in (1, 3))
 where mcr.day_dt < '2023-01-01'::date
   and exists (select 1
                 from w_inv_dop_f v
                where v.master_person_id = mcr.master_person_id)
 group by '2023-01-01'::date,
          mcr.master_person_id,
          v014.name;


analyze w_inv_dop_mp_dm;
