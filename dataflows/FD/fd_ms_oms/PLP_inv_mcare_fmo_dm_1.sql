/*
   Скрипт наполнения промежуточной таблицы w_fmo_tmp для витрин ФМО
   Версия: 1
   Автор: Богословский О.
   Дата: 24.05.2024
   Изменения:
      версия: 2.0 - 10.06.2024 - Богословский О. - KMP-3513 - Открытые вопросы по разработанным витринам
      версия: 3.0 - 28.06.2024 - Богословский О. - KMP-3807 - Заменить название ведомства ЛПУ в витринах ФМО на короткий вариант (костыль)
      версия: 4.0 - 01.07.2024 - Богословский О. - KMP-3653 - Добавить регион и код ФМО в витрины
      версия: 5.0 - 09.07.2024 - Борисенко Ю. - KMP-3624 - Неверное определение региона ФМО в витрине
      версия: 6.0 - 17.07.2024 - Борисенко Ю. - KMP-3710 - Отсутствие профиля для случаев оказания ВМП и ВМП3 в ФМО
*/

set search_path to dma_oms, dma_pre_oms, dma_calc;


truncate table w_fmo_tmp;


insert into w_fmo_tmp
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
with costyl_f7 as
(
   select t.cd,
          t.name
     from (select b_id as cd,
                  name,
                  row_number() over (partition by b_id order by length(name)) as rn
             from dds.nsi_f007
          ) as t
    where t.rn = 1
)
select mcr.period,
       extract(year from mcr.sch_period::date) as sch_period_year,      -- Год из шапки счёта
       extract(month from mcr.sch_period::date) as sch_period_month,    -- Месяц из шапки счёта
       mcr.dt_id,
       mcr.day_dt,
       mcr.master_person_id,
       mcr.sl_id,
       smo.region_cd as smo_region_cd,
       smo.region_name as smo_region_name,
       mcr.mo_region_cd,
       mo.region_name as mo_region_name,
       mo.mo_cd,
       mo.mo_full_name,
       mo.mo_short_name,
       lpu.region_cd as lpu_region_cd,
       lpu.region_name as lpu_region_name,
       lpu.vedom_id as lpu_vedom_id,
       --- Костыль
       -- lpu.vedom_name as lpu_vedom_name,
       f7.name as lpu_vedom_name,
       ---
       lpu.lpu_cd,
       lpu.lpu_short_name,
       case lpu.ter_cd
          when '' then '0'
          else lpu.ter_cd
       end as fmo_ter_cd,                       -- KMP-3653
       lpu.okato_name as fmo_region_name,       -- KMP-3653
       mcr.kmk_cd,
       substring(replace(mcr.kmk_cd, ' ', '') from 5 for 1) as prof_gp_cd,
       case substring(replace(mcr.kmk_cd, ' ', '') from 5 for 1)
          when '1' then 'онкология'
          when '9' then 'иные'
          else 'не определен'
       end as prof_gp_name,
       substring(replace(mcr.kmk_cd, ' ', '') from 8 for 1) || substring(replace(mcr.kmk_cd, ' ', '') from 6 for 2) as prof_sub_gp_cd,
       case
          when substring(replace(mcr.kmk_cd, ' ', '') from 8 for 1) = '1' and substring(replace(mcr.kmk_cd, ' ', '') from 6 for 2) = '02' then 'Экстракорпоральное оплодотворение'
          when substring(replace(mcr.kmk_cd, ' ', '') from 8 for 1) = '9' and substring(replace(mcr.kmk_cd, ' ', '') from 6 for 2) = '02' then 'Другое (не ЭКО)'
          when substring(replace(mcr.kmk_cd, ' ', '') from 8 for 1) = '2' and substring(replace(mcr.kmk_cd, ' ', '') from 6 for 2) = '37' then 'Детская реабилитация'
          when substring(replace(mcr.kmk_cd, ' ', '') from 8 for 1) = '9' and substring(replace(mcr.kmk_cd, ' ', '') from 6 for 2) = '37' then 'Взрослая реабилитация'
          when substring(replace(mcr.kmk_cd, ' ', '') from 8 for 1) = '9' then 'Подгруппа не выделяется'
          else 'не определенные'
       end as prof_sub_gp_name,
       substring(replace(mcr.kmk_cd, ' ', '') from 6 for 2) as prof_cd,
       cpg.cpg_name as prof_name,
       mp.gender,
       mcr.age,
       v006.business_key as uo_cd,
       v006.name as uo_name,
       substring(replace(mcr.kmk_cd, ' ', '') from 8 for 3) as vmp_code,
       case substring(replace(mcr.kmk_cd, ' ', '') from 8 for 3)
          when '131' then 'СМП'
          when '931' then 'СМП'
          when '132' then 'ВМП'
          when '932' then 'ВМП'
          when '332' then 'ВМПЗ'
          when '432' then 'ВМПЗ'
          when '532' then 'ВМПЗ'
          when '632' then 'ВМПЗ'
          when '732' then 'ВМПЗ'
          when '832' then 'ВМПЗ'
          when 'А32' then 'ВМПЗ'
          when 'Б32' then 'ВМПЗ'
          else 'не определен'
       end as vmp_name,
       case
          when substring(replace(mcr.kmk_cd, ' ', '') from 9 for 2) = '32' then
                                                      case
                                                         when substring(replace(mcr.kmk_cd, ' ', '') from 8 for 1) = '4' then 2
                                                         when substring(replace(mcr.kmk_cd, ' ', '') from 8 for 1) = '5' then 3
                                                         when substring(replace(mcr.kmk_cd, ' ', '') from 8 for 1) = '6' then 4
                                                         when substring(replace(mcr.kmk_cd, ' ', '') from 8 for 1) = '7' then 5
                                                         when substring(replace(mcr.kmk_cd, ' ', '') from 8 for 1) = '8' then 6
                                                         when substring(replace(mcr.kmk_cd, ' ', '') from 8 for 1) = 'а' then 7
                                                         when substring(replace(mcr.kmk_cd, ' ', '') from 8 for 1) = 'б' then 8
                                                         else -1
                                                      end
          else 0
       end as group_vmp,
       case
          when substring(replace(mcr.kmk_cd, ' ', '') from 11 for 2) = '91' then 'N'
          else 'Y'
       end as sl_sl_flg,
       csg.business_key as csg_cd,
       csg.csg_name,
       -- метрики
       mcr.sum_m,          -- Стоимость случая, выставленная к оплате
       mcr.sump            -- Оплаченная стоимость случая
  from w_inv_mcare_f as mcr
       join w_smo_d as smo on (smo.smo_cd = mcr.smo_cd
                           and smo.active_flg = 'Y')              -- KMP-3624
       join w_mo_d as mo on (mo.mo_cd = mcr.mo_cd
                         and mo.active_flg = 'Y')                 -- KMP-3624
       join w_lpu_d as lpu on (lpu.lpu_cd = mcr.lpu_cd
                           and lpu.active_flg = 'Y')              -- KMP-3624
       join w_mperson_d as mp on (mcr.master_person_w_id = mp.w_id)
       join w_nsi_v006_d  as v006 on (mcr.v006_w_id = v006.w_id)
       join w_csg_d as csg on (mcr.ksg_w_id = csg.w_id)
       join w_nsi_cpg_d as cpg on (case
                                     when mcr.cpg_w_id not in (0, -1) then mcr.cpg_w_id
                                     else substring(replace(mcr.kmk_cd, ' ', '') from 6 for 2)::bigint
                                  end = cpg.w_id
                                 )     -- KMP-3710
       left join costyl_f7 as f7 on (f7.cd = lpu.vedom_cd)
 where v006.business_key in (1, 2)     -- 1 - Стационарно, 2 - В дневном стационаре
   and lpu.region_cd = '-99';


analyze w_fmo_tmp;
