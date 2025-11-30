/*
   Заполнение таблицы dma.kmp_dashbord_gl_founder - Витрина: Проект показателей для информационной панели "КЭМ"
   Задача: KMP-2157
   Витрина: Проект показателей для информационной панели "КЭМ"
   Вкладка Достижение показателей 
   Версия: 4
   Дата: 11.12.2023
   Автор: Царапкин О.В.
*/

-- Только для первичного заполнения
-- truncate table dma.kmp_dashbord_gl_founder;

insert into dma.kmp_dashbord_gl_founder (
    period_cd,
    year_cd,
    month_cd,
    region_cd,
    founder_name,
    founder_cd,
    kol_prov_all,
    cum_kol_prov_al,
    kol_prov_mee_all,
    cum_kol_prov_mee_all,
    kol_prov_ekmp_all,
    cum_kol_prov_ekmp_all,
    proc_kol_prov_mee_ks,
    proc_kol_prov_mee_ds,
    proc_kol_prov_mee_app,
    proc_kol_prov_mee_smp,
    proc_kol_prov_ekmp_ks,
    proc_kol_prov_ekmp_ds,
    proc_kol_prov_ekmp_app,
    proc_kol_prov_ekmp_smp,
    insert_dttm,
    update_dttm,
    datasource
)
with tp as (
select
    zs.period_cd,
    substring(zs.period_cd::text, 1, 4) as year_cd,
    substring(zs.period_cd::text, 5, 2) as month_cd,
    zs.region_cd,
    coalesce(nmv.b_id, f7.b_id::text) founder_cd,
    coalesce(nmv.name_cmc, f7.name) founder_name,
    coalesce(max(nf.vedpri_id), -1) vedpri_id,
    --Количество принятых к оплате случаев 
    count(distinct 
        case
            when sl.id is not null then sl.id 
        end
    )::numeric as kol_p_sl_all,
    count(distinct
        case
            when zs.usl_ok_id = 1 and sl.id is not null then sl.id 
        end 
    )::numeric as kol_p_sl_ks,
    count(distinct
        case
            when zs.usl_ok_id = 2 and sl.id is not null then sl.id 
        end 
    )::numeric as kol_p_sl_ds,
    count(distinct
        case
            when zs.usl_ok_id = 3 and sl.id is not null then sl.id 
        end 
    )::numeric as kol_p_sl_app,
    count(distinct
        case
            when zs.usl_ok_id = 4 and sl.id is not null then sl.id 
        end 
    )::numeric as kol_p_sl_smp
from dds.sl as sl
join dds.z_sl as zs on sl.z_sl_id = zs.id
    and sl.master_person_id = zs.master_person_id
    and sl.period_cd = zs.period_cd
    and sl.region_cd = zs.region_cd
left join dds.nsi_f003 nf on nf.id = zs.lpu_id
left join dds.nsi_f007 f7 on nf.vedpri_id = f7.id
left join dds.nsi_monitoring_vedom nmv on nmv.foms_vedpri_id = f7.id
where 
    zs.oplata_cd in (1)
    and zs.region_cd = {{params.region_cd}}
    and zs.period_cd = {{params.period_cd}}
group by
    zs.period_cd,
    zs.region_cd,
    founder_cd,
    founder_name),
