/*
   Витрина Хронические состояния пациента
   Версия: 2
   Дата: 11.12.2023
   Автор: Богословский О.
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;

--- Пока - полный пересчет
truncate table w_inv_dop_cond_dm;


insert into w_inv_dop_cond_dm
(
   day_dt,
   master_person_id,
   group_xniz,
   group_rh_cd,
   group_rh,
   group_rh_name,
   datasource
)
select dop.day_dt,
       dop.master_person_id,
       grh.profile,           -- Профиль хронического состояния
       grh.cd,
       grh.group_rh,
       grh.group_rh_name,
       'w_inv_dop_f, dma_nsi_group_rh'
  from w_inv_dop_f as dop
       join dds.dma_nsi_group_rh as grh on (grh.cd = dop.group_rh_cd)
 where dop.smo_id != -1
 group by dop.day_dt,
          dop.master_person_id,
          grh.profile,
          grh.cd,
          grh.group_rh,
          grh.group_rh_name
;


analyze w_inv_dop_cond_dm;
