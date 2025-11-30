/*
   Выборка параметров для запуска дага kmp (Загрузка дельты)
   Версия: 1
   Дата: 20.12.2023
   Автор: Каменев Д.В.
   Описание: Выбираем максимальные job_id по которым нет данных в результирующей таблице dma.kmp_result_job
*/
with slice as
(
    select
        k.rule_code,
        k.period_cd,
        k.region_cd,
        k.job_id
    from 
    (                     
        select 
            rules.rule_code,
            periods.period_cd,
            regions.region_cd,
            max(jobs.job_id) as job_id
        from kmp.kmp_jobs as jobs
        inner join kmp.kmp_job_rules as rules on (jobs.job_id = rules.job_id)
        inner join kmp.kmp_job_periods as periods on (jobs.job_id = periods.job_id)
        inner join kmp.kmp_job_regions as regions on (jobs.job_id = regions.job_id)
        group by 
            rules.rule_code,
            periods.period_cd,
            regions.region_cd
    ) k
    where not exists 
    (
        select 1 
        from dma.kmp_result_job as j
        where j.region_cd = k.region_cd
            and j.period_cd = k.period_cd
            and j.rule_code = k.rule_code
    )
),
kmp as
(
    select
        sl.rule_code,
        sl.period_cd,
        sl.region_cd
    from slice as sl
    inner join kmp.kmp_jobs as jobs on sl.job_id = jobs.job_id
    inner join kmp.kmp_result_cases_dds as cases on 
    (
        jobs.result_id = cases.result_id
            and sl.rule_code = cases.rule_code
            and sl.period_cd = cases.period_cd
            and sl.region_cd = cases.region_cd::integer
    )
    group by
        sl.rule_code,
        sl.period_cd,
        sl.region_cd
),
kmp_2 as
(
    select
        k.region_cd,
        k.period_cd,
        array_to_string
        (
            ARRAY
            (
                select ''''||k2.rule_code||'''' 
                from kmp as k2 
                where k2.region_cd = k.region_cd 
                    and k2.period_cd = k.period_cd
            ), ','
        ) as rules
    from kmp as k
    group by
        k.region_cd,
        k.period_cd
)
select
    mp.region_cd,
    mp.period_cd,
    '(' || mp.rules || ')' as rules
from kmp_2 as mp;