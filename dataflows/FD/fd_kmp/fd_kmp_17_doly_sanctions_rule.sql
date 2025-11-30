/*
   Витрина: Проект показателей для информационной панели "КЭМ"
   вкладка Достижение показателей
   Версия: 1
   Дата: 29.02.2024
   Автор: Каменев Д.В.
   Описание: Вставка данных в результирующую таблицу dma.kmp_doly_sanctions_rule
   Доля примененных санкций относительно стоимости оказанной МП в данной МО (Правила КМП)
   Изменение: 18.03.2024 Каменев Д.В. - Выбираем только МО с наименованием. + корректировка расчета psum, s_sum_exp
*/
insert into dma.kmp_doly_sanctions_rule
(
    region_cd,
    period_int,
    mcod,
    mo_name,
    name_indicator,
    rule_code,
    rule_name,
    sum_fine,
    s_sum_exp,
    psum,
    insert_dttm,
    update_dttm
)
with tb as
(
    select
        sl.region_cd as region_cd,
        sl.period_cd as period_int,
        sl.mo_cd as mcod,
        m.nam_mop as mo_name,
        'Количество отобранных случаев для проведения КЭМ' as name_indicator,
        g.rule_code,
        g.rule_name,
        count(g.id) as sum_fine,
        0 as s_sum_exp,
        0 as psum
    from kmp.dm_sl_f as sl
    left join dma.kmp_result_job as g on g.sl_id = sl.sl_id
    left join dds.nsi_mo as m on m.mo_cd = sl.mo_cd
    where g.rule_code is not null
        and sl.region_cd = {{params.region_cd}}
        and sl.period_cd = {{params.period_cd}}
    group by
        sl.region_cd,
        sl.period_cd,
        sl.mo_cd,
        mo_name,
        rule_name,
        rule_code
    union all
    select
        sl.region_cd as region_cd,
        sl.period_cd as period_int,
        kmp.mcod::text as mcod,
        kmp.mcod_name as mo_name,
        'Доля случаев с установленным дефектом относительно общего кол-ва проверенных случаев в данной МО в отчетном периоде' as name_indicator,
        g.rule_code,
        g.rule_name,
        -- Кол-во экспертиз с нарушениями
        0 as sum_fine,
        count(case when kmp.s_osn <> '' and kmp.s_osn is not null then kmp.sl_b_id else null end) as s_sum_exp, -- Всего записей
        count(kmp.sl_b_id) as psum
    from kmp.dm_sl_f as sl
    left  join dma.kmp_result_job as g on g.sl_id = sl.sl_id
    inner join dma.kmp_result_exp as kmp
    on kmp.sl_id = sl.sl_id
        and kmp.region_filter = sl.region_cd
        and sl.mo_cd = kmp.mcod::text
    where g.rule_code is not null
        and sl.region_cd = {{params.region_cd}}
        and sl.period_cd = {{params.period_cd}}
    group by
        sl.region_cd,
        sl.period_cd,
        kmp.mcod,
        mo_name,
        rule_code,
        rule_name
)
select
    region_cd,
    period_int,
    mcod,
    mo_name,
    name_indicator,
    rule_code,
    rule_name,
    sum_fine,
    s_sum_exp,
    psum,
    now() as insert_dttm,
    now() as update_dttm
from tb
where mo_name is not null;