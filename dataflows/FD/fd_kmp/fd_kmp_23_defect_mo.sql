/*
   Витрина: Проект показателей для информационной панели "КЭМ"
   вкладка Достижение показателей
   Версия: 1
   Дата: 02.04.2024
   Автор: Каменев Д.В.
   Описание: Вставка данных в результирующую таблицу dma.kmp_defect_mo
   Результаты КЭМ по медицинской организации в разрезе кодов дефектов за отчетный период
*/
insert into dma.kmp_defect_mo
(
    region_cd, 
    "period", 
    mcod, 
    mo_name, 
    name_indicator, 
    order_num, 
    mee_kol_un_pacient, 
    mee_kol_sl, 
    mee_defect, 
    mee_kol_sl_def, 
    ekmp_kol_un_pacient, 
    ekmp_kol_sl, 
    ekmp_defect, 
    ekmp_kol_sl_def, 
    kol_all_sl_mo, 
    insert_dttm, 
    update_dttm
)
select
    s.region_cd,
    s."period",
    s.mcod,
    s.mo_name,
    s.name_indicator,
    s.order_num,
    s.mee_kol_un_pacient,
    s.mee_kol_sl,
    s.mee_defect,
    s.mee_kol_sl_def,
    s.ekmp_kol_un_pacient,
    s.ekmp_kol_sl,
    s.ekmp_defect,
    s.ekmp_kol_sl_def,
    s.kol_all_sl_mo,
    now() as insert_dttm,
    now() as update_dttm
from
(
    select
        kmp.region_filter as region_cd,
        kmp.period_int as "period",
        kmp.mcod,
        kmp.mcod_name as mo_name,
        kmp.s_osn ||' '|| kmp.s_osn_name as name_indicator,
        (
             ( 
                 ('0'||split_part(s_osn, '.', 1))::numeric * 100
               + ('0'||split_part(s_osn, '.', 2))::numeric
               + ('0'||split_part(s_osn, '.', 3))::numeric * 0.1
             ) * 10   
        ) as order_num,
        count(distinct case
                           when kmp.type_exp = 'МЭЭ' 
                           then zs.master_person_id 
                               else null end) as mee_kol_un_pacient,
        count(case
                  when kmp.type_exp = 'МЭЭ' 
                  then kmp.sl_b_id
                      else null end) as mee_kol_sl,
        sum(case
                when kmp.type_exp = 'МЭЭ' and kmp.s_osn is not null and kmp.s_osn <> ''
                then coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)
                    else 0 end) as mee_defect, 
        count(case
                  when kmp.type_exp = 'МЭЭ' and kmp.s_osn is not null and kmp.s_osn <> ''
                  then kmp.sl_b_id
                      else null end) as mee_kol_sl_def,
        count(distinct case
                           when kmp.type_exp = 'ЭКМП' 
                           then zs.master_person_id 
                               else null end) as ekmp_kol_un_pacient,
        count(case
                  when kmp.type_exp = 'ЭКМП'
                  then kmp.sl_b_id
                      else null end) as ekmp_kol_sl,
        sum(case
                when kmp.type_exp = 'ЭКМП' and kmp.s_osn is not null and kmp.s_osn <> ''
                then coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)
                    else 0 end) as ekmp_defect,
        count(case
                  when kmp.type_exp = 'ЭКМП' and kmp.s_osn is not null and kmp.s_osn <> ''
                  then kmp.sl_b_id
                      else null end) as ekmp_kol_sl_def,
        count(kmp.sl_b_id) as kol_all_sl_mo
    from dma.kmp_result_exp as kmp
    left join kmp.dm_sl_f as zs on kmp.sl_b_id = zs.sl_b_id
    where 1 = 1
        and kmp.region_filter = {{params.region_cd}}
        and kmp.period_int = {{params.period_cd}}
    group by
        kmp.region_filter,
        kmp.period_int,
        kmp.mcod,
        kmp.mcod_name,
        kmp.s_osn,
        kmp.s_osn_name
) as s
where s.name_indicator is not null;
