/*
   Витрина: Проект показателей для информационной панели "КЭМ"
   вкладка Достижение показателей
   Версия: 1
   Дата: 29.03.2024
   Автор: Каменев Д.В.
   Описание: Вставка данных в результирующую таблицу dma.kmp_osp_mo_p
   Оценка основных показателей по медицинской организации за отчетный период
*/

insert into dma.kmp_osp_mo_p
(
    region_cd, 
    "period", 
    mcod, 
    mo_name, 
    name_indicator, 
    order_num, 
    kol_sl_opl, 
    proc_sl, 
    sum_opl, 
    proc_st, 
    kol_prol, 
    kol_sl_mee, 
    kol_sl_ekmp, 
    mee_kol_sl, 
    mee_defect, 
    mee_st, 
    mee_sank, 
    mee_dol, 
    ekmp_kol_sl, 
    ekmp_defect, 
    ekmp_st, 
    ekmp_sank, 
    ekmp_dol, 
    insert_dttm, 
    update_dttm
)
select
    s.region_cd,
    s."period",  
    s.mcod,
    m.nam_mop as mo_name,
    s.name_indicator,
    s.order_num, 
    s.kol_sl_opl,
    s.proc_sl,
    s.sum_opl,
    s.proc_st,
    s.kol_prol,
    s.kol_sl_mee,
    s.kol_sl_ekmp,
    s.mee_kol_sl,
    s.mee_defect,
    s.mee_st,
    s.mee_sank,
    s.mee_dol,
    s.ekmp_kol_sl,
    s.ekmp_defect,
    s.ekmp_st,
    s.ekmp_sank,
    s.ekmp_dol,
    now() as insert_dttm,
    now() as update_dttm

