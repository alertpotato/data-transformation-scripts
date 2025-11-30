/*
   Витрина: Проект показателей для информационной панели "КЭМ"
   вкладка Достижение показателей
   Версия: 1
   Дата: 29.02.2024
   Автор: Каменев Д.В.
   Описание: Вставка данных в результирующую таблицу dma.kmp_doly_sanctions_group_cd
   Доля примененных санкций относительно стоимости оказанной МП в данной МО (Группы нарушений)
   Изменение: 18.03.2024 Каменев Д.В. - Выбираем только МО с наименованием. Корректировка вывода s_sum_exp.
*/
insert into dma.kmp_doly_sanctions_group_cd
(
    region_cd,
    period_int,
    mcod,
    mo_name,
    name_indicator,
    group_cd,
    group_name,
    sum_fine,
    s_sum_exp,
    psum,
    insert_dttm,
    update_dttm
)
with tb as
(
    select
        rec.region_cd,
        rec.period_int,
        rec.mcod,
        rec.mo_name,
        rec.name_indicator,
        rec.group_cd,
        rec.group_name,
        rec.sum_fine,
        rec.s_sum_exp,
        sum(rec.psum) over(partition by rec.region_cd, rec.period_int, rec.mcod, rec.name_indicator) as psum
    from
    (
        select
            kmp.region_filter as region_cd,
            sl.period_cd      as period_int,
            kmp.mcod          as mcod,
            kmp.mcod_name     as mo_name,
            g.osn             as group_cd,
            g.group_violation as group_name,
            'Доля примененных санкций относительно стоимости оказанной МП в данной МО в отчетном периоде' as name_indicator, 
            sum(coalesce(case when (kmp.s_osn <> '' and kmp.s_osn is not null) then kmp.sum_fine_exp else 0 end, 0)) as sum_fine, -- Сумма штрафов 
            sum(coalesce(case when (kmp.s_osn <> '' and kmp.s_osn is not null) then kmp.s_sum_exp else 0 end, 0)) as s_sum_exp,   -- Сумма удержаний 
            sum(coalesce(sl.sum_m, 0)) as psum              -- Сумма медпомощи
        from kmp.dm_sl_f as sl 
        left join dma.kmp_result_exp as kmp on kmp.sl_id = sl.sl_id
        left join dds.nsi_int_f014_group as g on kmp.s_osn = g.osn  -- Код основания нарушения
        where kmp."period" <> '101'
            and kmp.region_filter not in (99, 999)
        group by
            kmp.region_filter,
            sl.period_cd,
            kmp.mcod,
            kmp.mcod_name,
            g.osn,
            g.group_violation 
        union all
        select
            kmp.region_filter as region_cd,
            sl.period_cd      as period_int,
            kmp.mcod          as mcod,
            kmp.mcod_name     as mo_name,
            g.osn             as group_cd,
            g.group_violation as group_name,
            'Количество случаев МП с установленным дефектом' as name_indicator, 
            count(case when kmp.s_osn <> '' and kmp.s_osn is not null and kmp.sum_fine_exp is not null then kmp.sl_b_id else null end) as sum_fine, -- кол-во нарушений
            count(kmp.sl_b_id) as s_sum_exp, -- кол-во всех записей
            0 as psum
        from kmp.dm_sl_f as sl
        left join dma.kmp_result_exp as kmp on kmp.sl_id = sl.sl_id
        left join dds.nsi_int_f014_group as g on kmp.s_osn = g.osn
        where kmp."period" <> '101'
            and kmp.region_filter not in (99, 999)
        group by
            kmp.region_filter,
            sl.period_cd,
            kmp.mcod,
            kmp.mcod_name,
            g.osn,
            g.group_violation 
        union all
        select
            kmp.region_filter as region_cd,
            sl.period_cd      as period_int,
            kmp.mcod          as mcod,
            kmp.mcod_name     as mo_name,
            g.osn             as group_cd,
            g.group_violation as group_name,
            'Сумма примененных санкции' as name_indicator,
            sum(coalesce(case when kmp.s_osn <> '' and kmp.s_osn is not null then kmp.sum_fine_exp else 0 end, 0)) as sum_fine, -- Сумма штрафов
            sum(coalesce(kmp.s_sum_exp, 0))    as s_sum_exp, -- Сумма удержаний
            0 as psum
        from kmp.dm_sl_f as sl
        left join dma.kmp_result_exp as kmp on kmp.sl_id = sl.sl_id
        left join dds.nsi_int_f014_group as g on kmp.s_osn = g.osn
        where kmp."period" <> '101'
            and kmp.region_filter not in (99, 999)
        group by
            kmp.region_filter,
            sl.period_cd,
            kmp.mcod,
            kmp.mcod_name,
            g.osn,
            g.group_violation
        union all
        select
            kmp.region_filter as region_cd,
            sl.period_cd      as period_int,
            kmp.mcod          as mcod,
            kmp.mcod_name     as mo_name,
            g.osn             as group_cd,
            g.group_violation as group_name,
            'Доля случаев с выявленными нарушениями МЭЭ относительно всех проверенных случаев МП в данной МО' as name_indicator,
            count(case when kmp.s_osn is not null then kmp.sl_b_id else null end) as sum_fine, -- Кол-во экспертиз с нарушениями МЭЭ
            count(kmp.sl_b_id) as s_sum_exp, -- Всего кол-во экспертиз
            0 as psum -- Ничего не считаем
        from kmp.dm_sl_f as sl
        left join dma.kmp_result_exp as kmp on kmp.sl_id = sl.sl_id
        left join dds.nsi_int_f014_group as g on kmp.s_osn = g.osn
        where kmp."period" <> '101'
            and kmp.type_exp = 'МЭЭ'
            and kmp.region_filter not in (99, 999)
        group by
            kmp.region_filter,
            sl.period_cd,
            kmp.mcod,
            kmp.mcod_name,
            g.osn,
            g.group_violation
        union all
        select
            kmp.region_filter as region_cd,
            sl.period_cd      as period_int,
            kmp.mcod          as mcod,
            kmp.mcod_name     as mo_name,
            g.osn             as group_cd,
            g.group_violation as group_name,
            'Доля случаев с выявленными нарушениями ЭКМП относительно всех проверенных случаев МП в данной МО' as name_indicator,
            count(case when kmp.s_osn is not null then kmp.sl_b_id else null end) as sum_fine, -- Кол-во экспертиз с нарушениями ЭКМП
            count(kmp.sl_b_id) as s_sum_exp, -- Всего кол-во экспертиз
            0 as psum  -- Ничего не считаем
        from kmp.dm_sl_f as sl
        left join dma.kmp_result_exp as kmp on kmp.sl_id = sl.sl_id
        left join dds.nsi_int_f014_group as g on kmp.s_osn = g.osn
        where kmp."period" <> '101'
            and kmp.type_exp = 'ЭКМП'
            and kmp.region_filter not in (99, 999)
        group by
            kmp.region_filter,
            sl.period_cd,
            kmp.mcod,
            kmp.mcod_name,
            g.osn,
            g.group_violation
        union all
        select
            kmp.region_filter as region_cd,
            sl.period_cd      as period_int,
            kmp.mcod          as mcod,
            kmp.mcod_name     as mo_name,
            g.osn             as group_cd,
            g.group_violation as group_name,
            'Доля примененных санкций относительно стоимости оказанной МП в данной МО в отчетном периоде' as name_indicator,
            sum(coalesce(case when (kmp.s_osn <> '' and kmp.s_osn is not null) then kmp.sum_fine_exp else 0 end, 0)) as sum_fine,  -- Сумма штрафов 
            sum(coalesce(case when (kmp.s_osn <> '' and kmp.s_osn is not null) then kmp.s_sum_exp else 0 end, 0)) as s_sum_exp, -- Сумма удержаний 
            sum(coalesce(sl.sum_m, 0)) as psum       -- Сумма медпомощи
        from kmp.dm_sl_f as sl
        left join dma.kmp_result_exp as kmp on kmp.sl_id = sl.sl_id
        left join dds.nsi_int_f014_group as g on kmp.s_osn = rtrim(g.osn, '.') -- Код основания нарушения
        where kmp."period" <> '101'
            and kmp.region_filter in (99, 999)
        group by
            kmp.region_filter,
            sl.period_cd,
            kmp.mcod,
            kmp.mcod_name,
            g.osn,
            g.group_violation
        union all
        select
            kmp.region_filter as region_cd,
            sl.period_cd      as period_int,
            kmp.mcod          as mcod,
            kmp.mcod_name     as mo_name,
            g.osn             as group_cd,
            g.group_violation as group_name,
            'Количество случаев МП с установленным дефектом' as name_indicator,
            count(case when kmp.s_osn <> '' and kmp.s_osn is not null and kmp.sum_fine_exp is not null then kmp.sl_b_id else null end) as sum_fine, -- Кол-во экспертиз с нарушениями
            count(kmp.sl_b_id) as s_sum_exp, -- Всего записей
            0 as psum
        from kmp.dm_sl_f as sl
        left join dma.kmp_result_exp as kmp on kmp.sl_id = sl.sl_id
        left join dds.nsi_int_f014_group as g on kmp.s_osn = rtrim(g.osn, '.')
        where kmp."period" <> '101'
            and kmp.region_filter in (99, 999)
        group by
            kmp.region_filter,
            sl.period_cd,
            kmp.mcod,
            kmp.mcod_name,
            g.osn,
            g.group_violation
        union all
        select
            kmp.region_filter as region_cd,
            sl.period_cd      as period_int,
            kmp.mcod          as mcod,
            kmp.mcod_name     as mo_name,
            g.osn             as group_cd,
            g.group_violation as group_name,
            'Сумма примененных санкции' as name_indicator,
            sum(coalesce(case when kmp.s_osn <> '' and kmp.s_osn is not null then kmp.sum_fine_exp else 0 end, 0)) as sum_fine, -- Сумма штрафов 
            sum(coalesce(kmp.s_sum_exp, 0))    as s_sum_exp, -- Сумма удержаний
            0 as psum 
        from kmp.dm_sl_f as sl
        left join dma.kmp_result_exp as kmp on kmp.sl_id = sl.sl_id
        left join dds.nsi_int_f014_group as g on kmp.s_osn = rtrim(g.osn, '.')
        where kmp."period" <> '101'
            and kmp.region_filter in (99, 999)
        group by
            kmp.region_filter,
            sl.period_cd,
            kmp.mcod,
            kmp.mcod_name,
            g.osn,
            g.group_violation
        union all
        select
            kmp.region_filter as region_cd,
            sl.period_cd      as period_int,
            kmp.mcod          as mcod,
            kmp.mcod_name     as mo_name,
            g.osn             as group_cd,
            g.group_violation as group_name,
            'Доля случаев с выявленными нарушениями МЭЭ относительно всех проверенных случаев МП в данной МО' as name_indicator,
            count(case when kmp.s_osn is not null then kmp.sl_b_id else null end) as sum_fine, -- Кол-во экспертиз с нарушениями МЭЭ
            count(kmp.sl_b_id) as s_sum_exp, -- Всего кол-во экспертиз
            0 as psum  -- Ничего не считаем
        from kmp.dm_sl_f as sl
        left join dma.kmp_result_exp as kmp on kmp.sl_id = sl.sl_id
        left join dds.nsi_int_f014_group as g on kmp.s_osn = rtrim(g.osn, '.')
        where kmp."period" <> '101'
            and kmp.type_exp = 'МЭЭ'
            and kmp.region_filter in (99, 999)
        group by
            kmp.region_filter,
            sl.period_cd,
            kmp.mcod,
            kmp.mcod_name,
            g.osn,
            g.group_violation
        union all
        select
            kmp.region_filter as region_cd,
            sl.period_cd      as period_int,
            kmp.mcod          as mcod,
            kmp.mcod_name     as mo_name,
            g.osn             as group_cd,
            g.group_violation as group_name,
            'Доля случаев с выявленными нарушениями ЭКМП относительно всех проверенных случаев МП в данной МО' as name_indicator,
            count(case when kmp.s_osn is not null then kmp.sl_b_id else null end) as sum_fine, -- Кол-во экспертиз с нарушениями ЭКМП
            count(kmp.sl_b_id) as s_sum_exp, -- Всего кол-во экспертиз 
            0 as psum  -- Ничего не считаем
        from kmp.dm_sl_f as sl
        left join dma.kmp_result_exp as kmp on kmp.sl_id = sl.sl_id
        left join dds.nsi_int_f014_group as g on kmp.s_osn = rtrim(g.osn, '.')
        where kmp."period" <> '101'
            and kmp.type_exp = 'ЭКМП'
            and kmp.region_filter in (99, 999)
        group by
            kmp.region_filter,
            sl.period_cd,
            kmp.mcod,
            kmp.mcod_name,
            g.osn,
            g.group_violation
    ) rec
)
select
    region_cd,
    period_int,
    mcod,
    mo_name, 
    name_indicator,
    group_cd,
    group_name,
    sum_fine,
    s_sum_exp,
    psum,
    now() as insert_dttm,
    now() as update_dttm
from tb
where 1 = 1
    and region_cd = {{params.region_cd}}
    and period_int = {{params.period_cd}}
    and (sum_fine > 0 or s_sum_exp > 0)
    and mo_name is not null
    and group_cd is not null;