/*
   Заполнение временных таблиц - Витрина: Проект показателей для информационной панели "КЭМ"
   вкладка Достижение показателей
   Версия: 2
   Дата: 06.12.2023
   Автор: Каменев Д.В.
   Описание: Выбираем максимальный job_id по входящим параметрам
*/
create table dma_calc.slice_{{params.temp_suffix}} (
    rule_code varchar(10) null,
    period_cd int4 null,
    region_cd int4 null,
    job_id    int4 null
)
distributed by (job_id);

insert into dma_calc.slice_{{params.temp_suffix}} (
    rule_code,
    period_cd,
    region_cd,
    job_id
)
select 
    rules.rule_code,
    periods.period_cd,
    regions.region_cd,
    max(jobs.job_id) as job_id
from kmp.kmp_jobs as jobs
inner join kmp.kmp_job_rules as rules on (jobs.job_id = rules.job_id)
inner join kmp.kmp_job_periods as periods on (jobs.job_id = periods.job_id)
inner join kmp.kmp_job_regions as regions on (jobs.job_id = regions.job_id)
where regions.region_cd = {{params.region_cd}}
    and periods.period_cd = {{params.period_cd}}
    and rules.rule_code in {{params.rules}}
group by
    rules.rule_code,
    periods.period_cd,
    regions.region_cd;