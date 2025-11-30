/*
   Заполнение временных таблиц - Витрина: Проект показателей для информационной панели "КЭМ"
   вкладка Достижение показателей
   Версия: 2
   Дата: 06.12.2023
   Автор: Каменев Д.В.
   Описание: По job_id и входящим параметрам выбираем случаи из kmp.kmp_result_cases_dds
*/
create table dma_calc.s_{{params.temp_suffix}} (
    rule_code varchar(10) null,
    period_cd int4 null,
    region_cd int4 null,
    job_id    int4 null,
    sl_id     int4 null,
    rslt_id   int4 null
)
distributed by (job_id);


insert into dma_calc.s_{{params.temp_suffix}} (
    rule_code,
    period_cd,
    region_cd,
    job_id,
    sl_id,
    rslt_id
)
with res as
(
    select
        slice.rule_code,
        slice.period_cd,
        slice.region_cd,
        slice.job_id,
        jobs.result_id,
        cases.sl_id,
        cases.rslt_id
    from dma_calc.slice_{{params.temp_suffix}} as slice
    inner join kmp.kmp_jobs as jobs on (slice.job_id = jobs.job_id)
    inner join kmp.kmp_result_cases_dds as cases on (jobs.result_id = cases.result_id
        and slice.rule_code = cases.rule_code
        and slice.period_cd = cases.period_cd
        and slice.region_cd = cases.region_cd::integer)
    where slice.region_cd = {{params.region_cd}}
        and slice.period_cd = {{params.period_cd}}
        and slice.rule_code in {{params.rules}}
)
select distinct 
    c.rule_code,
    c.period_cd,
    c.region_cd,
    c.job_id,
    c.sl_id,
    c.rslt_id
from (
        select
            r.rule_code,
            r.period_cd,
            r.region_cd,
            r.job_id,
            r.result_id,
            r.sl_id,
            r.rslt_id
        from res r
        union all
        select 
            a.rule_code,
            a.period_cd,
            b.region_cd,
            b.job_id,
            a.result_id,
            a.related_sl_id,
            b.rslt_id
        from kmp.kmp_result_cases_related as a
        join res as b on (a.sl_id = b.sl_id
            and a.result_id = b.result_id
            and a.rule_code = b.rule_code)
    ) c;

