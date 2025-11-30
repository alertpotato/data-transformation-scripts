/*
   Показатели 2 для Характеристики персоны пациента
   Версия: 1
   Дата: 19.10.2023
   Автор: Богословский О.
   Изменение:
      версия: 2.0 - 19.01.2024 - Борисенко Ю. - KMP-2518 вставить периоды от дат -> 01.06.2023 -> 01.11.2023
      версия: 3.0 - 26.02.2024 - Богословский О. - отмена задачи KMP-2518
*/

-- select localtimestamp;

set search_path to dma_oms, dma_pre_oms, dma_calc;


truncate table w_dop_mcare_dm_2;


-- вставка '2023-01-01'
insert into w_dop_mcare_dm_2
(
  day_dt,
  master_person_id,
  qty
)
--Пациент, который имеет вызовы СМП,
--и в течение 90 дней до этого не получал медицинскую помощь в любых условиях.
with
mp_smp as (
   --1 СМП (скорая медецинская помощь) медицинская помощь оказанная вне медицинской организации (dma_pre.w_inv_mcare_f.v006.id = 4) ,
   --2 только диагнозы по маске 'I%' или 'C%' (mkb.cd like 'I%' or mkb.cd like 'C%')
   --3 группа хронического состояния у диагноза определена (group_rh_id).
   select mcr.master_person_id,
          mcr.day_dt
     from w_inv_mcare_f as mcr
          join w_nsi_mkb10_d as mkb on (mkb.id = mcr.mkb10_id
                                    and (mkb.cd like 'I%' or mkb.cd like 'C%')
                                    and mkb.group_rh_id > 0)
    where mcr.v006_id = 4 --вне медицинской организации
      and mcr.period not like '2023%'
      and exists (select 1
                    from w_inv_dop_f v
                   where v.master_person_id = mcr.master_person_id)
),
mp_any as (
   --1 Медицинская помощь в любых условиях это любая медпомощь.
   --2 Только диагнозы по маске 'I%' или 'C%' (mkb.cd like 'I%' or mkb.cd like 'C%')
   --3 Только если группа хронического состояния у диагноза определена (group_rh_id).
   --4 and mcare.v006_id != 4 --спорный вопрос уточнить! вне медицинской организации
   select mcr.master_person_id,
          mcr.day_dt
     from w_inv_mcare_f as mcr
          join w_nsi_mkb10_d as mkb on (mkb.id = mcr.mkb10_id
                                    and (mkb.cd like 'I%' or mkb.cd like 'C%')
                                    and mkb.group_rh_id > 0)
    where mcr.v006_id <> 4
      and mcr.period not like '2023%'
      and exists (select 1
                    from w_inv_dop_f v
                   where v.master_person_id = mcr.master_person_id)
)
select '2023-01-01' as day_dt,
       mp_smp.master_person_id,
       min(case
              when mp_any.master_person_id is null then 1
              else 0
           end) as qty
  from mp_smp
       left join mp_any on (mp_smp.master_person_id = mp_any.master_person_id
                        and mp_any.day_dt between mp_smp.day_dt - 90 and mp_smp.day_dt)
 group by mp_smp.master_person_id;



analyze w_dop_mcare_dm_2;
