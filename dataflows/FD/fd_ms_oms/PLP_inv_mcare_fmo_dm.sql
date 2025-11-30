/*
   Скрипт наполнения таблицы w_inv_mcare_fmo_dm - Витрина ФМО, код медицинской классификации (КМК)
   Версия: 1
   Автор: Борисенко Ю.
   Дата: 22.05.2024
   Изменения:
      версия: 2.0 - 23.05.2024 - Богословский О. - адаптация для работы в потоке
      версия: 3.0 - 24.05.2024 - Богословский О. - перевод на промежуточную таблицу-источник w_fmo_tmp
      версия: 4.0 - 10.06.2024 - Богословский О. - KMP-3513 - Открытые вопросы по разработанным витринам
      версия: 5.0 - 01.07.2024 - Богословский О. - KMP-3653 - Добавить регион и код ФМО в витрины
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;


truncate table w_inv_mcare_fmo_dm;


insert into w_inv_mcare_fmo_dm
(
   period,
   sch_period_year,
   sch_period_month,
   dt_id,
   day_dt,
   master_person_id,
   sl_id,
   smo_region_cd,
   smo_region_name,
   mo_region_cd,
   mo_region_name,
   mo_cd,
   mo_full_name,
   mo_short_name,
   lpu_region_cd,
   lpu_region_name,
   lpu_vedom_id,
   lpu_vedom_name,
   lpu_cd,
   lpu_short_name,
   fmo_ter_cd,
   fmo_region_name,
   kmk_cd,
   prof_gp_cd,
   prof_gp_name,
   prof_sub_gp_cd,
   prof_sub_gp_name,
   prof_cd,
   prof_name,
   gender,
   age,
   uo_cd,
   uo_name,
   vmp_code,
   vmp_name,
   group_vmp,
   sl_sl_flg,
   csg_cd ,
   csg_name,
   sum_m,
   sump
)
select period,
       sch_period_year,
       sch_period_month,
       dt_id,
       day_dt,
       master_person_id,
       sl_id,
       smo_region_cd,
       smo_region_name,
       mo_region_cd,
       mo_region_name,
       mo_cd,
       mo_full_name,
       mo_short_name,
       lpu_region_cd,
       lpu_region_name,
       lpu_vedom_id,
       lpu_vedom_name,
       lpu_cd,
       lpu_short_name,
       fmo_ter_cd,
       fmo_region_name,
       kmk_cd,
       prof_gp_cd,
       prof_gp_name,
       prof_sub_gp_cd,
       prof_sub_gp_name,
       prof_cd,
       prof_name,
       gender,
       age,
       uo_cd,
       uo_name,
       vmp_code,
       vmp_name,
       group_vmp,
       sl_sl_flg,
       csg_cd ,
       csg_name,
       sum_m,
       sump
  from w_fmo_tmp;


analyze w_inv_mcare_fmo_dm;
