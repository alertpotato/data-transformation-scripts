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


truncate table w_dop_mcare_dm_3;


insert into w_dop_mcare_dm_3
( day_dt,
  master_person_id,
  qty
)
   --Признак пациента, который получал экстренную МП в стационарных условиях,
   --и в течении 180 дней до этого ему не проводились предварительные плановые осмотры в амбулаторных условиях.
with
mp_ext_stc as (
   --1 Экстренная МП в стационарных условиях это медпомощь выпопленная экстренно (v014.id = 1) и стационарно (v006.id = 1)
   --2 только диагнозы по маске 'I%' или 'C%' (mkb.cd like 'I%' or mkb.cd like 'C%')
   --3 группа хронического состояния у диагноза определена (group_rh_id).
   select mcr.master_person_id,
          mcr.day_dt
     from w_inv_mcare_f as mcr
          join w_nsi_mkb10_d as mkb on (mkb.id = mcr.mkb10_id
                                    and (mkb.cd like 'I%' or mkb.cd like 'C%')
                                    and mkb.group_rh_id > 0)
    where mcr.v014_id = 1 --Экстренная
      and mcr.v006_id = 1 --Cтационарно
      and mcr.period not like '2023%'
      and exists (select 1
                    from w_inv_dop_f v
                   where v.master_person_id = mcr.master_person_id)
),
mp_pln_amb as (
   --1 Предварительные плановые осмотры в амбулаторных условиях это медпомощь
      --   оказанная амбулаторно  (v006.id = 3),
      --   планово (v014.id = 3)
      --   или тип диспансеризации определен т.е. профосмотры  (or v016.id <>0)
   --2 только диагнозы по маске 'I%' или 'C%' (mkb.cd like 'I%' or mkb.cd like 'C%')
   --3 группа хронического состояния у диагноза определена (group_rh_id).
   select mcr.master_person_id,
          mcr.day_dt
     from w_inv_mcare_f as mcr
          join w_nsi_mkb10_d as mkb on (mkb.id = mcr.mkb10_id
                                    and (mkb.cd like 'I%' or mkb.cd like 'C%')
                                    and mkb.group_rh_id > 0)
    where ((mcr.v006_id = 3 and mcr.v014_id = 3) or (mcr.v016_id <> 0))
      and mcr.period not like '2023%'
      and exists (select 1
                    from w_inv_dop_f v
                   where v.master_person_id = mcr.master_person_id)
)
select '2023-01-01' as day_dt,
       mp_ext_stc.master_person_id,
        min(case
              when mp_pln_amb.master_person_id is null then 1
              else 0
           end) as qty -- 0 были 1 не было
  from mp_ext_stc
       left join mp_pln_amb on (mp_ext_stc.master_person_id = mp_pln_amb.master_person_id
                            and mp_pln_amb.day_dt between mp_ext_stc.day_dt - 180 and mp_ext_stc.day_dt)
 group by mp_ext_stc.master_person_id;


analyze w_dop_mcare_dm_3;