tb_pr as(
select
    period_cd,
    year_cd,
    month_cd,
    region_cd,
    founder_cd,
    founder_name,
    vedpri_id,
    kol_p_sl_all,
    sum(kol_p_sl_all) over (
        partition by year_cd,
        region_cd,
        founder_cd
        order by
            month_cd ) as cum_kol_p_sl_all,
    kol_p_sl_ks,
    sum(kol_p_sl_ks) over (
        partition by year_cd,
        region_cd,
        founder_cd
        order by
            month_cd ) as cum_kol_p_sl_ks,
    kol_p_sl_ds,
    sum(kol_p_sl_ds) over (
        partition by year_cd,
        region_cd,
        founder_cd
        order by
            month_cd ) as cum_kol_p_sl_ds,
    kol_p_sl_app,
    sum(kol_p_sl_app) over (
        partition by year_cd,
        region_cd,
        founder_cd
        order by
            month_cd ) as cum_kol_p_sl_app,
    kol_p_sl_smp,
    sum(kol_p_sl_smp) over (
        partition by year_cd,
        region_cd,
        founder_cd
        order by
            month_cd ) as cum_kol_p_sl_smp
from tp ),
tb as (
select
    zs.period_cd,
    substring(zs.period_cd::text, 1, 4) as year_cd,
    substring(zs.period_cd::text, 5, 2) as month_cd,
    zs.region_cd as region_cd,
    kre.founder_name as founder_name,
    kre.founder_cd as founder_cd,
    --Количество проведенных экспертиз
    count(kre.sl_id) as kol_prov_all,
    --Количество проведенных МЭЭ
    sum(
        case
            when kre.type_exp = 'МЭЭ' then 1
            else 0 
        end 
    )::numeric as kol_prov_mee_all,
    sum(
        case
            when zs.usl_ok_id = 1 and kre.type_exp = 'МЭЭ' then 1
            else 0 
        end 
    )::numeric as kol_prov_mee_ks,
    sum(
        case
            when zs.usl_ok_id = 2 and kre.type_exp = 'МЭЭ' then 1
            else 0 
        end 
    )::numeric as kol_prov_mee_ds,
    sum(
        case
            when zs.usl_ok_id = 3 and kre.type_exp = 'МЭЭ' then 1
            else 0 
        end 
    )::numeric as kol_prov_mee_app,
    sum(
        case
            when zs.usl_ok_id = 4 and kre.type_exp = 'МЭЭ' then 1
            else 0 
        end 
    )::numeric as kol_prov_mee_smp,
    --Количество проведенных ЭКМП
    sum(
        case
            when kre.type_exp = 'ЭКМП' then 1
            else 0 
        end 
    )::numeric as kol_prov_ekmp_all,
    sum(
        case
            when zs.usl_ok_id = 1 and kre.type_exp = 'ЭКМП' then 1
            else 0 
        end 
    )::numeric as kol_prov_ekmp_ks,
    sum(
        case
            when zs.usl_ok_id = 2 and kre.type_exp = 'ЭКМП' then 1
            else 0 
        end 
    )::numeric as kol_prov_ekmp_ds,
    sum(
        case
            when zs.usl_ok_id = 3 and kre.type_exp = 'ЭКМП' then 1
            else 0 
        end
    )::numeric as kol_prov_ekmp_app,
    sum(
        case
            when zs.usl_ok_id = 4 and kre.type_exp = 'ЭКМП' then 1
            else 0 
        end 
    )::numeric as kol_prov_ekmp_smp
from dma.kmp_result_exp kre
inner join dds.sl sl on kre.sl_id = sl.id
inner join dds.z_sl as zs on sl.z_sl_id = zs.id
    and sl.master_person_id = zs.master_person_id
    and sl.period_cd = zs.period_cd
    and sl.region_cd = zs.region_cd
where
    zs.region_cd = {{params.region_cd}}
    and zs.period_cd = {{params.period_cd}}
group by
    zs.period_cd,
    zs.region_cd,
    kre.founder_name,
    kre.founder_cd),