from
(
    select
        zs.region_cd as region_cd,
        zs.period_cd as "period",  
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd) as mcod,
        'Всего' as name_indicator,
        1 as order_num, 
        count(zs.sl_id) as kol_sl_opl,
        -- % от общего числа случаев
        case
            when count(zs.sl_id) = 0
            then 0
                else count(zs.sl_id)::numeric(20,2) * 100 / count(zs.sl_id)
        end::numeric(20,2) as proc_sl,
        -- Принято к оплате - Общая стоимость
        sum(coalesce(zs.sum_m, 0)) as sum_opl,
        -- % от общей стоимости
        case
            when sum(coalesce(zs.sum_m, 0)) = 0
            then 0
                else
                    sum(coalesce(zs.sum_m, 0)) * 100 / sum(coalesce(zs.sum_m, 0))
        end::numeric(20,2) as proc_st,
        count(distinct zs.master_person_id) as kol_prol,
        -- Количество отобранных случаев
        sum(coalesce(job.kol_sl_mee,0)) as kol_sl_mee,
        sum(coalesce(job.kol_sl_ekmp,0)) as kol_sl_ekmp,
        -- МЭЭ
        -- Проведена МЭЭ, кол-во случаев
        sum(coalesce(kmp.mee_kol_sl,0)) as mee_kol_sl,
        -- Проведена МЭЭ, из них, с установленным дефектом
        sum(coalesce(kmp.mee_defect,0)) as mee_defect,
        -- Проведена МЭЭ, стоимость
        sum(case when kmp.mee_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as mee_st,
        -- Проведена МЭЭ, из них, применено санкции 
        sum(coalesce(kmp.mee_sank,0)) as mee_sank,
        -- Проведена МЭЭ, Доля случаев с нарушениями МЭЭ относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(kmp.mee_defect)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as mee_dol,
        -- ЭКМП
        -- Проведена ЭКМП, кол-во случаев
        sum(coalesce(kmp.ekmp_kol_sl,0)) as ekmp_kol_sl,
        -- Проведена ЭКМП, из них, с установленным дефектом
        sum(coalesce(kmp.ekmp_defect,0)) as ekmp_defect,
        -- Проведена ЭКМП, стоимость
        sum(case when kmp.ekmp_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as ekmp_st,
        -- Проведена ЭКМП, из них, применено санкции 
        sum(coalesce(kmp.ekmp_sank,0)) as ekmp_sank,
        -- Проведена ЭКМП, Доля случаев с нарушениями ЭКМП относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(kmp.ekmp_defect)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as ekmp_dol
    from kmp.dm_sl_f as zs  -- случаи МП
    -- Отобранные случаи
    left join 
    (
        select
            job.sl_id,
            count(distinct case when job.ctrl_tip = 'МЭЭ' then job.sl_id else null end) as kol_sl_mee,
            count(distinct case when job.ctrl_tip = 'ЭКМП' then job.sl_id else null end) as kol_sl_ekmp
        from dma.kmp_result_job as job
        group by job.sl_id
    ) as job on job.sl_id = zs.sl_id
    -- Экспертизы
    left join 
    (
        select
            kmp.sl_id,
            -- МЭЭ
            -- Проведена МЭЭ, кол-во случаев
            count(distinct case when kmp.type_exp = 'МЭЭ' then kmp.sl_id else null end) as mee_kol_sl,
            -- Проведена МЭЭ, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'МЭЭ' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as mee_defect,
            -- Проведена МЭЭ, из них, применено санкции 
            sum(case when kmp.type_exp = 'МЭЭ' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as mee_sank,
            -- ЭКМП
            -- Проведена ЭКМП, кол-во случаев
            count(distinct case when kmp.type_exp = 'ЭКМП' then kmp.sl_id else null end) as ekmp_kol_sl,
            -- Проведена ЭКМП, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'ЭКМП' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as ekmp_defect,
            -- Проведена ЭКМП, из них, применено санкции 
            sum(case when kmp.type_exp = 'ЭКМП' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as ekmp_sank
        from dma.kmp_result_exp as kmp
        group by kmp.sl_id
    ) as kmp on kmp.sl_id = zs.sl_id
    where 1 = 1
        and zs.region_cd = {{params.region_cd}}
        and zs.period_cd = {{params.period_cd}}
    group by 
        zs.region_cd,
        zs.period_cd,
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd)
    union all
    select
        zs.region_cd as region_cd,
        zs.period_cd as "period",  
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd) as mcod,
        'СМП' as name_indicator,
        2 as order_num, 
        count(case when zs.usl_ok_id = 4 then zs.sl_id else null end) as kol_sl_opl,
        -- % от общего числа случаев
        case
            when count(zs.sl_id) = 0
            then 0
                else count(case when zs.usl_ok_id = 4 then zs.sl_id else null end)::numeric(20,2) * 100 / count(zs.sl_id)
        end::numeric(20,2) as proc_sl,
        -- Принято к оплате - Общая стоимость
        sum(case when zs.usl_ok_id = 4 then coalesce(zs.sum_m, 0) else 0 end) as sum_opl,
        -- % от общей стоимости
        case 
            when sum(coalesce(zs.sum_m, 0)) = 0
            then 0
                else
                    sum(case
                            when zs.usl_ok_id = 4
                            then coalesce(zs.sum_m, 0)
                                else 0 end) * 100 / sum(coalesce(zs.sum_m, 0))
        end::numeric(20,2) as proc_st,
        count(distinct case when zs.usl_ok_id = 4 then zs.master_person_id else null end) as kol_prol,
        -- Количество отобранных случаев
        sum(case when zs.usl_ok_id = 4 then job.kol_sl_mee else 0 end) as kol_sl_mee,
        sum(case when zs.usl_ok_id = 4 then job.kol_sl_ekmp else 0 end) as kol_sl_ekmp,
        -- МЭЭ
        -- Проведена МЭЭ, кол-во случаев
        sum(case when zs.usl_ok_id = 4 then kmp.mee_kol_sl else 0 end) as mee_kol_sl,
        -- Проведена МЭЭ, из них, с установленным дефектом
        sum(case when zs.usl_ok_id = 4 then kmp.mee_defect else 0 end) as mee_defect,
        -- Проведена МЭЭ, стоимость
        sum(case when zs.usl_ok_id = 4 and kmp.mee_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as mee_st,
        -- Проведена МЭЭ, из них, применено санкции 
        sum(case when zs.usl_ok_id = 4 then coalesce(kmp.mee_sank,0) else 0 end) as mee_sank,
        -- Проведена МЭЭ, Доля случаев с нарушениями МЭЭ относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case 
                             when zs.usl_ok_id = 4
                             then kmp.mee_defect
                                 else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as mee_dol,
        -- ЭКМП
        -- Проведена ЭКМП, кол-во случаев
        sum(case when zs.usl_ok_id = 4 then kmp.ekmp_kol_sl else 0 end) as ekmp_kol_sl,
        -- Проведена ЭКМП, из них, с установленным дефектом
        sum(case when zs.usl_ok_id = 4 then kmp.ekmp_defect else 0 end) as ekmp_defect,
        -- Проведена ЭКМП, стоимость
        sum(case when zs.usl_ok_id = 4 and kmp.ekmp_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as ekmp_st,
        -- Проведена ЭКМП, из них, применено санкции 
        sum(case when zs.usl_ok_id = 4 then coalesce(kmp.ekmp_sank,0) else 0 end) as ekmp_sank,
        -- Проведена ЭКМП, Доля случаев с нарушениями ЭКМП относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case when zs.usl_ok_id = 4 then kmp.ekmp_defect else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as ekmp_dol
    from kmp.dm_sl_f as zs  -- случаи МП
    -- Отобранные случаи
    left join 
    (
        select
            job.sl_id,
            count(distinct case when job.ctrl_tip = 'МЭЭ' then job.sl_id else null end) as kol_sl_mee,
            count(distinct case when job.ctrl_tip = 'ЭКМП' then job.sl_id else null end) as kol_sl_ekmp
        from dma.kmp_result_job as job
        group by job.sl_id
    ) as job on job.sl_id = zs.sl_id
    -- Экспертизы
    left join 
    (
        select
            kmp.sl_id,
            -- МЭЭ
            -- Проведена МЭЭ, кол-во случаев
            count(distinct case when kmp.type_exp = 'МЭЭ' then kmp.sl_id else null end) as mee_kol_sl,
            -- Проведена МЭЭ, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'МЭЭ' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as mee_defect,
            -- Проведена МЭЭ, из них, применено санкции 
            sum(case when kmp.type_exp = 'МЭЭ' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as mee_sank,
            -- ЭКМП
            -- Проведена ЭКМП, кол-во случаев
            count(distinct case when kmp.type_exp = 'ЭКМП' then kmp.sl_id else null end) as ekmp_kol_sl,
            -- Проведена ЭКМП, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'ЭКМП' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as ekmp_defect,
            -- Проведена ЭКМП, из них, применено санкции 
            sum(case when kmp.type_exp = 'ЭКМП' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as ekmp_sank
        from dma.kmp_result_exp as kmp
        group by kmp.sl_id
    ) as kmp on kmp.sl_id = zs.sl_id
    where 1 = 1
        and zs.region_cd = {{params.region_cd}}
        and zs.period_cd = {{params.period_cd}}
        and zs.region_cd not in (99, 999)
    group by 
        zs.region_cd,
        zs.period_cd,
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd)
    union all
    select
        zs.region_cd as region_cd,
        zs.period_cd as "period",  
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd) as mcod,
        'АПП' as name_indicator,
        3 as order_num, 
        count(case when zs.usl_ok_id = 3 then zs.sl_id else null end) as kol_sl_opl,
        -- % от общего числа случаев
        case
            when count(zs.sl_id) = 0
            then 0
                else count(case when zs.usl_ok_id = 3 then zs.sl_id else null end)::numeric(20,2) * 100 / count(zs.sl_id)
        end::numeric(20,2) as proc_sl,
        -- Принято к оплате - Общая стоимость
        sum(case when zs.usl_ok_id = 3 then coalesce(zs.sum_m, 0) else 0 end) as sum_opl,
        -- % от общей стоимости
        case 
            when sum(coalesce(zs.sum_m, 0)) = 0
            then 0
                else
                    sum(case
                            when zs.usl_ok_id = 3
                            then coalesce(zs.sum_m, 0)
                                else 0 end) * 100 / sum(coalesce(zs.sum_m, 0))
        end::numeric(20,2) as proc_st,
        count(distinct case when zs.usl_ok_id = 3 then zs.master_person_id else null end) as kol_prol,
        -- Количество отобранных случаев
        coalesce(sum(case when zs.usl_ok_id = 3 then job.kol_sl_mee else 0 end), 0) as kol_sl_mee,
        coalesce(sum(case when zs.usl_ok_id = 3 then job.kol_sl_ekmp else 0 end), 0) as kol_sl_ekmp,
        -- МЭЭ
        -- Проведена МЭЭ, кол-во случаев
        coalesce(sum(case when zs.usl_ok_id = 3 then kmp.mee_kol_sl else 0 end), 0) as mee_kol_sl,
        -- Проведена МЭЭ, из них, с установленным дефектом
        coalesce(sum(case when zs.usl_ok_id = 3 then kmp.mee_defect else 0 end), 0) as mee_defect,
        -- Проведена МЭЭ, стоимость
        coalesce(sum(case when zs.usl_ok_id = 3 and kmp.mee_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end), 0) as mee_st,
        -- Проведена МЭЭ, из них, применено санкции 
        coalesce(sum(case when zs.usl_ok_id = 3 then coalesce(kmp.mee_sank,0) else 0 end), 0) as mee_sank,
        -- Проведена МЭЭ, Доля случаев с нарушениями МЭЭ относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case 
                             when zs.usl_ok_id = 3
                             then kmp.mee_defect
                                 else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as mee_dol,
        -- ЭКМП
        -- Проведена ЭКМП, кол-во случаев
        coalesce(sum(case when zs.usl_ok_id = 3 then kmp.ekmp_kol_sl else 0 end),0) as ekmp_kol_sl,
        -- Проведена ЭКМП, из них, с установленным дефектом
        coalesce(sum(case when zs.usl_ok_id = 3 then kmp.ekmp_defect else 0 end),0) as ekmp_defect,
        -- Проведена ЭКМП, стоимость
        coalesce(sum(case when zs.usl_ok_id = 3 and kmp.ekmp_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end),0) as ekmp_st,
        -- Проведена ЭКМП, из них, применено санкции 
        coalesce(sum(case when zs.usl_ok_id = 3 then coalesce(kmp.ekmp_sank,0) else 0 end),0) as ekmp_sank,
        -- Проведена ЭКМП, Доля случаев с нарушениями ЭКМП относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case when zs.usl_ok_id = 3 then kmp.ekmp_defect else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as ekmp_dol
    from kmp.dm_sl_f as zs  -- случаи МП
    -- Отобранные случаи
    left join 
    (
        select
            job.sl_id,
            count(distinct case when job.ctrl_tip = 'МЭЭ' then job.sl_id else null end) as kol_sl_mee,
            count(distinct case when job.ctrl_tip = 'ЭКМП' then job.sl_id else null end) as kol_sl_ekmp
        from dma.kmp_result_job as job
        group by job.sl_id
    ) as job on job.sl_id = zs.sl_id
    -- Экспертизы
    left join 
    (
        select
            kmp.sl_id,
            -- МЭЭ
            -- Проведена МЭЭ, кол-во случаев
            count(distinct case when kmp.type_exp = 'МЭЭ' then kmp.sl_id else null end) as mee_kol_sl,
            -- Проведена МЭЭ, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'МЭЭ' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as mee_defect,
            -- Проведена МЭЭ, из них, применено санкции 
            sum(case when kmp.type_exp = 'МЭЭ' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as mee_sank,
            -- ЭКМП
            -- Проведена ЭКМП, кол-во случаев
            count(distinct case when kmp.type_exp = 'ЭКМП' then kmp.sl_id else null end) as ekmp_kol_sl,
            -- Проведена ЭКМП, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'ЭКМП' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as ekmp_defect,
            -- Проведена ЭКМП, из них, применено санкции 
            sum(case when kmp.type_exp = 'ЭКМП' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as ekmp_sank
        from dma.kmp_result_exp as kmp
        group by kmp.sl_id
    ) as kmp on kmp.sl_id = zs.sl_id
    where 1 = 1
        and zs.region_cd = {{params.region_cd}}
        and zs.period_cd = {{params.period_cd}}
        and zs.region_cd not in (99, 999)
    group by 
        zs.region_cd,
        zs.period_cd,
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd)
    union all
    select
        zs.region_cd as region_cd,
        zs.period_cd as "period",  
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd) as mcod,
        'ДС'         as name_indicator,
        5            as order_num, 
        count(case when zs.usl_ok_id = 2 then zs.sl_id else null end) as kol_sl_opl,
        -- % от общего числа случаев
        case
            when count(zs.sl_id) = 0
            then 0
                else count(case when zs.usl_ok_id = 2 then zs.sl_id else null end)::numeric(20,2) * 100 / count(zs.sl_id)
        end::numeric(20,2) as proc_sl,
        -- Принято к оплате - Общая стоимость
        sum(case when zs.usl_ok_id = 2 then coalesce(zs.sum_m, 0) else 0 end) as sum_opl,
        -- % от общей стоимости
        case 
            when sum(coalesce(zs.sum_m, 0)) = 0
            then 0
                else
                    sum(case
                            when zs.usl_ok_id = 2
                            then coalesce(zs.sum_m, 0)
                                else 0 end) * 100 / sum(coalesce(zs.sum_m, 0))
        end::numeric(20,2) as proc_st,
        count(distinct case when zs.usl_ok_id = 2 then zs.master_person_id else null end) as kol_prol,
        -- Количество отобранных случаев
        sum(case when zs.usl_ok_id = 2 then job.kol_sl_mee else 0 end) as kol_sl_mee,
        sum(case when zs.usl_ok_id = 2 then job.kol_sl_ekmp else 0 end) as kol_sl_ekmp,
        -- МЭЭ
        -- Проведена МЭЭ, кол-во случаев
        sum(case when zs.usl_ok_id = 2 then kmp.mee_kol_sl else 0 end) as mee_kol_sl,
        -- Проведена МЭЭ, из них, с установленным дефектом
        sum(case when zs.usl_ok_id = 2 then kmp.mee_defect else 0 end) as mee_defect,
        -- Проведена МЭЭ, стоимость
        sum(case when zs.usl_ok_id = 2 and kmp.mee_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as mee_st,
        -- Проведена МЭЭ, из них, применено санкции 
        sum(case when zs.usl_ok_id = 2 then coalesce(kmp.mee_sank,0) else 0 end) as mee_sank,
        -- Проведена МЭЭ, Доля случаев с нарушениями МЭЭ относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case 
                             when zs.usl_ok_id = 2
                             then kmp.mee_defect
                                 else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as mee_dol,
        -- ЭКМП
        -- Проведена ЭКМП, кол-во случаев
        sum(case when zs.usl_ok_id = 2 then kmp.ekmp_kol_sl else 0 end) as ekmp_kol_sl,
        -- Проведена ЭКМП, из них, с установленным дефектом
        sum(case when zs.usl_ok_id = 2 then kmp.ekmp_defect else 0 end) as ekmp_defect,
        -- Проведена ЭКМП, стоимость
        sum(case when zs.usl_ok_id = 2 and kmp.ekmp_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as ekmp_st,
        -- Проведена ЭКМП, из них, применено санкции 
        sum(case when zs.usl_ok_id = 2 then coalesce(kmp.ekmp_sank,0) else 0 end) as ekmp_sank,
        -- Проведена ЭКМП, Доля случаев с нарушениями ЭКМП относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case when zs.usl_ok_id = 2 then kmp.ekmp_defect else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as ekmp_dol
    from kmp.dm_sl_f as zs  -- случаи МП
    -- Отобранные случаи
    left join 
    (
        select
            job.sl_id,
            count(distinct case when job.ctrl_tip = 'МЭЭ' then job.sl_id else null end) as kol_sl_mee,
            count(distinct case when job.ctrl_tip = 'ЭКМП' then job.sl_id else null end) as kol_sl_ekmp
        from dma.kmp_result_job as job
        group by job.sl_id
    ) as job on job.sl_id = zs.sl_id
    -- Экспертизы
    left join 
    (
        select
            kmp.sl_id,
            -- МЭЭ
            -- Проведена МЭЭ, кол-во случаев
            count(distinct case when kmp.type_exp = 'МЭЭ' then kmp.sl_id else null end) as mee_kol_sl,
            -- Проведена МЭЭ, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'МЭЭ' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as mee_defect,
            -- Проведена МЭЭ, из них, применено санкции 
            sum(case when kmp.type_exp = 'МЭЭ' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as mee_sank,
            -- ЭКМП
            -- Проведена ЭКМП, кол-во случаев
            count(distinct case when kmp.type_exp = 'ЭКМП' then kmp.sl_id else null end) as ekmp_kol_sl,
            -- Проведена ЭКМП, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'ЭКМП' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as ekmp_defect,
            -- Проведена ЭКМП, из них, применено санкции 
            sum(case when kmp.type_exp = 'ЭКМП' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as ekmp_sank
        from dma.kmp_result_exp as kmp
        group by kmp.sl_id
    ) as kmp on kmp.sl_id = zs.sl_id
    where 1 = 1
        and zs.region_cd = {{params.region_cd}}
        and zs.period_cd = {{params.period_cd}}
        and zs.region_cd not in (99, 999)
    group by 
        zs.region_cd,
        zs.period_cd,
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd)
    union all
    select
        sl.region_cd as region_cd,
        sl.period_cd as "period",  
        sl.mcod as mcod,
        'ДС Онкология' as name_indicator,
        6 as order_num, 
        count(case when zs.usl_ok_id = 2 then zs.sl_id else null end) as kol_sl_opl,
        -- % от общего числа случаев
        case
            when count(sl.sl_id) = 0
            then 0
                else count(case when zs.usl_ok_id = 2 then zs.sl_id else null end)::numeric(20,2) * 100 / count(sl.sl_id)
        end::numeric(20,2) as proc_sl,
        -- Принято к оплате - Общая стоимость
        sum(case when zs.usl_ok_id = 2 then coalesce(zs.sum_m, 0) else 0 end) as sum_opl,
        -- % от общей стоимости
        case 
            when sum(coalesce(sl.sum_m, 0)) = 0
            then 0
                else
                    sum(case
                            when zs.usl_ok_id = 2
                            then coalesce(zs.sum_m, 0)
                                else 0 end) * 100 / sum(coalesce(sl.sum_m, 0))
        end::numeric(20,2) as proc_st,
        count(distinct case when zs.usl_ok_id = 2 then zs.master_person_id else null end) as kol_prol,
        -- Количество отобранных случаев
        sum(case when zs.usl_ok_id = 2 then job.kol_sl_mee else 0 end) as kol_sl_mee,
        sum(case when zs.usl_ok_id = 2 then job.kol_sl_ekmp else 0 end) as kol_sl_ekmp,
        -- МЭЭ
        -- Проведена МЭЭ, кол-во случаев
        sum(case when zs.usl_ok_id = 2 then kmp.mee_kol_sl else 0 end) as mee_kol_sl,
        -- Проведена МЭЭ, из них, с установленным дефектом
        sum(case when zs.usl_ok_id = 2 then kmp.mee_defect else 0 end) as mee_defect,
        -- Проведена МЭЭ, стоимость
        sum(case when zs.usl_ok_id = 2 and kmp.mee_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as mee_st,
        -- Проведена МЭЭ, из них, применено санкции 
        sum(case when zs.usl_ok_id = 2 then coalesce(kmp.mee_sank,0) else 0 end) as mee_sank,
        -- Проведена МЭЭ, Доля случаев с нарушениями МЭЭ относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case 
                             when zs.usl_ok_id = 2
                             then kmp.mee_defect
                                 else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as mee_dol,
        -- ЭКМП
        -- Проведена ЭКМП, кол-во случаев
        sum(case when zs.usl_ok_id = 2 then kmp.ekmp_kol_sl else 0 end) as ekmp_kol_sl,
        -- Проведена ЭКМП, из них, с установленным дефектом
        sum(case when zs.usl_ok_id = 2 then kmp.ekmp_defect else 0 end) as ekmp_defect,
        -- Проведена ЭКМП, стоимость
        sum(case when zs.usl_ok_id = 2 and kmp.ekmp_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as ekmp_st,
        -- Проведена ЭКМП, из них, применено санкции 
        sum(case when zs.usl_ok_id = 2 then coalesce(kmp.ekmp_sank,0) else 0 end) as ekmp_sank,
        -- Проведена ЭКМП, Доля случаев с нарушениями ЭКМП относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case when zs.usl_ok_id = 2 then kmp.ekmp_defect else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as ekmp_dol
    from
    (
        select
            sl.region_cd as region_cd,
            sl.period_cd as period_cd,  
            coalesce(sl.mo_cd, sl.nsi_f032_mo_cd) as mcod,
            sl.sl_id,
            sl.sum_m 
        from kmp.dm_sl_f as sl
        where 1 = 1
            and sl.region_cd = {{params.region_cd}}
            and sl.period_cd = {{params.period_cd}}
            and sl.region_cd not in (99, 999)
    ) as sl
    left join kmp.dm_sl_f as zs on sl.sl_id = zs.sl_id-- случаи МП
        -- Только онкология
        and (
                substring(zs.mkb_1_cd,1,1) = ('C') 
                or
                (zs.mkb_1_cd ~'^D4[5-7].*$|^D4[5-7]\.[5-7]{1,2}$') 
                or
                (zs.mkb_1_cd ~'^D0[0-9].*$|^D0[0-9]\.[0-9]{1,2}$')
            )
        and zs.region_cd = {{params.region_cd}}
        and zs.period_cd = {{params.period_cd}}
        and zs.region_cd not in (99, 999)
    -- Отобранные случаи
    left join 
    (
        select
            job.sl_id,
            count(distinct case when job.ctrl_tip = 'МЭЭ' then job.sl_id else null end) as kol_sl_mee,
            count(distinct case when job.ctrl_tip = 'ЭКМП' then job.sl_id else null end) as kol_sl_ekmp
        from dma.kmp_result_job as job
        group by job.sl_id
    ) as job on job.sl_id = sl.sl_id
    -- Экспертизы
    left join 
    (
        select
            kmp.sl_id,
            -- МЭЭ
            -- Проведена МЭЭ, кол-во случаев
            count(distinct case when kmp.type_exp = 'МЭЭ' then kmp.sl_id else null end) as mee_kol_sl,
            -- Проведена МЭЭ, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'МЭЭ' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as mee_defect,
            -- Проведена МЭЭ, из них, применено санкции 
            sum(case when kmp.type_exp = 'МЭЭ' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as mee_sank,
            -- ЭКМП
            -- Проведена ЭКМП, кол-во случаев
            count(distinct case when kmp.type_exp = 'ЭКМП' then kmp.sl_id else null end) as ekmp_kol_sl,
            -- Проведена ЭКМП, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'ЭКМП' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as ekmp_defect,
            -- Проведена ЭКМП, из них, применено санкции 
            sum(case when kmp.type_exp = 'ЭКМП' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as ekmp_sank
        from dma.kmp_result_exp as kmp
        group by kmp.sl_id
    ) as kmp on kmp.sl_id = sl.sl_id
    where 1 = 1
    group by 
        sl.region_cd,
        sl.period_cd,
        sl.mcod
    union all
    select
        sl.region_cd as region_cd,
        sl.period_cd as "period",  
        sl.mcod as mcod,
        'ДС ЭКО' as name_indicator,
        7 as order_num, 
        count(case when zs.usl_ok_id = 2 then zs.sl_id else null end) as kol_sl_opl,
        -- % от общего числа случаев
        case
            when count(sl.sl_id) = 0
            then 0
                else count(case when zs.usl_ok_id = 2 then zs.sl_id else null end)::numeric(20,2) * 100 / count(sl.sl_id)
        end::numeric(20,2) as proc_sl,
        -- Принято к оплате - Общая стоимость
        sum(case when zs.usl_ok_id = 2 then coalesce(zs.sum_m, 0) else 0 end) as sum_opl,
        -- % от общей стоимости
        case 
            when sum(coalesce(sl.sum_m, 0)) = 0
            then 0
                else
                    sum(case
                            when zs.usl_ok_id = 2
                            then coalesce(zs.sum_m, 0)
                                else 0 end) * 100 / sum(coalesce(sl.sum_m, 0))
        end::numeric(20,2) as proc_st,
        count(distinct case when zs.usl_ok_id = 2 then zs.master_person_id else null end) as kol_prol,
        -- Количество отобранных случаев
        sum(case when zs.usl_ok_id = 2 then job.kol_sl_mee else 0 end) as kol_sl_mee,
        sum(case when zs.usl_ok_id = 2 then job.kol_sl_ekmp else 0 end) as kol_sl_ekmp,
        -- МЭЭ
        -- Проведена МЭЭ, кол-во случаев
        coalesce(sum(case when zs.usl_ok_id = 2 then kmp.mee_kol_sl else 0 end),0) as mee_kol_sl,
        -- Проведена МЭЭ, из них, с установленным дефектом
        coalesce(sum(case when zs.usl_ok_id = 2 then kmp.mee_defect else 0 end),0) as mee_defect,
        -- Проведена МЭЭ, стоимость
        sum(case when zs.usl_ok_id = 2 and kmp.mee_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as mee_st,
        -- Проведена МЭЭ, из них, применено санкции 
        sum(case when zs.usl_ok_id = 2 then coalesce(kmp.mee_sank,0) else 0 end) as mee_sank,
        -- Проведена МЭЭ, Доля случаев с нарушениями МЭЭ относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case 
                             when zs.usl_ok_id = 2
                             then kmp.mee_defect
                                 else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as mee_dol,
        -- ЭКМП
        -- Проведена ЭКМП, кол-во случаев
        coalesce(sum(case when zs.usl_ok_id = 2 then kmp.ekmp_kol_sl else 0 end),0) as ekmp_kol_sl,
        -- Проведена ЭКМП, из них, с установленным дефектом
        coalesce(sum(case when zs.usl_ok_id = 2 then kmp.ekmp_defect else 0 end),0) as ekmp_defect,
        -- Проведена ЭКМП, стоимость
        sum(case when zs.usl_ok_id = 2 and kmp.ekmp_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as ekmp_st,
        -- Проведена ЭКМП, из них, применено санкции 
        sum(case when zs.usl_ok_id = 2 then coalesce(kmp.ekmp_sank,0) else 0 end) as ekmp_sank,
        -- Проведена ЭКМП, Доля случаев с нарушениями ЭКМП относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case when zs.usl_ok_id = 2 then kmp.ekmp_defect else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as ekmp_dol
    from
    (
        select
            sl.region_cd as region_cd,
            sl.period_cd as period_cd,  
            coalesce(sl.mo_cd, sl.nsi_f032_mo_cd) as mcod,
            sl.sl_id,
            sl.sum_m 
        from kmp.dm_sl_f as sl
        where 1 = 1
            and sl.region_cd = {{params.region_cd}}
            and sl.period_cd = {{params.period_cd}}
            and sl.region_cd not in (99, 999)
    ) as sl
    left join kmp.dm_sl_f as zs on sl.sl_id = zs.sl_id -- случаи МП
        -- Только ЭКО
        and (
                substring(zs.kmk_cd,7,4) = '9021'
                or
                zs.nsi_v023_cd in ('ds02.005','ds02.008','ds02.009','ds02.010','ds02.011')
                or
                exists 
                (
                    select 1
                    from dds.usl as us
                    join dds.nsi_v001 as v1 on us.vid_vme_id = v1.id
                    where us.sl_id = zs.sl_id
                        and v1.cd in ('A11.20.019','A11.20.027','A11.20.028','A11.20.030','A11.20.030.001','A11.20.031')
                )
            )
        and zs.region_cd = {{params.region_cd}}
        and zs.period_cd = {{params.period_cd}}
        and zs.region_cd not in (99, 999)
    -- Отобранные случаи
    left join 
    (
        select
            job.sl_id,
            count(distinct case when job.ctrl_tip = 'МЭЭ' then job.sl_id else null end) as kol_sl_mee,
            count(distinct case when job.ctrl_tip = 'ЭКМП' then job.sl_id else null end) as kol_sl_ekmp
        from dma.kmp_result_job as job
        group by job.sl_id
    ) as job on job.sl_id = zs.sl_id
    -- Экспертизы
    left join 
    (
        select
            kmp.sl_id,
            -- МЭЭ
            -- Проведена МЭЭ, кол-во случаев
            count(distinct case when kmp.type_exp = 'МЭЭ' then kmp.sl_id else null end) as mee_kol_sl,
            -- Проведена МЭЭ, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'МЭЭ' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as mee_defect,
            -- Проведена МЭЭ, из них, применено санкции 
            sum(case when kmp.type_exp = 'МЭЭ' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as mee_sank,
            -- ЭКМП
            -- Проведена ЭКМП, кол-во случаев
            count(distinct case when kmp.type_exp = 'ЭКМП' then kmp.sl_id else null end) as ekmp_kol_sl,
            -- Проведена ЭКМП, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'ЭКМП' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as ekmp_defect,
            -- Проведена ЭКМП, из них, применено санкции 
            sum(case when kmp.type_exp = 'ЭКМП' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as ekmp_sank
        from dma.kmp_result_exp as kmp
        group by kmp.sl_id
    ) as kmp on kmp.sl_id = zs.sl_id
    where 1 = 1
    group by 
        sl.region_cd,
        sl.period_cd,
        sl.mcod
    union all
    select
        sl.region_cd as region_cd,
        sl.period_cd as "period",  
        sl.mcod      as mcod,
        'ДС Кардиология' as name_indicator,
        8            as order_num, 
        count(case when zs.usl_ok_id = 2 then zs.sl_id else null end) as kol_sl_opl,
        -- % от общего числа случаев
        case
            when count(sl.sl_id) = 0
            then 0
                else count(case when zs.usl_ok_id = 2 then zs.sl_id else null end)::numeric(20,2) * 100 / count(sl.sl_id)
        end::numeric(20,2) as proc_sl,
        -- Принято к оплате - Общая стоимость
        sum(case when zs.usl_ok_id = 2 then coalesce(zs.sum_m, 0) else 0 end) as sum_opl,
        -- % от общей стоимости
        case 
            when sum(coalesce(sl.sum_m, 0)) = 0
            then 0
                else
                    sum(case
                            when zs.usl_ok_id = 2
                            then coalesce(zs.sum_m, 0)
                                else 0 end) * 100 / sum(coalesce(sl.sum_m, 0))
        end::numeric(20,2) as proc_st,
        count(distinct case when zs.usl_ok_id = 2 then zs.master_person_id else null end) as kol_prol,
        -- Количество отобранных случаев
        sum(case when zs.usl_ok_id = 2 then job.kol_sl_mee else 0 end) as kol_sl_mee,
        sum(case when zs.usl_ok_id = 2 then job.kol_sl_ekmp else 0 end) as kol_sl_ekmp,
        -- МЭЭ
        -- Проведена МЭЭ, кол-во случаев
        sum(case when zs.usl_ok_id = 2 then kmp.mee_kol_sl else 0 end) as mee_kol_sl,
        -- Проведена МЭЭ, из них, с установленным дефектом
        sum(case when zs.usl_ok_id = 2 then kmp.mee_defect else 0 end) as mee_defect,
        -- Проведена МЭЭ, стоимость
        sum(case when zs.usl_ok_id = 2 and kmp.mee_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as mee_st,
        -- Проведена МЭЭ, из них, применено санкции 
        sum(case when zs.usl_ok_id = 2 then coalesce(kmp.mee_sank,0) else 0 end) as mee_sank,
        -- Проведена МЭЭ, Доля случаев с нарушениями МЭЭ относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case 
                             when zs.usl_ok_id = 2
                             then kmp.mee_defect
                                 else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as mee_dol,
        -- ЭКМП
        -- Проведена ЭКМП, кол-во случаев
        sum(case when zs.usl_ok_id = 2 then kmp.ekmp_kol_sl else 0 end) as ekmp_kol_sl,
        -- Проведена ЭКМП, из них, с установленным дефектом
        sum(case when zs.usl_ok_id = 2 then kmp.ekmp_defect else 0 end) as ekmp_defect,
        -- Проведена ЭКМП, стоимость
        sum(case when zs.usl_ok_id = 2 and kmp.ekmp_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as ekmp_st,
        -- Проведена ЭКМП, из них, применено санкции 
        sum(case when zs.usl_ok_id = 2 then coalesce(kmp.ekmp_sank,0) else 0 end) as ekmp_sank,
        -- Проведена ЭКМП, Доля случаев с нарушениями ЭКМП относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case when zs.usl_ok_id = 2 then kmp.ekmp_defect else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as ekmp_dol
    from
    (
        select
            sl.region_cd as region_cd,
            sl.period_cd as period_cd,  
            coalesce(sl.mo_cd, sl.nsi_f032_mo_cd) as mcod,
            sl.sl_id,
            sl.sum_m 
        from kmp.dm_sl_f as sl
        where 1 = 1
            and sl.region_cd = {{params.region_cd}}
            and sl.period_cd = {{params.period_cd}}
            and sl.region_cd not in (99, 999)
    ) as sl
    left join kmp.dm_sl_f as zs on sl.sl_id = zs.sl_id -- случаи МП
        -- Только кардиология
        and (
                (substring(zs.mkb_1_cd,1,3) in ('E78','I28','I50','I71'))
                or
                (zs.mkb_1_cd in ('Z95.0','Z95.1','Z95.2','Z95.3','Z95.4','Z95.5','Z95.8','Z95.9'))
                or
                (zs.mkb_1_cd ~'^Q2[0-8].*$|^Q2[0-8]\.[0-8]{1,2}$')
                or
                (zs.mkb_1_cd ~'^I0[5-9].*$|^I0[5-9]\.[5-9]{1,2}$')
                or
                (zs.mkb_1_cd ~'^I1[0-5].*$|^I1[0-5]\.[0-5]{1,2}$')
                or
                (zs.mkb_1_cd ~'^I2[0-6].*$|^I2[0-6]\.[0-6]{1,2}$')
                or
                (zs.mkb_1_cd ~'^I3[3-9].*$|^I3[3-9]\.[3-9]{1,2}$')
                or
                (zs.mkb_1_cd ~'^I4[0-2].*$|^I4[0-2]\.[0-2]{1,2}$')
                or
                (zs.mkb_1_cd ~'^I4[4-9].*$|^I4[4-9]\.[4-9]{1,2}$')
                or
                (
                    zs.mkb_1_cd in (
                    'I27.0','I27.2','I27.8','I51.0','I51.1','I51.2','I51.4',
                    'I65.2','I67.8','I69.0','I69.1','I69.2','I69.3','I69.4')
                )
            )
        and zs.region_cd = {{params.region_cd}}
        and zs.period_cd = {{params.period_cd}}
        and zs.region_cd not in (99, 999)
    -- Отобранные случаи
    left join 
    (
        select
            job.sl_id,
            count(distinct case when job.ctrl_tip = 'МЭЭ' then job.sl_id else null end) as kol_sl_mee,
            count(distinct case when job.ctrl_tip = 'ЭКМП' then job.sl_id else null end) as kol_sl_ekmp
        from dma.kmp_result_job as job
        group by job.sl_id
    ) as job on job.sl_id = sl.sl_id
    -- Экспертизы
    left join 
    (
        select
            kmp.sl_id,
            -- МЭЭ
            -- Проведена МЭЭ, кол-во случаев
            count(distinct case when kmp.type_exp = 'МЭЭ' then kmp.sl_id else null end) as mee_kol_sl,
            -- Проведена МЭЭ, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'МЭЭ' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as mee_defect,
            -- Проведена МЭЭ, из них, применено санкции 
            sum(case when kmp.type_exp = 'МЭЭ' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as mee_sank,
            -- ЭКМП
            -- Проведена ЭКМП, кол-во случаев
            count(distinct case when kmp.type_exp = 'ЭКМП' then kmp.sl_id else null end) as ekmp_kol_sl,
            -- Проведена ЭКМП, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'ЭКМП' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as ekmp_defect,
            -- Проведена ЭКМП, из них, применено санкции 
            sum(case when kmp.type_exp = 'ЭКМП' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as ekmp_sank
        from dma.kmp_result_exp as kmp
        group by kmp.sl_id
    ) as kmp on kmp.sl_id = sl.sl_id
    where 1 = 1
    group by 
        sl.region_cd,
        sl.period_cd,
        sl.mcod
    union all
    select
        zs.region_cd as region_cd,
        zs.period_cd as "period",  
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd) as mcod,
        'ДС мед. реабилитация' as name_indicator,
        9 as order_num, 
        count(case when zs.usl_ok_id = 2 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then zs.sl_id else null end) as kol_sl_opl,
        -- % от общего числа случаев
        case
            when count(zs.sl_id) = 0
            then 0
                else count(case when zs.usl_ok_id = 2 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then zs.sl_id else null end)::numeric(20,2) * 100 / count(zs.sl_id)
        end::numeric(20,2) as proc_sl,
        -- Принято к оплате - Общая стоимость
        sum(case when zs.usl_ok_id = 2 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then coalesce(zs.sum_m, 0) else 0 end) as sum_opl,
        -- % от общей стоимости
        case 
            when sum(coalesce(zs.sum_m, 0)) = 0
            then 0
                else
                    sum(case
                            when zs.usl_ok_id = 2 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37')
                            then coalesce(zs.sum_m, 0)
                                else 0 end) * 100 / sum(coalesce(zs.sum_m, 0))
        end::numeric(20,2) as proc_st,
        count(distinct case when zs.usl_ok_id = 2 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then zs.master_person_id else null end) as kol_prol,
        -- Количество отобранных случаев
        sum(case when zs.usl_ok_id = 2 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then job.kol_sl_mee else 0 end) as kol_sl_mee,
        sum(case when zs.usl_ok_id = 2 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then job.kol_sl_ekmp else 0 end) as kol_sl_ekmp,
        -- МЭЭ
        -- Проведена МЭЭ, кол-во случаев
        sum(case when zs.usl_ok_id = 2 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then kmp.mee_kol_sl else 0 end) as mee_kol_sl,
        -- Проведена МЭЭ, из них, с установленным дефектом
        sum(case when zs.usl_ok_id = 2 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then kmp.mee_defect else 0 end) as mee_defect,
        -- Проведена МЭЭ, стоимость
        sum(case when zs.usl_ok_id = 2 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') and kmp.mee_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as mee_st,
        -- Проведена МЭЭ, из них, применено санкции 
        sum(case when zs.usl_ok_id = 2 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then coalesce(kmp.mee_sank,0) else 0 end) as mee_sank,
        -- Проведена МЭЭ, Доля случаев с нарушениями МЭЭ относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case 
                             when zs.usl_ok_id = 2 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37')
                             then kmp.mee_defect
                                 else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as mee_dol,
        -- ЭКМП
        -- Проведена ЭКМП, кол-во случаев
        sum(case when zs.usl_ok_id = 2 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then kmp.ekmp_kol_sl else 0 end) as ekmp_kol_sl,
        -- Проведена ЭКМП, из них, с установленным дефектом
        sum(case when zs.usl_ok_id = 2 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then kmp.ekmp_defect else 0 end) as ekmp_defect,
        -- Проведена ЭКМП, стоимость
        sum(case when zs.usl_ok_id = 2 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') and kmp.ekmp_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as ekmp_st,
        -- Проведена ЭКМП, из них, применено санкции 
        sum(case when zs.usl_ok_id = 2 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then coalesce(kmp.ekmp_sank,0) else 0 end) as ekmp_sank,
        -- Проведена ЭКМП, Доля случаев с нарушениями ЭКМП относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case when zs.usl_ok_id = 2 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then kmp.ekmp_defect else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as ekmp_dol
    from kmp.dm_sl_f as zs  -- случаи МП
    -- Отобранные случаи
    left join 
    (
        select
            job.sl_id,
            count(distinct case when job.ctrl_tip = 'МЭЭ' then job.sl_id else null end) as kol_sl_mee,
            count(distinct case when job.ctrl_tip = 'ЭКМП' then job.sl_id else null end) as kol_sl_ekmp
        from dma.kmp_result_job as job
        group by job.sl_id
    ) as job on job.sl_id = zs.sl_id
    -- Экспертизы
    left join 
    (
        select
            kmp.sl_id,
            -- МЭЭ
            -- Проведена МЭЭ, кол-во случаев
            count(distinct case when kmp.type_exp = 'МЭЭ' then kmp.sl_id else null end) as mee_kol_sl,
            -- Проведена МЭЭ, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'МЭЭ' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as mee_defect,
            -- Проведена МЭЭ, из них, применено санкции 
            sum(case when kmp.type_exp = 'МЭЭ' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as mee_sank,
            -- ЭКМП
            -- Проведена ЭКМП, кол-во случаев
            count(distinct case when kmp.type_exp = 'ЭКМП' then kmp.sl_id else null end) as ekmp_kol_sl,
            -- Проведена ЭКМП, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'ЭКМП' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as ekmp_defect,
            -- Проведена ЭКМП, из них, применено санкции 
            sum(case when kmp.type_exp = 'ЭКМП' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as ekmp_sank
        from dma.kmp_result_exp as kmp
        group by kmp.sl_id
    ) as kmp on kmp.sl_id = zs.sl_id
    where 1 = 1
        and zs.region_cd = {{params.region_cd}}
        and zs.period_cd = {{params.period_cd}}
        and zs.region_cd not in (99, 999)
    group by 
        zs.region_cd,
        zs.period_cd,
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd)
    union all
    select
        zs.region_cd as region_cd,
        zs.period_cd as "period",  
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd) as mcod,
        'КС'         as name_indicator,
        10           as order_num, 
        count(case when zs.usl_ok_id = 1 then zs.sl_id else null end) as kol_sl_opl,
        -- % от общего числа случаев
        case
            when count(zs.sl_id) = 0
            then 0
                else count(case when zs.usl_ok_id = 1 then zs.sl_id else null end)::numeric(20,2) * 100 / count(zs.sl_id)
        end::numeric(20,2) as proc_sl,
        -- Принято к оплате - Общая стоимость
        sum(case when zs.usl_ok_id = 1 then coalesce(zs.sum_m, 0) else 0 end) as sum_opl,
        -- % от общей стоимости
        case 
            when sum(coalesce(zs.sum_m, 0)) = 0
            then 0
                else
                    sum(case
                            when zs.usl_ok_id = 1
                            then coalesce(zs.sum_m, 0)
                                else 0 end) * 100 / sum(coalesce(zs.sum_m, 0))
        end::numeric(20,2) as proc_st,
        count(distinct case when zs.usl_ok_id = 1 then zs.master_person_id else null end) as kol_prol,
        -- Количество отобранных случаев
        sum(case when zs.usl_ok_id = 1 then job.kol_sl_mee else 0 end) as kol_sl_mee,
        sum(case when zs.usl_ok_id = 1 then job.kol_sl_ekmp else 0 end) as kol_sl_ekmp,
        -- МЭЭ
        -- Проведена МЭЭ, кол-во случаев
        sum(case when zs.usl_ok_id = 1 then kmp.mee_kol_sl else 0 end) as mee_kol_sl,
        -- Проведена МЭЭ, из них, с установленным дефектом
        sum(case when zs.usl_ok_id = 1 then kmp.mee_defect else 0 end) as mee_defect,
        -- Проведена МЭЭ, стоимость
        sum(case when zs.usl_ok_id = 1 and kmp.mee_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as mee_st,
        -- Проведена МЭЭ, из них, применено санкции 
        sum(case when zs.usl_ok_id = 1 then coalesce(kmp.mee_sank,0) else 0 end) as mee_sank,
        -- Проведена МЭЭ, Доля случаев с нарушениями МЭЭ относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case 
                             when zs.usl_ok_id = 1
                             then kmp.mee_defect
                                 else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as mee_dol,
        -- ЭКМП
        -- Проведена ЭКМП, кол-во случаев
        sum(case when zs.usl_ok_id = 1 then kmp.ekmp_kol_sl else 0 end) as ekmp_kol_sl,
        -- Проведена ЭКМП, из них, с установленным дефектом
        sum(case when zs.usl_ok_id = 1 then kmp.ekmp_defect else 0 end) as ekmp_defect,
        -- Проведена ЭКМП, стоимость
        sum(case when zs.usl_ok_id = 1 and kmp.ekmp_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as ekmp_st,
        -- Проведена ЭКМП, из них, применено санкции 
        sum(case when zs.usl_ok_id = 1 then coalesce(kmp.ekmp_sank,0) else 0 end) as ekmp_sank,
        -- Проведена ЭКМП, Доля случаев с нарушениями ЭКМП относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case when zs.usl_ok_id = 1 then kmp.ekmp_defect else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as ekmp_dol
    from kmp.dm_sl_f as zs  -- случаи МП
    -- Отобранные случаи
    left join 
    (
        select
            job.sl_id,
            count(distinct case when job.ctrl_tip = 'МЭЭ' then job.sl_id else null end) as kol_sl_mee,
            count(distinct case when job.ctrl_tip = 'ЭКМП' then job.sl_id else null end) as kol_sl_ekmp
        from dma.kmp_result_job as job
        group by job.sl_id
    ) as job on job.sl_id = zs.sl_id
    -- Экспертизы
    left join 
    (
        select
            kmp.sl_id,
            -- МЭЭ
            -- Проведена МЭЭ, кол-во случаев
            count(distinct case when kmp.type_exp = 'МЭЭ' then kmp.sl_id else null end) as mee_kol_sl,
            -- Проведена МЭЭ, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'МЭЭ' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as mee_defect,
            -- Проведена МЭЭ, из них, применено санкции 
            sum(case when kmp.type_exp = 'МЭЭ' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as mee_sank,
            -- ЭКМП
            -- Проведена ЭКМП, кол-во случаев
            count(distinct case when kmp.type_exp = 'ЭКМП' then kmp.sl_id else null end) as ekmp_kol_sl,
            -- Проведена ЭКМП, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'ЭКМП' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as ekmp_defect,
            -- Проведена ЭКМП, из них, применено санкции 
            sum(case when kmp.type_exp = 'ЭКМП' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as ekmp_sank
        from dma.kmp_result_exp as kmp
        group by kmp.sl_id
    ) as kmp on kmp.sl_id = zs.sl_id
    where 1 = 1
        and zs.region_cd = {{params.region_cd}}
        and zs.period_cd = {{params.period_cd}}
        and zs.region_cd not in (99, 999)
    group by 
        zs.region_cd,
        zs.period_cd,
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd)
    union all
    select
        sl.region_cd as region_cd,
        sl.period_cd as "period",  
        sl.mcod as mcod,
        'КС Онкология' as name_indicator,
        11             as order_num, 
        count(case when zs.usl_ok_id = 1 then zs.sl_id else null end) as kol_sl_opl,
        -- % от общего числа случаев
        case
            when count(sl.sl_id) = 0
            then 0
                else count(case when zs.usl_ok_id = 1 then zs.sl_id else null end)::numeric(20,2) * 100 / count(sl.sl_id)
        end::numeric(20,2) as proc_sl,
        -- Принято к оплате - Общая стоимость
        sum(case when zs.usl_ok_id = 1 then coalesce(zs.sum_m, 0) else 0 end) as sum_opl,
        -- % от общей стоимости
        case 
            when sum(coalesce(sl.sum_m, 0)) = 0
            then 0
                else
                    sum(case
                            when zs.usl_ok_id = 1
                            then coalesce(zs.sum_m, 0)
                                else 0 end) * 100 / sum(coalesce(sl.sum_m, 0))
        end::numeric(20,2) as proc_st,
        count(distinct case when zs.usl_ok_id = 1 then zs.master_person_id else null end) as kol_prol,
        -- Количество отобранных случаев
        sum(case when zs.usl_ok_id = 1 then job.kol_sl_mee else 0 end) as kol_sl_mee,
        sum(case when zs.usl_ok_id = 1 then job.kol_sl_ekmp else 0 end) as kol_sl_ekmp,
        -- МЭЭ
        -- Проведена МЭЭ, кол-во случаев
        sum(case when zs.usl_ok_id = 1 then kmp.mee_kol_sl else 0 end) as mee_kol_sl,
        -- Проведена МЭЭ, из них, с установленным дефектом
        sum(case when zs.usl_ok_id = 1 then kmp.mee_defect else 0 end) as mee_defect,
        -- Проведена МЭЭ, стоимость
        sum(case when zs.usl_ok_id = 1 and kmp.mee_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as mee_st,
        -- Проведена МЭЭ, из них, применено санкции 
        sum(case when zs.usl_ok_id = 1 then coalesce(kmp.mee_sank,0) else 0 end) as mee_sank,
        -- Проведена МЭЭ, Доля случаев с нарушениями МЭЭ относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case 
                             when zs.usl_ok_id = 1
                             then kmp.mee_defect
                                 else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as mee_dol,
        -- ЭКМП
        -- Проведена ЭКМП, кол-во случаев
        sum(case when zs.usl_ok_id = 1 then kmp.ekmp_kol_sl else 0 end) as ekmp_kol_sl,
        -- Проведена ЭКМП, из них, с установленным дефектом
        sum(case when zs.usl_ok_id = 1 then kmp.ekmp_defect else 0 end) as ekmp_defect,
        -- Проведена ЭКМП, стоимость
        sum(case when zs.usl_ok_id = 1 and kmp.ekmp_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as ekmp_st,
        -- Проведена ЭКМП, из них, применено санкции 
        sum(case when zs.usl_ok_id = 1 then coalesce(kmp.ekmp_sank,0) else 0 end) as ekmp_sank,
        -- Проведена ЭКМП, Доля случаев с нарушениями ЭКМП относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case when zs.usl_ok_id = 1 then kmp.ekmp_defect else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as ekmp_dol
    from
    (
        select
            sl.region_cd as region_cd,
            sl.period_cd as period_cd,  
            coalesce(sl.mo_cd, sl.nsi_f032_mo_cd) as mcod,
            sl.sl_id,
            sl.sum_m 
        from kmp.dm_sl_f as sl
        where 1 = 1
            and sl.region_cd = {{params.region_cd}}
            and sl.period_cd = {{params.period_cd}}
            and sl.region_cd not in (99, 999)
    ) as sl
    left join kmp.dm_sl_f as zs on sl.sl_id = zs.sl_id-- случаи МП
        -- Только онкология
        and (
                substring(zs.mkb_1_cd,1,1) = ('C') 
                or
                (zs.mkb_1_cd ~'^D4[5-7].*$|^D4[5-7]\.[5-7]{1,2}$') 
                or
                (zs.mkb_1_cd ~'^D0[0-9].*$|^D0[0-9]\.[0-9]{1,2}$')
            )
        and zs.region_cd = {{params.region_cd}}
        and zs.period_cd = {{params.period_cd}}
        and zs.region_cd not in (99, 999)
    -- Отобранные случаи
    left join 
    (
        select
            job.sl_id,
            count(distinct case when job.ctrl_tip = 'МЭЭ' then job.sl_id else null end) as kol_sl_mee,
            count(distinct case when job.ctrl_tip = 'ЭКМП' then job.sl_id else null end) as kol_sl_ekmp
        from dma.kmp_result_job as job
        group by job.sl_id
    ) as job on job.sl_id = sl.sl_id
    -- Экспертизы
    left join 
    (
        select
            kmp.sl_id,
            -- МЭЭ
            -- Проведена МЭЭ, кол-во случаев
            count(distinct case when kmp.type_exp = 'МЭЭ' then kmp.sl_id else null end) as mee_kol_sl,
            -- Проведена МЭЭ, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'МЭЭ' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as mee_defect,
            -- Проведена МЭЭ, из них, применено санкции 
            sum(case when kmp.type_exp = 'МЭЭ' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as mee_sank,
            -- ЭКМП
            -- Проведена ЭКМП, кол-во случаев
            count(distinct case when kmp.type_exp = 'ЭКМП' then kmp.sl_id else null end) as ekmp_kol_sl,
            -- Проведена ЭКМП, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'ЭКМП' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as ekmp_defect,
            -- Проведена ЭКМП, из них, применено санкции 
            sum(case when kmp.type_exp = 'ЭКМП' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as ekmp_sank
        from dma.kmp_result_exp as kmp
        group by kmp.sl_id
    ) as kmp on kmp.sl_id = sl.sl_id
    where 1 = 1
    group by 
        sl.region_cd,
        sl.period_cd,
        sl.mcod
    union all
    select
        sl.region_cd as region_cd,
        sl.period_cd as "period",  
        sl.mcod      as mcod,
        'КС Кардиология' as name_indicator,
        12           as order_num, 
        count(case when zs.usl_ok_id = 1 then zs.sl_id else null end) as kol_sl_opl,
        -- % от общего числа случаев
        case
            when count(sl.sl_id) = 0
            then 0
                else count(case when zs.usl_ok_id = 1 then zs.sl_id else null end)::numeric(20,2) * 100 / count(sl.sl_id)
        end::numeric(20,2) as proc_sl,
        -- Принято к оплате - Общая стоимость
        sum(case when zs.usl_ok_id = 1 then coalesce(zs.sum_m, 0) else 0 end) as sum_opl,
        -- % от общей стоимости
        case 
            when sum(coalesce(sl.sum_m, 0)) = 0
            then 0
                else
                    sum(case
                            when zs.usl_ok_id = 1
                            then coalesce(zs.sum_m, 0)
                                else 0 end) * 100 / sum(coalesce(sl.sum_m, 0))
        end::numeric(20,2) as proc_st,
        count(distinct case when zs.usl_ok_id = 1 then zs.master_person_id else null end) as kol_prol,
        -- Количество отобранных случаев
        sum(case when zs.usl_ok_id = 1 then job.kol_sl_mee else 0 end) as kol_sl_mee,
        sum(case when zs.usl_ok_id = 1 then job.kol_sl_ekmp else 0 end) as kol_sl_ekmp,
        -- МЭЭ
        -- Проведена МЭЭ, кол-во случаев
        sum(case when zs.usl_ok_id = 1 then kmp.mee_kol_sl else 0 end) as mee_kol_sl,
        -- Проведена МЭЭ, из них, с установленным дефектом
        sum(case when zs.usl_ok_id = 1 then kmp.mee_defect else 0 end) as mee_defect,
        -- Проведена МЭЭ, стоимость
        sum(case when zs.usl_ok_id = 1 and kmp.mee_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as mee_st,
        -- Проведена МЭЭ, из них, применено санкции 
        sum(case when zs.usl_ok_id = 1 then coalesce(kmp.mee_sank,0) else 0 end) as mee_sank,
        -- Проведена МЭЭ, Доля случаев с нарушениями МЭЭ относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case 
                             when zs.usl_ok_id = 1
                             then kmp.mee_defect
                                 else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as mee_dol,
        -- ЭКМП
        -- Проведена ЭКМП, кол-во случаев
        sum(case when zs.usl_ok_id = 1 then kmp.ekmp_kol_sl else 0 end) as ekmp_kol_sl,
        -- Проведена ЭКМП, из них, с установленным дефектом
        sum(case when zs.usl_ok_id = 1 then kmp.ekmp_defect else 0 end) as ekmp_defect,
        -- Проведена ЭКМП, стоимость
        sum(case when zs.usl_ok_id = 1 and kmp.ekmp_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as ekmp_st,
        -- Проведена ЭКМП, из них, применено санкции 
        sum(case when zs.usl_ok_id = 1 then coalesce(kmp.ekmp_sank,0) else 0 end) as ekmp_sank,
        -- Проведена ЭКМП, Доля случаев с нарушениями ЭКМП относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case when zs.usl_ok_id = 1 then kmp.ekmp_defect else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as ekmp_dol
    from
    (
        select
            sl.region_cd as region_cd,
            sl.period_cd as period_cd,  
            coalesce(sl.mo_cd, sl.nsi_f032_mo_cd) as mcod,
            sl.sl_id,
            sl.sum_m 
        from kmp.dm_sl_f as sl
        where 1 = 1
            and sl.region_cd = {{params.region_cd}}
            and sl.period_cd = {{params.period_cd}}
            and sl.region_cd not in (99, 999)
    ) as sl
    left join kmp.dm_sl_f as zs on sl.sl_id = zs.sl_id -- случаи МП
        -- Только кардиология
        and (
                (substring(zs.mkb_1_cd,1,3) in ('E78','I28','I50','I71'))
                or
                (zs.mkb_1_cd in ('Z95.0','Z95.1','Z95.2','Z95.3','Z95.4','Z95.5','Z95.8','Z95.9'))
                or
                (zs.mkb_1_cd ~'^Q2[0-8].*$|^Q2[0-8]\.[0-8]{1,2}$')
                or
                (zs.mkb_1_cd ~'^I0[5-9].*$|^I0[5-9]\.[5-9]{1,2}$')
                or
                (zs.mkb_1_cd ~'^I1[0-5].*$|^I1[0-5]\.[0-5]{1,2}$')
                or
                (zs.mkb_1_cd ~'^I2[0-6].*$|^I2[0-6]\.[0-6]{1,2}$')
                or
                (zs.mkb_1_cd ~'^I3[3-9].*$|^I3[3-9]\.[3-9]{1,2}$')
                or
                (zs.mkb_1_cd ~'^I4[0-2].*$|^I4[0-2]\.[0-2]{1,2}$')
                or
                (zs.mkb_1_cd ~'^I4[4-9].*$|^I4[4-9]\.[4-9]{1,2}$')
                or
                (
                    zs.mkb_1_cd in (
                    'I27.0','I27.2','I27.8','I51.0','I51.1','I51.2','I51.4',
                    'I65.2','I67.8','I69.0','I69.1','I69.2','I69.3','I69.4')
                )
            )
        and zs.region_cd = {{params.region_cd}}
        and zs.period_cd = {{params.period_cd}}
        and zs.region_cd not in (99, 999)
    -- Отобранные случаи
    left join 
    (
        select
            job.sl_id,
            count(distinct case when job.ctrl_tip = 'МЭЭ' then job.sl_id else null end) as kol_sl_mee,
            count(distinct case when job.ctrl_tip = 'ЭКМП' then job.sl_id else null end) as kol_sl_ekmp
        from dma.kmp_result_job as job
        group by job.sl_id
    ) as job on job.sl_id = sl.sl_id
    -- Экспертизы
    left join 
    (
        select
            kmp.sl_id,
            -- МЭЭ
            -- Проведена МЭЭ, кол-во случаев
            count(distinct case when kmp.type_exp = 'МЭЭ' then kmp.sl_id else null end) as mee_kol_sl,
            -- Проведена МЭЭ, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'МЭЭ' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as mee_defect,
            -- Проведена МЭЭ, из них, применено санкции 
            sum(case when kmp.type_exp = 'МЭЭ' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as mee_sank,
            -- ЭКМП
            -- Проведена ЭКМП, кол-во случаев
            count(distinct case when kmp.type_exp = 'ЭКМП' then kmp.sl_id else null end) as ekmp_kol_sl,
            -- Проведена ЭКМП, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'ЭКМП' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as ekmp_defect,
            -- Проведена ЭКМП, из них, применено санкции 
            sum(case when kmp.type_exp = 'ЭКМП' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as ekmp_sank
        from dma.kmp_result_exp as kmp
        group by kmp.sl_id
    ) as kmp on kmp.sl_id = sl.sl_id
    where 1 = 1
    group by 
        sl.region_cd,
        sl.period_cd,
        sl.mcod
    union all
    select
        sl.region_cd as region_cd,
        sl.period_cd as "period",  
        sl.mcod as mcod,
        'КС Эндокринология' as name_indicator,
        13 as order_num, 
        count(case when zs.usl_ok_id = 1 then zs.sl_id else null end) as kol_sl_opl,
        -- % от общего числа случаев
        case
            when count(sl.sl_id) = 0
            then 0
                else count(case when zs.usl_ok_id = 1 then zs.sl_id else null end)::numeric(20,2) * 100 / count(sl.sl_id)
        end::numeric(20,2) as proc_sl,
        -- Принято к оплате - Общая стоимость
        sum(case when zs.usl_ok_id = 1 then coalesce(zs.sum_m, 0) else 0 end) as sum_opl,
        -- % от общей стоимости
        case 
            when sum(coalesce(sl.sum_m, 0)) = 0
            then 0
                else
                    sum(case
                            when zs.usl_ok_id = 1
                            then coalesce(zs.sum_m, 0)
                                else 0 end) * 100 / sum(coalesce(sl.sum_m, 0))
        end::numeric(20,2) as proc_st,
        count(distinct case when zs.usl_ok_id = 1 then zs.master_person_id else null end) as kol_prol,
        -- Количество отобранных случаев
        sum(case when zs.usl_ok_id = 1 then job.kol_sl_mee else 0 end) as kol_sl_mee,
        sum(case when zs.usl_ok_id = 1 then job.kol_sl_ekmp else 0 end) as kol_sl_ekmp,
        -- МЭЭ
        -- Проведена МЭЭ, кол-во случаев
        sum(case when zs.usl_ok_id = 1 then kmp.mee_kol_sl else 0 end) as mee_kol_sl,
        -- Проведена МЭЭ, из них, с установленным дефектом
        sum(case when zs.usl_ok_id = 1 then kmp.mee_defect else 0 end) as mee_defect,
        -- Проведена МЭЭ, стоимость
        sum(case when zs.usl_ok_id = 1 and kmp.mee_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as mee_st,
        -- Проведена МЭЭ, из них, применено санкции 
        sum(case when zs.usl_ok_id = 1 then coalesce(kmp.mee_sank,0) else 0 end) as mee_sank,
        -- Проведена МЭЭ, Доля случаев с нарушениями МЭЭ относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case 
                             when zs.usl_ok_id = 1
                             then kmp.mee_defect
                                 else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as mee_dol,
        -- ЭКМП
        -- Проведена ЭКМП, кол-во случаев
        sum(case when zs.usl_ok_id = 1 then kmp.ekmp_kol_sl else 0 end) as ekmp_kol_sl,
        -- Проведена ЭКМП, из них, с установленным дефектом
        sum(case when zs.usl_ok_id = 1 then kmp.ekmp_defect else 0 end) as ekmp_defect,
        -- Проведена ЭКМП, стоимость
        sum(case when zs.usl_ok_id = 1 and kmp.ekmp_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as ekmp_st,
        -- Проведена ЭКМП, из них, применено санкции 
        sum(case when zs.usl_ok_id = 1 then coalesce(kmp.ekmp_sank,0) else 0 end) as ekmp_sank,
        -- Проведена ЭКМП, Доля случаев с нарушениями ЭКМП относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case when zs.usl_ok_id = 1 then kmp.ekmp_defect else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as ekmp_dol
    from
    (
        select
            sl.region_cd as region_cd,
            sl.period_cd as period_cd,  
            coalesce(sl.mo_cd, sl.nsi_f032_mo_cd) as mcod,
            sl.sl_id,
            sl.sum_m 
        from kmp.dm_sl_f as sl
        where 1 = 1
            and sl.region_cd = {{params.region_cd}}
            and sl.period_cd = {{params.period_cd}}
            and sl.region_cd not in (99, 999)
    ) as sl
    left join kmp.dm_sl_f as zs on sl.sl_id = zs.sl_id -- случаи МП
        -- Только эндокринология
        and (
                (substring(zs.mkb_1_cd,1,3) = 'E11')
                or
                (
                    zs.mkb_1_cd in 
                    (
                        'E34.8', 'D13.7', 'D35.0', 'D35.1', 'D35.2', 'D35.8', 'D44.8',
                        'E34.5', 'E22.0', 'E04.1', 'E04.2', 'E05.1', 'E05.2', 'E21.0'
                    )
                )
                or
                (substring(zs.mkb_1_cd,1,3) = 'E10' and zs.mkb_1_cd not in ('E10.0','E10.1'))
            )
        and zs.region_cd = {{params.region_cd}}
        and zs.period_cd = {{params.period_cd}}
        and zs.region_cd not in (99, 999)
    -- Отобранные случаи
    left join 
    (
        select
            job.sl_id,
            count(distinct case when job.ctrl_tip = 'МЭЭ' then job.sl_id else null end) as kol_sl_mee,
            count(distinct case when job.ctrl_tip = 'ЭКМП' then job.sl_id else null end) as kol_sl_ekmp
        from dma.kmp_result_job as job
        group by job.sl_id
    ) as job on job.sl_id = zs.sl_id
    -- Экспертизы
    left join 
    (
        select
            kmp.sl_id,
            -- МЭЭ
            -- Проведена МЭЭ, кол-во случаев
            count(distinct case when kmp.type_exp = 'МЭЭ' then kmp.sl_id else null end) as mee_kol_sl,
            -- Проведена МЭЭ, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'МЭЭ' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as mee_defect,
            -- Проведена МЭЭ, из них, применено санкции 
            sum(case when kmp.type_exp = 'МЭЭ' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as mee_sank,
            -- ЭКМП
            -- Проведена ЭКМП, кол-во случаев
            count(distinct case when kmp.type_exp = 'ЭКМП' then kmp.sl_id else null end) as ekmp_kol_sl,
            -- Проведена ЭКМП, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'ЭКМП' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as ekmp_defect,
            -- Проведена ЭКМП, из них, применено санкции 
            sum(case when kmp.type_exp = 'ЭКМП' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as ekmp_sank
        from dma.kmp_result_exp as kmp
        group by kmp.sl_id
    ) as kmp on kmp.sl_id = zs.sl_id
    where 1 = 1
    group by 
        sl.region_cd,
        sl.period_cd,
        sl.mcod
    union all
    select
        zs.region_cd as region_cd,
        zs.period_cd as "period",  
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd) as mcod,
        'КС мед. реабилитация' as name_indicator,
        14 as order_num, 
        count(case when zs.usl_ok_id = 1 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then zs.sl_id else null end) as kol_sl_opl,
        -- % от общего числа случаев
        case
            when count(zs.sl_id) = 0
            then 0
                else count(case when zs.usl_ok_id = 1 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then zs.sl_id else null end)::numeric(20,2) * 100 / count(zs.sl_id)
        end::numeric(20,2) as proc_sl,
        -- Принято к оплате - Общая стоимость
        sum(case when zs.usl_ok_id = 1 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then coalesce(zs.sum_m, 0) else 0 end) as sum_opl,
        -- % от общей стоимости
        case 
            when sum(coalesce(zs.sum_m, 0)) = 0
            then 0
                else
                    sum(case
                            when zs.usl_ok_id = 1 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37')
                            then coalesce(zs.sum_m, 0)
                                else 0 end) * 100 / sum(coalesce(zs.sum_m, 0))
        end::numeric(20,2) as proc_st,
        count(distinct case when zs.usl_ok_id = 1 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then zs.master_person_id else null end) as kol_prol,
        -- Количество отобранных случаев
        sum(case when zs.usl_ok_id = 1 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then job.kol_sl_mee else 0 end) as kol_sl_mee,
        sum(case when zs.usl_ok_id = 1 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then job.kol_sl_ekmp else 0 end) as kol_sl_ekmp,
        -- МЭЭ
        -- Проведена МЭЭ, кол-во случаев
        sum(case when zs.usl_ok_id = 1 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then kmp.mee_kol_sl else 0 end) as mee_kol_sl,
        -- Проведена МЭЭ, из них, с установленным дефектом
        sum(case when zs.usl_ok_id = 1 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then kmp.mee_defect else 0 end) as mee_defect,
        -- Проведена МЭЭ, стоимость
        sum(case when zs.usl_ok_id = 1 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') and kmp.mee_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as mee_st,
        -- Проведена МЭЭ, из них, применено санкции 
        sum(case when zs.usl_ok_id = 1 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then coalesce(kmp.mee_sank,0) else 0 end) as mee_sank,
        -- Проведена МЭЭ, Доля случаев с нарушениями МЭЭ относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case 
                             when zs.usl_ok_id = 1 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37')
                             then kmp.mee_defect
                                 else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as mee_dol,
        -- ЭКМП
        -- Проведена ЭКМП, кол-во случаев
        sum(case when zs.usl_ok_id = 1 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then kmp.ekmp_kol_sl else 0 end) as ekmp_kol_sl,
        -- Проведена ЭКМП, из них, с установленным дефектом
        sum(case when zs.usl_ok_id = 1 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then kmp.ekmp_defect else 0 end) as ekmp_defect,
        -- Проведена ЭКМП, стоимость
        sum(case when zs.usl_ok_id = 1 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') and kmp.ekmp_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as ekmp_st,
        -- Проведена ЭКМП, из них, применено санкции 
        sum(case when zs.usl_ok_id = 1 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then coalesce(kmp.ekmp_sank,0) else 0 end) as ekmp_sank,
        -- Проведена ЭКМП, Доля случаев с нарушениями ЭКМП относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case when zs.usl_ok_id = 1 and (zs.nsi_v002_b_id = 158 or left(zs.nsi_v023_cd,4) = 'st37') then kmp.ekmp_defect else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as ekmp_dol
    from kmp.dm_sl_f as zs  -- случаи МП
    -- Отобранные случаи
    left join 
    (
        select
            job.sl_id,
            count(distinct case when job.ctrl_tip = 'МЭЭ' then job.sl_id else null end) as kol_sl_mee,
            count(distinct case when job.ctrl_tip = 'ЭКМП' then job.sl_id else null end) as kol_sl_ekmp
        from dma.kmp_result_job as job
        group by job.sl_id
    ) as job on job.sl_id = zs.sl_id
    -- Экспертизы
    left join 
    (
        select
            kmp.sl_id,
            -- МЭЭ
            -- Проведена МЭЭ, кол-во случаев
            count(distinct case when kmp.type_exp = 'МЭЭ' then kmp.sl_id else null end) as mee_kol_sl,
            -- Проведена МЭЭ, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'МЭЭ' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as mee_defect,
            -- Проведена МЭЭ, из них, применено санкции 
            sum(case when kmp.type_exp = 'МЭЭ' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as mee_sank,
            -- ЭКМП
            -- Проведена ЭКМП, кол-во случаев
            count(distinct case when kmp.type_exp = 'ЭКМП' then kmp.sl_id else null end) as ekmp_kol_sl,
            -- Проведена ЭКМП, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'ЭКМП' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as ekmp_defect,
            -- Проведена ЭКМП, из них, применено санкции 
            sum(case when kmp.type_exp = 'ЭКМП' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as ekmp_sank
        from dma.kmp_result_exp as kmp
        group by kmp.sl_id
    ) as kmp on kmp.sl_id = zs.sl_id
    where 1 = 1
        and zs.region_cd = {{params.region_cd}}
        and zs.period_cd = {{params.period_cd}}
        and zs.region_cd not in (99, 999)
    group by 
        zs.region_cd,
        zs.period_cd,
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd)
    union all
    select
        zs.region_cd as region_cd,
        zs.period_cd as "period",  
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd) as mcod,
        'СМП' as name_indicator,
        2 as order_num, 
        count(case when v8."name" = 'специализированная медицинская помощь' then zs.sl_id else null end) as kol_sl_opl,
        -- % от общего числа случаев
        case
            when count(zs.sl_id) = 0
            then 0
                else count(case when v8."name" = 'специализированная медицинская помощь' then zs.sl_id else null end)::numeric(20,2) * 100 / count(zs.sl_id)
        end::numeric(20,2) as proc_sl,
        -- Принято к оплате - Общая стоимость
        sum(case when v8."name" = 'специализированная медицинская помощь' then coalesce(zs.sum_m, 0) else 0 end) as sum_opl,
        -- % от общей стоимости
        case 
            when sum(coalesce(zs.sum_m, 0)) = 0
            then 0
                else
                    sum(case
                            when v8."name" = 'специализированная медицинская помощь'
                            then coalesce(zs.sum_m, 0)
                                else 0 end) * 100 / sum(coalesce(zs.sum_m, 0))
        end::numeric(20,2) as proc_st,
        count(distinct case when v8."name" = 'специализированная медицинская помощь' then zs.master_person_id else null end) as kol_prol,
        -- Количество отобранных случаев
        sum(case when v8."name" = 'специализированная медицинская помощь' and job.sl_id is not null then job.kol_sl_mee else 0 end) as kol_sl_mee,
        sum(case when v8."name" = 'специализированная медицинская помощь' and job.sl_id is not null then job.kol_sl_ekmp else 0 end) as kol_sl_ekmp,
        -- МЭЭ
        -- Проведена МЭЭ, кол-во случаев
        sum(case when v8."name" = 'специализированная медицинская помощь' and kmp.sl_id is not null then kmp.mee_kol_sl else 0 end) as mee_kol_sl,
        -- Проведена МЭЭ, из них, с установленным дефектом
        sum(case when v8."name" = 'специализированная медицинская помощь' and kmp.sl_id is not null then kmp.mee_defect else 0 end) as mee_defect,
        -- Проведена МЭЭ, стоимость
        sum(case when v8."name" = 'специализированная медицинская помощь' and kmp.sl_id is not null and kmp.mee_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as mee_st,
        -- Проведена МЭЭ, из них, применено санкции 
        sum(case when v8."name" = 'специализированная медицинская помощь' and kmp.sl_id is not null then coalesce(kmp.mee_sank,0) else 0 end) as mee_sank,
        -- Проведена МЭЭ, Доля случаев с нарушениями МЭЭ относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case 
                             when v8."name" = 'специализированная медицинская помощь' and kmp.sl_id is not null
                             then kmp.mee_defect
                                 else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as mee_dol,
        -- ЭКМП
        -- Проведена ЭКМП, кол-во случаев
        sum(case when v8."name" = 'специализированная медицинская помощь' and kmp.sl_id is not null then kmp.ekmp_kol_sl else 0 end) as ekmp_kol_sl,
        -- Проведена ЭКМП, из них, с установленным дефектом
        sum(case when v8."name" = 'специализированная медицинская помощь' and kmp.sl_id is not null then kmp.ekmp_defect else 0 end) as ekmp_defect,
        -- Проведена ЭКМП, стоимость
        sum(case when v8."name" = 'специализированная медицинская помощь' and kmp.sl_id is not null and kmp.ekmp_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as ekmp_st,
        -- Проведена ЭКМП, из них, применено санкции 
        sum(case when v8."name" = 'специализированная медицинская помощь' and kmp.sl_id is not null then coalesce(kmp.ekmp_sank,0) else 0 end) as ekmp_sank,
        -- Проведена ЭКМП, Доля случаев с нарушениями ЭКМП относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case 
                             when v8."name" = 'специализированная медицинская помощь' and kmp.sl_id is not null 
                             then kmp.ekmp_defect 
                                 else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as ekmp_dol
    from kmp.dm_sl_f as zs  -- случаи МП
    left join dds.nsi_v008 as v8 on zs.vidpom_id = v8.id
    -- Отобранные случаи
    left join 
    (
        select
            job.sl_id,
            count(distinct case when job.ctrl_tip = 'МЭЭ' then job.sl_id else null end) as kol_sl_mee,
            count(distinct case when job.ctrl_tip = 'ЭКМП' then job.sl_id else null end) as kol_sl_ekmp
        from dma.kmp_result_job as job
        group by job.sl_id
    ) as job on job.sl_id = zs.sl_id
    -- Экспертизы
    left join 
    (
        select
            kmp.sl_id,
            -- МЭЭ
            -- Проведена МЭЭ, кол-во случаев
            count(distinct case when kmp.type_exp = 'МЭЭ' then kmp.sl_id else null end) as mee_kol_sl,
            -- Проведена МЭЭ, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'МЭЭ' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as mee_defect,
            -- Проведена МЭЭ, из них, применено санкции 
            sum(case when kmp.type_exp = 'МЭЭ' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as mee_sank,
            -- ЭКМП
            -- Проведена ЭКМП, кол-во случаев
            count(distinct case when kmp.type_exp = 'ЭКМП' then kmp.sl_id else null end) as ekmp_kol_sl,
            -- Проведена ЭКМП, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'ЭКМП' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as ekmp_defect,
            -- Проведена ЭКМП, из них, применено санкции 
            sum(case when kmp.type_exp = 'ЭКМП' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as ekmp_sank
        from dma.kmp_result_exp as kmp
        group by kmp.sl_id
    ) as kmp on kmp.sl_id = zs.sl_id
    where 1 = 1
        and zs.period_cd = {{params.period_cd}}
        and zs.region_cd in (99, 999)
    group by 
        zs.region_cd,
        zs.period_cd,
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd)
    union all
    select
        zs.region_cd as region_cd,
        zs.period_cd as "period",  
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd) as mcod,
        'ВМП' as name_indicator,
        3 as order_num, 
        count(case 
                  when 
                  (
                      v8."name" = 'высокотехнологичная медицинская помощь'
                      or
                      (
                          v8."name" = 'высокотехнологичная специализированная медицинская помощь'
                          and 
                          substring(zs.kmk_cd,10,1) not in ('3','4','5','6','7','8','А','Б')
                      )
                  )
                  then zs.sl_id 
                      else null end) as kol_sl_opl,
        -- % от общего числа случаев
        case
            when count(zs.sl_id) = 0
            then 0
                else count(case 
                               when                   
                               (
                                   v8."name" = 'высокотехнологичная медицинская помощь'
                                   or
                                   (
                                       v8."name" = 'высокотехнологичная специализированная медицинская помощь'
                                       and 
                                       substring(zs.kmk_cd,10,1) not in ('3','4','5','6','7','8','А','Б')
                                   )
                               )
                               then zs.sl_id 
                                   else null end)::numeric(20,2) * 100 / count(zs.sl_id)
        end::numeric(20,2) as proc_sl,
        -- Принято к оплате - Общая стоимость
        sum(case 
                when                   
                (
                    v8."name" = 'высокотехнологичная медицинская помощь'
                    or
                    (
                        v8."name" = 'высокотехнологичная специализированная медицинская помощь'
                        and 
                        substring(zs.kmk_cd,10,1) not in ('3','4','5','6','7','8','А','Б')
                    )
                )
                then coalesce(zs.sum_m, 0) 
                    else 0 end) as sum_opl,
        -- % от общей стоимости
        case 
            when sum(coalesce(zs.sum_m, 0)) = 0
            then 0
                else
                    sum(case
                            when
                            (
                                v8."name" = 'высокотехнологичная медицинская помощь'
                                or
                                (
                                    v8."name" = 'высокотехнологичная специализированная медицинская помощь'
                                    and 
                                    substring(zs.kmk_cd,10,1) not in ('3','4','5','6','7','8','А','Б')
                                )
                            )
                            then coalesce(zs.sum_m, 0)
                                else 0 end) * 100 / sum(coalesce(zs.sum_m, 0))
        end::numeric(20,2) as proc_st,
        count(distinct case 
                           when
                           (
                               v8."name" = 'высокотехнологичная медицинская помощь'
                               or
                               (
                                   v8."name" = 'высокотехнологичная специализированная медицинская помощь'
                                   and 
                                   substring(zs.kmk_cd,10,1) not in ('3','4','5','6','7','8','А','Б')
                               )
                           )
                           then zs.master_person_id 
                               else null end) as kol_prol,
        -- Количество отобранных случаев
        sum(case 
                when 
                (
                    v8."name" = 'высокотехнологичная медицинская помощь'
                    or
                    (
                        v8."name" = 'высокотехнологичная специализированная медицинская помощь'
                        and 
                        substring(zs.kmk_cd,10,1) not in ('3','4','5','6','7','8','А','Б')
                    )
                )
                    and job.sl_id is not null 
                then job.kol_sl_mee 
                    else 0 end) as kol_sl_mee,
        sum(case 
                when                             
                (
                    v8."name" = 'высокотехнологичная медицинская помощь'
                    or
                    (
                        v8."name" = 'высокотехнологичная специализированная медицинская помощь'
                        and 
                        substring(zs.kmk_cd,10,1) not in ('3','4','5','6','7','8','А','Б')
                    )
                )
                    and job.sl_id is not null 
                then job.kol_sl_ekmp 
                    else 0 end) as kol_sl_ekmp,
        -- МЭЭ
        -- Проведена МЭЭ, кол-во случаев
        sum(case 
                when                             
                (
                    v8."name" = 'высокотехнологичная медицинская помощь'
                    or
                    (
                        v8."name" = 'высокотехнологичная специализированная медицинская помощь'
                        and 
                        substring(zs.kmk_cd,10,1) not in ('3','4','5','6','7','8','А','Б')
                    )
                )
                    and kmp.sl_id is not null 
                then kmp.mee_kol_sl 
                    else 0 end) as mee_kol_sl,
        -- Проведена МЭЭ, из них, с установленным дефектом
        sum(case 
                when                             
                (
                    v8."name" = 'высокотехнологичная медицинская помощь'
                    or
                    (
                        v8."name" = 'высокотехнологичная специализированная медицинская помощь'
                        and 
                        substring(zs.kmk_cd,10,1) not in ('3','4','5','6','7','8','А','Б')
                    )
                )
                    and kmp.sl_id is not null 
                then kmp.mee_defect 
                    else 0 end) as mee_defect,
        -- Проведена МЭЭ, стоимость
        sum(case 
                when                             
                (
                    v8."name" = 'высокотехнологичная медицинская помощь'
                    or
                    (
                        v8."name" = 'высокотехнологичная специализированная медицинская помощь'
                        and 
                        substring(zs.kmk_cd,10,1) not in ('3','4','5','6','7','8','А','Б')
                    )
                )
                    and kmp.sl_id is not null 
                    and kmp.mee_kol_sl > 0 
                then coalesce(zs.sum_m, 0) 
                   else 0 end) as mee_st,
        -- Проведена МЭЭ, из них, применено санкции 
        sum(case 
                when                             
                (
                    v8."name" = 'высокотехнологичная медицинская помощь'
                    or
                    (
                        v8."name" = 'высокотехнологичная специализированная медицинская помощь'
                        and 
                        substring(zs.kmk_cd,10,1) not in ('3','4','5','6','7','8','А','Б')
                    )
                )
                    and kmp.sl_id is not null 
                then coalesce(kmp.mee_sank,0) 
                    else 0 end) as mee_sank,
        -- Проведена МЭЭ, Доля случаев с нарушениями МЭЭ относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case 
                             when                             
                             (
                                v8."name" = 'высокотехнологичная медицинская помощь'
                                or
                                (
                                    v8."name" = 'высокотехнологичная специализированная медицинская помощь'
                                    and 
                                    substring(zs.kmk_cd,10,1) not in ('3','4','5','6','7','8','А','Б')
                                )
                            )
                                 and kmp.sl_id is not null
                             then kmp.mee_defect
                                 else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as mee_dol,
        -- ЭКМП
        -- Проведена ЭКМП, кол-во случаев
        sum(case 
                when                             
                (
                    v8."name" = 'высокотехнологичная медицинская помощь'
                    or
                    (
                        v8."name" = 'высокотехнологичная специализированная медицинская помощь'
                        and 
                        substring(zs.kmk_cd,10,1) not in ('3','4','5','6','7','8','А','Б')
                    )
                )
                    and kmp.sl_id is not null 
                then kmp.ekmp_kol_sl 
                    else 0 end) as ekmp_kol_sl,
        -- Проведена ЭКМП, из них, с установленным дефектом
        sum(case 
                when                             
                (
                    v8."name" = 'высокотехнологичная медицинская помощь'
                    or
                    (
                        v8."name" = 'высокотехнологичная специализированная медицинская помощь'
                        and 
                        substring(zs.kmk_cd,10,1) not in ('3','4','5','6','7','8','А','Б')
                    )
                )
                    and kmp.sl_id is not null 
                then kmp.ekmp_defect 
                    else 0 end) as ekmp_defect,
        -- Проведена ЭКМП, стоимость
        sum(case 
                when                             
                (
                    v8."name" = 'высокотехнологичная медицинская помощь'
                    or
                    (
                        v8."name" = 'высокотехнологичная специализированная медицинская помощь'
                        and 
                        substring(zs.kmk_cd,10,1) not in ('3','4','5','6','7','8','А','Б')
                    )
                )
                    and kmp.sl_id is not null
                    and kmp.ekmp_kol_sl > 0 
                then coalesce(zs.sum_m, 0) 
                    else 0 end) as ekmp_st,
        -- Проведена ЭКМП, из них, применено санкции 
        sum(case 
                when                             
                (
                    v8."name" = 'высокотехнологичная медицинская помощь'
                    or
                    (
                        v8."name" = 'высокотехнологичная специализированная медицинская помощь'
                        and 
                        substring(zs.kmk_cd,10,1) not in ('3','4','5','6','7','8','А','Б')
                    )
                )
                    and kmp.sl_id is not null 
                then coalesce(kmp.ekmp_sank,0) 
                    else 0 end) as ekmp_sank,
        -- Проведена ЭКМП, Доля случаев с нарушениями ЭКМП относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case 
                             when                             
                             (
                                 v8."name" = 'высокотехнологичная медицинская помощь'
                                 or
                                 (
                                     v8."name" = 'высокотехнологичная специализированная медицинская помощь'
                                     and 
                                     substring(zs.kmk_cd,10,1) not in ('3','4','5','6','7','8','А','Б')
                                 )
                             )
                                 and kmp.sl_id is not null 
                             then kmp.ekmp_defect 
                                 else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as ekmp_dol
    from kmp.dm_sl_f as zs  -- случаи МП
    left join dds.nsi_v008 as v8 on zs.vidpom_id = v8.id
    -- Отобранные случаи
    left join 
    (
        select
            job.sl_id,
            count(distinct case when job.ctrl_tip = 'МЭЭ' then job.sl_id else null end) as kol_sl_mee,
            count(distinct case when job.ctrl_tip = 'ЭКМП' then job.sl_id else null end) as kol_sl_ekmp
        from dma.kmp_result_job as job
        group by job.sl_id
    ) as job on job.sl_id = zs.sl_id
    -- Экспертизы
    left join 
    (
        select
            kmp.sl_id,
            -- МЭЭ
            -- Проведена МЭЭ, кол-во случаев
            count(distinct case when kmp.type_exp = 'МЭЭ' then kmp.sl_id else null end) as mee_kol_sl,
            -- Проведена МЭЭ, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'МЭЭ' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as mee_defect,
            -- Проведена МЭЭ, из них, применено санкции 
            sum(case when kmp.type_exp = 'МЭЭ' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as mee_sank,
            -- ЭКМП
            -- Проведена ЭКМП, кол-во случаев
            count(distinct case when kmp.type_exp = 'ЭКМП' then kmp.sl_id else null end) as ekmp_kol_sl,
            -- Проведена ЭКМП, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'ЭКМП' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as ekmp_defect,
            -- Проведена ЭКМП, из них, применено санкции 
            sum(case when kmp.type_exp = 'ЭКМП' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as ekmp_sank
        from dma.kmp_result_exp as kmp
        group by kmp.sl_id
    ) as kmp on kmp.sl_id = zs.sl_id
    where 1 = 1
        and zs.region_cd in (99, 999)
        and zs.period_cd = {{params.period_cd}}
    group by 
        zs.region_cd,
        zs.period_cd,
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd)
    union all
    select
        zs.region_cd as region_cd,
        zs.period_cd as "period",  
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd) as mcod,
        'ВМП3' as name_indicator,
        4 as order_num, 
        count(case 
                  when v8."name" = 'высокотехнологичная специализированная медицинская помощь' 
                      and substring(zs.kmk_cd,10,1) in ('3','4','5','6','7','8','А','Б') 
                  then zs.sl_id 
                      else null end) as kol_sl_opl,
        -- % от общего числа случаев
        case
            when count(zs.sl_id) = 0
            then 0
                else count(case 
                               when v8."name" = 'высокотехнологичная специализированная медицинская помощь' 
                                   and substring(zs.kmk_cd,10,1) in ('3','4','5','6','7','8','А','Б') 
                               then zs.sl_id 
                                   else null end)::numeric(20,2) * 100 / count(zs.sl_id)
        end::numeric(20,2) as proc_sl,
        -- Принято к оплате - Общая стоимость
        sum(case 
                when v8."name" = 'высокотехнологичная специализированная медицинская помощь' 
                    and substring(zs.kmk_cd,10,1) in ('3','4','5','6','7','8','А','Б') 
                then coalesce(zs.sum_m, 0) 
                    else 0 end) as sum_opl,
        -- % от общей стоимости
        case 
            when sum(coalesce(zs.sum_m, 0)) = 0
            then 0
                else
                    sum(case
                            when v8."name" = 'высокотехнологичная специализированная медицинская помощь' 
                                and substring(zs.kmk_cd,10,1) in ('3','4','5','6','7','8','А','Б')
                            then coalesce(zs.sum_m, 0)
                                else 0 end) * 100 / sum(coalesce(zs.sum_m, 0))
        end::numeric(20,2) as proc_st,
        count(distinct case 
                           when v8."name" = 'высокотехнологичная специализированная медицинская помощь' 
                               and substring(zs.kmk_cd,10,1) in ('3','4','5','6','7','8','А','Б') 
                           then zs.master_person_id 
                               else null end) as kol_prol,
        -- Количество отобранных случаев
        sum(case 
                when v8."name" = 'высокотехнологичная специализированная медицинская помощь' 
                    and substring(zs.kmk_cd,10,1) in ('3','4','5','6','7','8','А','Б') 
                    and job.sl_id is not null 
                then job.kol_sl_mee 
                    else 0 end) as kol_sl_mee,
        sum(case 
                when v8."name" = 'высокотехнологичная специализированная медицинская помощь' 
                    and substring(zs.kmk_cd,10,1) in ('3','4','5','6','7','8','А','Б') 
                    and job.sl_id is not null 
                then job.kol_sl_ekmp 
                    else 0 end) as kol_sl_ekmp,
        -- МЭЭ
        -- Проведена МЭЭ, кол-во случаев
        sum(case 
                when v8."name" = 'высокотехнологичная специализированная медицинская помощь' 
                    and substring(zs.kmk_cd,10,1) in ('3','4','5','6','7','8','А','Б') 
                    and kmp.sl_id is not null 
                then kmp.mee_kol_sl 
                    else 0 end) as mee_kol_sl,
        -- Проведена МЭЭ, из них, с установленным дефектом
        sum(case 
                when v8."name" = 'высокотехнологичная специализированная медицинская помощь' 
                    and substring(zs.kmk_cd,10,1) in ('3','4','5','6','7','8','А','Б') 
                    and kmp.sl_id is not null 
                then kmp.mee_defect 
                    else 0 end) as mee_defect,
        -- Проведена МЭЭ, стоимость
        sum(case 
                when v8."name" = 'высокотехнологичная специализированная медицинская помощь' 
                    and substring(zs.kmk_cd,10,1) in ('3','4','5','6','7','8','А','Б') 
                    and kmp.sl_id is not null 
                    and kmp.mee_kol_sl > 0 
                then coalesce(zs.sum_m, 0) 
                    else 0 end) as mee_st,
        -- Проведена МЭЭ, из них, применено санкции 
        sum(case 
                when v8."name" = 'высокотехнологичная специализированная медицинская помощь' 
                    and substring(zs.kmk_cd,10,1) in ('3','4','5','6','7','8','А','Б') 
                    and kmp.sl_id is not null 
                then coalesce(kmp.mee_sank,0) 
                    else 0 end) as mee_sank,
        -- Проведена МЭЭ, Доля случаев с нарушениями МЭЭ относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case 
                             when v8."name" = 'высокотехнологичная специализированная медицинская помощь' 
                                 and substring(zs.kmk_cd,10,1) in ('3','4','5','6','7','8','А','Б') 
                                 and kmp.sl_id is not null
                             then kmp.mee_defect
                                 else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as mee_dol,
        -- ЭКМП
        -- Проведена ЭКМП, кол-во случаев
        sum(case 
                when v8."name" = 'высокотехнологичная специализированная медицинская помощь' 
                    and substring(zs.kmk_cd,10,1) in ('3','4','5','6','7','8','А','Б') 
                    and kmp.sl_id is not null 
                then kmp.ekmp_kol_sl 
                    else 0 end) as ekmp_kol_sl,
        -- Проведена ЭКМП, из них, с установленным дефектом
        sum(case 
                when v8."name" = 'высокотехнологичная специализированная медицинская помощь' 
                    and substring(zs.kmk_cd,10,1) in ('3','4','5','6','7','8','А','Б') 
                    and kmp.sl_id is not null 
                then kmp.ekmp_defect 
                    else 0 end) as ekmp_defect,
        -- Проведена ЭКМП, стоимость
        sum(case 
                when v8."name" = 'высокотехнологичная специализированная медицинская помощь' 
                    and substring(zs.kmk_cd,10,1) in ('3','4','5','6','7','8','А','Б') 
                    and kmp.sl_id is not null 
                    and kmp.ekmp_kol_sl > 0 
                then coalesce(zs.sum_m, 0) 
                    else 0 end) as ekmp_st,
        -- Проведена ЭКМП, из них, применено санкции 
        sum(case 
                when v8."name" = 'высокотехнологичная специализированная медицинская помощь' 
                    and substring(zs.kmk_cd,10,1) in ('3','4','5','6','7','8','А','Б') 
                    and kmp.sl_id is not null 
                then coalesce(kmp.ekmp_sank,0) 
                    else 0 end) as ekmp_sank,
        -- Проведена ЭКМП, Доля случаев с нарушениями ЭКМП относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case 
                             when v8."name" = 'высокотехнологичная специализированная медицинская помощь' 
                                 and substring(zs.kmk_cd,10,1) in ('3','4','5','6','7','8','А','Б') 
                                 and kmp.sl_id is not null 
                             then kmp.ekmp_defect 
                                 else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as ekmp_dol
    from kmp.dm_sl_f as zs  -- случаи МП
    left join dds.nsi_v008 as v8 on zs.vidpom_id = v8.id
    -- Отобранные случаи
    left join
    (
        select
            job.sl_id,
            count(distinct case when job.ctrl_tip = 'МЭЭ' then job.sl_id else null end) as kol_sl_mee,
            count(distinct case when job.ctrl_tip = 'ЭКМП' then job.sl_id else null end) as kol_sl_ekmp
        from dma.kmp_result_job as job
        group by job.sl_id
    ) as job on job.sl_id = zs.sl_id
    -- Экспертизы
    left join 
    (
        select
            kmp.sl_id,
            -- МЭЭ
            -- Проведена МЭЭ, кол-во случаев
            count(distinct case when kmp.type_exp = 'МЭЭ' then kmp.sl_id else null end) as mee_kol_sl,
            -- Проведена МЭЭ, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'МЭЭ' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as mee_defect,
            -- Проведена МЭЭ, из них, применено санкции 
            sum(case when kmp.type_exp = 'МЭЭ' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as mee_sank,
            -- ЭКМП
            -- Проведена ЭКМП, кол-во случаев
            count(distinct case when kmp.type_exp = 'ЭКМП' then kmp.sl_id else null end) as ekmp_kol_sl,
            -- Проведена ЭКМП, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'ЭКМП' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as ekmp_defect,
            -- Проведена ЭКМП, из них, применено санкции 
            sum(case when kmp.type_exp = 'ЭКМП' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as ekmp_sank
        from dma.kmp_result_exp as kmp
        group by kmp.sl_id
    ) as kmp on kmp.sl_id = zs.sl_id
    where 1 = 1
        and zs.region_cd in (99, 999)
        and zs.period_cd = {{params.period_cd}}
    group by 
        zs.region_cd,
        zs.period_cd,
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd)
    union all
    select
        zs.region_cd as region_cd,
        zs.period_cd as "period",  
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd) as mcod,
        'Оказание МП на территории страхования ЗЛ (свои)' as name_indicator,
        15 as order_num, 
        count(case when right('00' || zs.region_cd::text,2) = substring(f02.smo_cd, 1, 2) then zs.sl_id else null end) as kol_sl_opl,
        -- % от общего числа случаев
        case
            when count(zs.sl_id) = 0
            then 0
                else count(case when right('00' || zs.region_cd::text,2) = substring(f02.smo_cd, 1, 2) then zs.sl_id else null end)::numeric(20,2) * 100 / count(zs.sl_id)
        end::numeric(20,2) as proc_sl,
        -- Принято к оплате - Общая стоимость
        sum(case when right('00' || zs.region_cd::text,2) = substring(f02.smo_cd, 1, 2) then coalesce(zs.sum_m, 0) else 0 end) as sum_opl,
        -- % от общей стоимости
        case 
            when sum(coalesce(zs.sum_m, 0)) = 0
            then 0
                else
                    sum(case
                            when right('00' || zs.region_cd::text,2) = substring(f02.smo_cd, 1, 2)
                            then coalesce(zs.sum_m, 0)
                                else 0 end) * 100 / sum(coalesce(zs.sum_m, 0))
        end::numeric(20,2) as proc_st,
        count(distinct case when right('00' || zs.region_cd::text,2) = substring(f02.smo_cd, 1, 2) then zs.master_person_id else null end) as kol_prol,
        -- Количество отобранных случаев
        sum(case when right('00' || zs.region_cd::text,2) = substring(f02.smo_cd, 1, 2) then job.kol_sl_mee else 0 end) as kol_sl_mee,
        sum(case when right('00' || zs.region_cd::text,2) = substring(f02.smo_cd, 1, 2) then job.kol_sl_ekmp else 0 end) as kol_sl_ekmp,
        -- МЭЭ
        -- Проведена МЭЭ, кол-во случаев
        sum(case when right('00' || zs.region_cd::text,2) = substring(f02.smo_cd, 1, 2) then kmp.mee_kol_sl else 0 end) as mee_kol_sl,
        -- Проведена МЭЭ, из них, с установленным дефектом
        sum(case when right('00' || zs.region_cd::text,2) = substring(f02.smo_cd, 1, 2) then kmp.mee_defect else 0 end) as mee_defect,
        -- Проведена МЭЭ, стоимость
        sum(case when right('00' || zs.region_cd::text,2) = substring(f02.smo_cd, 1, 2) and kmp.mee_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as mee_st,
        -- Проведена МЭЭ, из них, применено санкции 
        sum(case when right('00' || zs.region_cd::text,2) = substring(f02.smo_cd, 1, 2) then coalesce(kmp.mee_sank,0) else 0 end) as mee_sank,
        -- Проведена МЭЭ, Доля случаев с нарушениями МЭЭ относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case 
                             when right('00' || zs.region_cd::text,2) = substring(f02.smo_cd, 1, 2)
                             then kmp.mee_defect
                                 else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as mee_dol,
        -- ЭКМП
        -- Проведена ЭКМП, кол-во случаев
        sum(case when right('00' || zs.region_cd::text,2) = substring(f02.smo_cd, 1, 2) then kmp.ekmp_kol_sl else 0 end) as ekmp_kol_sl,
        -- Проведена ЭКМП, из них, с установленным дефектом
        sum(case when right('00' || zs.region_cd::text,2) = substring(f02.smo_cd, 1, 2) then kmp.ekmp_defect else 0 end) as ekmp_defect,
        -- Проведена ЭКМП, стоимость
        sum(case when right('00' || zs.region_cd::text,2) = substring(f02.smo_cd, 1, 2) and kmp.ekmp_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as ekmp_st,
        -- Проведена ЭКМП, из них, применено санкции 
        sum(case when right('00' || zs.region_cd::text,2) = substring(f02.smo_cd, 1, 2) then coalesce(kmp.ekmp_sank,0) else 0 end) as ekmp_sank,
        -- Проведена ЭКМП, Доля случаев с нарушениями ЭКМП относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case when right('00' || zs.region_cd::text,2) = substring(f02.smo_cd, 1, 2) then kmp.ekmp_defect else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as ekmp_dol
    from kmp.dm_sl_f as zs  -- случаи МП
    left join dds.nsi_f002 as f02 on f02.id = zs.smo_id
    -- Отобранные случаи
    left join 
    (
        select
            job.sl_id,
            count(distinct case when job.ctrl_tip = 'МЭЭ' then job.sl_id else null end) as kol_sl_mee,
            count(distinct case when job.ctrl_tip = 'ЭКМП' then job.sl_id else null end) as kol_sl_ekmp
        from dma.kmp_result_job as job
        group by job.sl_id
    ) as job on job.sl_id = zs.sl_id
    -- Экспертизы
    left join 
    (
        select
            kmp.sl_id,
            -- МЭЭ
            -- Проведена МЭЭ, кол-во случаев
            count(distinct case when kmp.type_exp = 'МЭЭ' then kmp.sl_id else null end) as mee_kol_sl,
            -- Проведена МЭЭ, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'МЭЭ' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as mee_defect,
            -- Проведена МЭЭ, из них, применено санкции 
            sum(case when kmp.type_exp = 'МЭЭ' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as mee_sank,
            -- ЭКМП
            -- Проведена ЭКМП, кол-во случаев
            count(distinct case when kmp.type_exp = 'ЭКМП' then kmp.sl_id else null end) as ekmp_kol_sl,
            -- Проведена ЭКМП, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'ЭКМП' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as ekmp_defect,
            -- Проведена ЭКМП, из них, применено санкции 
            sum(case when kmp.type_exp = 'ЭКМП' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as ekmp_sank
        from dma.kmp_result_exp as kmp
        group by kmp.sl_id
    ) as kmp on kmp.sl_id = zs.sl_id
    where 1 = 1
        and zs.period_cd = {{params.period_cd}}
        and zs.region_cd = {{params.region_cd}}
    group by 
        zs.region_cd,
        zs.period_cd,
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd)
    union all
    select
        zs.region_cd as region_cd,
        zs.period_cd as "period",  
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd) as mcod,
        'Оказание МП за пределами территории страхования ЗЛ (иногородние)' as name_indicator,
        16 as order_num, 
        count(case when right('00' || zs.region_cd::text,2) != substring(f02.smo_cd, 1, 2) then zs.sl_id else null end) as kol_sl_opl,
        -- % от общего числа случаев
        case
            when count(zs.sl_id) = 0
            then 0
                else count(case when right('00' || zs.region_cd::text,2) != substring(f02.smo_cd, 1, 2) then zs.sl_id else null end)::numeric(20,2) * 100 / count(zs.sl_id)
        end::numeric(20,2) as proc_sl,
        -- Принято к оплате - Общая стоимость
        sum(case when right('00' || zs.region_cd::text,2) != substring(f02.smo_cd, 1, 2) then coalesce(zs.sum_m, 0) else 0 end) as sum_opl,
        -- % от общей стоимости
        case 
            when sum(coalesce(zs.sum_m, 0)) = 0
            then 0
                else
                    sum(case
                            when right('00' || zs.region_cd::text,2) != substring(f02.smo_cd, 1, 2)
                            then coalesce(zs.sum_m, 0)
                                else 0 end) * 100 / sum(coalesce(zs.sum_m, 0))
        end::numeric(20,2) as proc_st,
        count(distinct case when right('00' || zs.region_cd::text,2) != substring(f02.smo_cd, 1, 2) then zs.master_person_id else null end) as kol_prol,
        -- Количество отобранных случаев
        sum(case when right('00' || zs.region_cd::text,2) != substring(f02.smo_cd, 1, 2) then job.kol_sl_mee else 0 end) as kol_sl_mee,
        sum(case when right('00' || zs.region_cd::text,2) != substring(f02.smo_cd, 1, 2) then job.kol_sl_ekmp else 0 end) as kol_sl_ekmp,
        -- МЭЭ
        -- Проведена МЭЭ, кол-во случаев
        sum(case when right('00' || zs.region_cd::text,2) != substring(f02.smo_cd, 1, 2) then kmp.mee_kol_sl else 0 end) as mee_kol_sl,
        -- Проведена МЭЭ, из них, с установленным дефектом
        sum(case when right('00' || zs.region_cd::text,2) != substring(f02.smo_cd, 1, 2) then kmp.mee_defect else 0 end) as mee_defect,
        -- Проведена МЭЭ, стоимость
        sum(case when right('00' || zs.region_cd::text,2) != substring(f02.smo_cd, 1, 2) and kmp.mee_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as mee_st,
        -- Проведена МЭЭ, из них, применено санкции 
        sum(case when right('00' || zs.region_cd::text,2) != substring(f02.smo_cd, 1, 2) then coalesce(kmp.mee_sank,0) else 0 end) as mee_sank,
        -- Проведена МЭЭ, Доля случаев с нарушениями МЭЭ относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case 
                             when right('00' || zs.region_cd::text,2) != substring(f02.smo_cd, 1, 2)
                             then kmp.mee_defect
                                 else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as mee_dol,
        -- ЭКМП
        -- Проведена ЭКМП, кол-во случаев
        sum(case when right('00' || zs.region_cd::text,2) != substring(f02.smo_cd, 1, 2) then kmp.ekmp_kol_sl else 0 end) as ekmp_kol_sl,
        -- Проведена ЭКМП, из них, с установленным дефектом
        sum(case when right('00' || zs.region_cd::text,2) != substring(f02.smo_cd, 1, 2) then kmp.ekmp_defect else 0 end) as ekmp_defect,
        -- Проведена ЭКМП, стоимость
        sum(case when right('00' || zs.region_cd::text,2) != substring(f02.smo_cd, 1, 2) and kmp.ekmp_kol_sl > 0 then coalesce(zs.sum_m, 0) else 0 end) as ekmp_st,
        -- Проведена ЭКМП, из них, применено санкции 
        sum(case when right('00' || zs.region_cd::text,2) != substring(f02.smo_cd, 1, 2) then coalesce(kmp.ekmp_sank,0) else 0 end) as ekmp_sank,
        -- Проведена ЭКМП, Доля случаев с нарушениями ЭКМП относительно всех проверенных случаев МП в данной МО
        case 
            when count(kmp.sl_id) = 0
            then 0 
                else sum(case when right('00' || zs.region_cd::text,2) != substring(f02.smo_cd, 1, 2) then kmp.ekmp_defect else 0 end)::numeric(20,2) / count(kmp.sl_id)
        end::numeric(20,2) as ekmp_dol
    from kmp.dm_sl_f as zs  -- случаи МП
    left join dds.nsi_f002 as f02 on f02.id = zs.smo_id
    -- Отобранные случаи
    left join 
    (
        select
            job.sl_id,
            count(distinct case when job.ctrl_tip = 'МЭЭ' then job.sl_id else null end) as kol_sl_mee,
            count(distinct case when job.ctrl_tip = 'ЭКМП' then job.sl_id else null end) as kol_sl_ekmp
        from dma.kmp_result_job as job
        group by job.sl_id
    ) as job on job.sl_id = zs.sl_id
    -- Экспертизы
    left join 
    (
        select
            kmp.sl_id,
            -- МЭЭ
            -- Проведена МЭЭ, кол-во случаев
            count(distinct case when kmp.type_exp = 'МЭЭ' then kmp.sl_id else null end) as mee_kol_sl,
            -- Проведена МЭЭ, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'МЭЭ' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as mee_defect,
            -- Проведена МЭЭ, из них, применено санкции 
            sum(case when kmp.type_exp = 'МЭЭ' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as mee_sank,
            -- ЭКМП
            -- Проведена ЭКМП, кол-во случаев
            count(distinct case when kmp.type_exp = 'ЭКМП' then kmp.sl_id else null end) as ekmp_kol_sl,
            -- Проведена ЭКМП, из них, с установленным дефектом
            count(distinct case when kmp.type_exp = 'ЭКМП' and kmp.s_osn is not null and kmp.s_osn <> '' then kmp.sl_id else null end) as ekmp_defect,
            -- Проведена ЭКМП, из них, применено санкции 
            sum(case when kmp.type_exp = 'ЭКМП' then (coalesce(kmp.s_sum_exp, 0) + coalesce(kmp.sum_fine_exp, 0)) else 0 end) as ekmp_sank
        from dma.kmp_result_exp as kmp
        group by kmp.sl_id
    ) as kmp on kmp.sl_id = zs.sl_id
    where 1 = 1
        and zs.period_cd = {{params.period_cd}}
        and zs.region_cd = {{params.region_cd}}
    group by 
        zs.region_cd,
        zs.period_cd,
        coalesce(zs.mo_cd, zs.nsi_f032_mo_cd)
) as s
join dds.nsi_mo as m on m.mo_cd = s.mcod and s.mcod != ''
where 1 = 1
    and s.region_cd = {{params.region_cd}}
    and s."period" = {{params.period_cd}};