tr as (
select
    period_cd,
    year_cd,
    month_cd,
    region_cd,
    founder_name,
    founder_cd,
    kol_prov_all,
    sum(kol_prov_all) over (
        partition by year_cd,
        region_cd,
        founder_cd
        order by
            month_cd ) as cum_kol_prov_all,
    kol_prov_mee_all,
    sum(kol_prov_mee_all) over (
        partition by year_cd,
        region_cd,
        founder_cd
        order by
            month_cd ) as cum_kol_prov_mee_all,
    kol_prov_mee_ks,
    sum(kol_prov_mee_ks) over (
        partition by year_cd,
        region_cd,
        founder_cd
        order by
            month_cd ) as cum_kol_prov_mee_ks,
    kol_prov_mee_ds,
    sum(kol_prov_mee_ds) over (
        partition by year_cd,
        region_cd,
        founder_cd
        order by
            month_cd ) as cum_kol_prov_mee_ds,
    kol_prov_mee_app,
    sum(kol_prov_mee_app) over (
        partition by year_cd,
        region_cd,
        founder_cd
        order by
            month_cd ) as cum_kol_prov_mee_app,
    kol_prov_mee_smp,
    sum(kol_prov_mee_smp) over (
        partition by year_cd,
        region_cd,
        founder_cd
        order by
            month_cd ) as cum_kol_prov_mee_smp,
    kol_prov_ekmp_all,
    sum(kol_prov_ekmp_all) over (
        partition by year_cd,
        region_cd,
        founder_cd
        order by
            month_cd ) as cum_kol_prov_ekmp_all,
    kol_prov_ekmp_ks,
    sum(kol_prov_ekmp_ks) over (
        partition by year_cd,
        region_cd,
        founder_cd
        order by
            month_cd ) as cum_kol_prov_ekmp_ks,
    kol_prov_ekmp_ds,
    sum(kol_prov_ekmp_ds) over (
        partition by year_cd,
        region_cd,
        founder_cd
        order by
            month_cd ) as cum_kol_prov_ekmp_ds,
    kol_prov_ekmp_app,
    sum(kol_prov_ekmp_app) over (
        partition by year_cd,
        region_cd,
        founder_cd
        order by
            month_cd ) as cum_kol_prov_ekmp_app,
    kol_prov_ekmp_smp,
    sum(kol_prov_ekmp_smp) over (
        partition by year_cd,
        region_cd,
        founder_cd
        order by
            month_cd ) as cum_kol_prov_ekmp_smp
from tb )
select
    tp.period_cd,
    tp.year_cd,
    tp.month_cd,
    tp.region_cd,
    tp.founder_name,
    tp.founder_cd,
    kol_prov_all,
    cum_kol_prov_all,
    kol_prov_mee_all,
    cum_kol_prov_mee_all,
    kol_prov_ekmp_all,
    cum_kol_prov_ekmp_all,
    case
        when cum_kol_p_sl_ks = 0 then 0
        else round(cum_kol_prov_mee_ks::numeric/cum_kol_p_sl_ks::numeric*100,2 )::numeric
    end as proc_kol_prov_mee_ks,
    case
        when cum_kol_p_sl_ds = 0 then 0
        else round(cum_kol_prov_mee_ds::numeric/cum_kol_p_sl_ds::numeric*100,2 )::numeric
    end as proc_kol_prov_mee_ds,
    case
        when cum_kol_p_sl_app = 0 then 0
        else round(cum_kol_prov_mee_app::numeric/cum_kol_p_sl_app::numeric*100,2 )::numeric
    end as proc_kol_prov_mee_app,
    case
        when cum_kol_p_sl_smp = 0 then 0
        else round(cum_kol_prov_mee_smp::numeric/cum_kol_p_sl_smp::numeric*100,2 )::numeric
    end as proc_kol_prov_mee_smp,
    case
        when cum_kol_p_sl_ks = 0 then 0
        else round(cum_kol_prov_ekmp_ks::numeric/cum_kol_p_sl_ks::numeric*100,2 )::numeric
    end as proc_kol_prov_ekmp_ks,
    case
        when cum_kol_p_sl_ds = 0 then 0
        else round(cum_kol_prov_ekmp_ds::numeric/cum_kol_p_sl_ds::numeric*100,2 )::numeric
    end as proc_kol_prov_ekmp_ds,
    case
        when cum_kol_p_sl_app = 0 then 0
        else round(cum_kol_prov_ekmp_app::numeric/cum_kol_p_sl_app::numeric*100,2 )::numeric
    end as proc_kol_prov_ekmp_app,
    case
        when cum_kol_p_sl_smp = 0 then 0
        else round(cum_kol_prov_ekmp_smp::numeric/cum_kol_p_sl_smp::numeric*100,2 )::numeric
    end as proc_kol_prov_ekmp_smp,
    now() as insert_dttm,
    now() as update_dttm,
    'dma.kmp_result_exp' as datasource
from tb_pr tp
left join tr on tr.period_cd = tp.period_cd
    and tr.region_cd = tp.region_cd
    and tr.founder_cd::int = tp.founder_cd::int;



analyze dma.kmp_dashbord_gl_founder;