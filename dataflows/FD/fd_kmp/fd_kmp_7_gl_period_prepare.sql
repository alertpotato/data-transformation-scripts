/*
   Заполнение временных таблиц - Витрина: Проект показателей для информационной панели "КЭМ"
   вкладка Достижение показателей
   Версия: 2
   Дата: 06.12.2023
   Автор: Каменев Д.В.
   Описание: Неизвестные мне манипуляции с данными перед вставкой в dma.kmp_dashbord_gl_period
   			 Добавлено создание таблиц с динамическим наименованием
*/
create table dma_calc.kmp_nums0_tmp_{{params.temp_suffix}} (
    period_cd numeric(6) null,
    region_cd numeric(3) null,
    kol_prov_all int8 null,
    kol_prov_mee_all int4 null,
    kol_prov_mee_ks int4 null,
    kol_prov_mee_ds int4 null,
    kol_prov_mee_app int4 null,
    kol_prov_mee_smp int4 null,
    ssum_prov_mee_all numeric null,
    ssum_prov_mee_ks numeric null,
    ssum_prov_mee_ds numeric null,
    ssum_prov_mee_app numeric null,
    ssum_prov_mee_smp numeric null,
    sum_prov_mee_all numeric null,
    sum_prov_mee_ks numeric null,
    sum_prov_mee_ds numeric null,
    sum_prov_mee_app numeric null,
    sum_prov_mee_smp numeric null,
    kol_prov_ekmp_all int4 null,
    kol_prov_ekmp_ks int4 null,
    kol_prov_ekmp_ds int4 null,
    kol_prov_ekmp_app int4 null,
    kol_prov_ekmp_smp int4 null,
    ssum_prov_ekmp_all numeric null,
    ssum_prov_ekmp_ks numeric null,
    ssum_prov_ekmp_ds numeric null,
    ssum_prov_ekmp_app numeric null,
    ssum_prov_ekmp_smp numeric null,
    sum_prov_ekmp_all numeric null,
    sum_prov_ekmp_ks numeric null,
    sum_prov_ekmp_ds numeric null,
    sum_prov_ekmp_app numeric null,
    sum_prov_ekmp_smp numeric null
)
distributed by (period_cd);

insert into dma_calc.kmp_nums0_tmp_{{params.temp_suffix}} (
    period_cd,
    region_cd,
    kol_prov_all,
    kol_prov_mee_all,
    kol_prov_mee_ks,
    kol_prov_mee_ds,
    kol_prov_mee_app,
    kol_prov_mee_smp,
    ssum_prov_mee_all,
    ssum_prov_mee_ks,
    ssum_prov_mee_ds,
    ssum_prov_mee_app,
    ssum_prov_mee_smp,
    sum_prov_mee_all,
    sum_prov_mee_ks,
    sum_prov_mee_ds,
    sum_prov_mee_app,
    sum_prov_mee_smp,
    kol_prov_ekmp_all,
    kol_prov_ekmp_ks,
    kol_prov_ekmp_ds,
    kol_prov_ekmp_app,
    kol_prov_ekmp_smp,
    ssum_prov_ekmp_all,
    ssum_prov_ekmp_ks,
    ssum_prov_ekmp_ds,
    ssum_prov_ekmp_app,
    ssum_prov_ekmp_smp,
    sum_prov_ekmp_all,
    sum_prov_ekmp_ks,
    sum_prov_ekmp_ds,
    sum_prov_ekmp_app,
    sum_prov_ekmp_smp )
select
    zs.period_cd,
    zs.region_cd,
    --Количество проведенных экспертиз
    count(kre.sl_id) as kol_prov_all,
    --Количество проведенных МЭЭ
    count( distinct 
        case
            when kre.type_exp = 'МЭЭ' then kre.sl_id
        end 
    )::int as kol_prov_mee_all,
    count( distinct 
        case
            when zs.usl_ok_id = 1 and kre.type_exp = 'МЭЭ' then kre.sl_id
        end 
    )::int as kol_prov_mee_ks,
    count( distinct 
        case
            when zs.usl_ok_id = 2 and kre.type_exp = 'МЭЭ' then kre.sl_id
        end 
    )::int as kol_prov_mee_ds,
    count( distinct 
        case
            when zs.usl_ok_id = 3 and kre.type_exp = 'МЭЭ' then kre.sl_id
        end 
    )::int as kol_prov_mee_app,
    count( distinct 
        case
            when zs.usl_ok_id = 4 and kre.type_exp = 'МЭЭ' then kre.sl_id
        end 
    )::int as kol_prov_mee_smp,
    -- Сумма удержаний МЭЭ 17.10.2023
    sum(
        case
            when kre.type_exp = 'МЭЭ' then kre.s_sum_exp
            else 0 
        end 
    )::numeric as ssum_prov_mee_all,
    sum(
        case
            when zs.usl_ok_id = 1 and kre.type_exp = 'МЭЭ' then kre.s_sum_exp
            else 0 
        end 
    )::numeric as ssum_prov_mee_ks,
    sum(
        case
            when zs.usl_ok_id = 2 and kre.type_exp = 'МЭЭ' then kre.s_sum_exp
            else 0 
        end 
    )::numeric as ssum_prov_mee_ds,
    sum(
        case
            when zs.usl_ok_id = 3 and kre.type_exp = 'МЭЭ' then kre.s_sum_exp
            else 0 
        end 
    )::numeric as ssum_prov_mee_app,
    sum(
        case
            when zs.usl_ok_id = 4 and kre.type_exp = 'МЭЭ' then kre.s_sum_exp
            else 0 
        end 
    )::numeric as ssum_prov_mee_smp,
    -- Сумма штрафов МЭЭ 17.10.2023
    sum(
        case
            when kre.type_exp = 'МЭЭ' then kre.sum_fine_exp
            else 0
        end 
    )::numeric as sum_prov_mee_all,
    sum(
        case
            when zs.usl_ok_id = 1 and kre.type_exp = 'МЭЭ' then kre.sum_fine_exp
            else 0 
        end 
    )::numeric as sum_prov_mee_ks,
    sum(
        case
            when zs.usl_ok_id = 2 and kre.type_exp = 'МЭЭ' then kre.sum_fine_exp
            else 0 
        end 
    )::numeric as sum_prov_mee_ds,
    sum(
        case
            when zs.usl_ok_id = 3 and kre.type_exp = 'МЭЭ' then kre.sum_fine_exp
            else 0 
        end 
    )::numeric as sum_prov_mee_app,
    sum(
        case
            when zs.usl_ok_id = 4 and kre.type_exp = 'МЭЭ' then kre.sum_fine_exp
            else 0 
        end 
    )::numeric as sum_prov_mee_smp,
    --Количество проведенных ЭКМП
    count( distinct 
        case
            when kre.type_exp = 'ЭКМП' then kre.sl_id
        end 
    )::int as kol_prov_ekmp_all,
    count( distinct 
        case
            when zs.usl_ok_id = 1 and kre.type_exp = 'ЭКМП' then kre.sl_id
        end 
    )::int as kol_prov_ekmp_ks,
    count( distinct 
        case
            when zs.usl_ok_id = 2 and kre.type_exp = 'ЭКМП' then kre.sl_id
        end 
    )::int as kol_prov_ekmp_ds,
    count( distinct
        case
            when zs.usl_ok_id = 3 and kre.type_exp = 'ЭКМП' then kre.sl_id
        end 
    )::int as kol_prov_ekmp_app,
    count( distinct 
        case
            when zs.usl_ok_id = 4 and kre.type_exp = 'ЭКМП' then kre.sl_id
        end 
    )::int as kol_prov_ekmp_smp,
    -- Сумма удержаний ЭКМП 17.10.2023
    sum(
        case
            when kre.type_exp = 'ЭКМП' then kre.s_sum_exp
            else 0 
        end 
    )::numeric as ssum_prov_ekmp_all,
    sum(
        case
            when zs.usl_ok_id = 1 and kre.type_exp = 'ЭКМП' then kre.s_sum_exp
            else 0 
        end 
    )::numeric as ssum_prov_ekmp_ks,
    sum(
        case
            when zs.usl_ok_id = 2 and kre.type_exp = 'ЭКМП' then kre.s_sum_exp
            else 0 
        end 
    )::numeric as ssum_prov_ekmp_ds,
    sum(
        case
            when zs.usl_ok_id = 3 and kre.type_exp = 'ЭКМП' then kre.s_sum_exp
            else 0 
        end 
    )::numeric as ssum_prov_ekmp_app,
    sum(
        case
            when zs.usl_ok_id = 4 and kre.type_exp = 'ЭКМП' then kre.s_sum_exp
            else 0 
        end 
    )::numeric as ssum_prov_ekmp_smp,
    -- Сумма штрафов ЭКМП   17.10.2023
    sum(
        case
            when kre.type_exp = 'ЭКМП' then kre.sum_fine_exp
            else 0 
        end 
    )::numeric as sum_prov_ekmp_all,
    sum(
        case
            when zs.usl_ok_id = 1 and kre.type_exp = 'ЭКМП' then kre.sum_fine_exp
            else 0 
        end 
    )::numeric as sum_prov_ekmp_ks,
    sum(
        case
            when zs.usl_ok_id = 2 and kre.type_exp = 'ЭКМП' then kre.sum_fine_exp
            else 0 
        end 
    )::numeric as sum_prov_ekmp_ds,
    sum(
        case
            when zs.usl_ok_id = 3 and kre.type_exp = 'ЭКМП' then kre.sum_fine_exp
            else 0 
        end 
    )::numeric as sum_prov_ekmp_app,
    sum(
        case
            when zs.usl_ok_id = 4 and kre.type_exp = 'ЭКМП' then kre.sum_fine_exp
            else 0 
        end 
    )::numeric as sum_prov_ekmp_smp
from dma.kmp_result_exp as kre
inner join dds.sl as sl on (kre.sl_id = sl.id)
inner join dds.z_sl as zs on (sl.z_sl_id = zs.id
    and sl.master_person_id = zs.master_person_id
    and sl.period_cd = zs.period_cd
    and sl.region_cd = zs.region_cd )
where
    sl.region_cd = {{params.region_cd}}
    and sl.period_cd = {{params.period_cd}}
group by
    zs.period_cd,
    zs.region_cd;

---
create table dma_calc.kmp_nums1_tmp_{{params.temp_suffix}} (
    period_cd numeric(6) null,
    region_cd numeric(3) null,
    kol_p_sl_all numeric null,
    kol_p_sl_ks numeric null,
    kol_p_sl_ds numeric null,
    kol_p_sl_app numeric null,
    kol_p_sl_smp numeric null,
    sum_p_sl_all numeric null,
    sum_p_sl_ks numeric null,
    sum_p_sl_ds numeric null,
    sum_p_sl_app numeric null,
    sum_p_sl_smp numeric null,
    kol_ot_kmp_all numeric null,
    kol_ot_sl_ks numeric null,
    kol_ot_sl_ds numeric null,
    kol_ot_sl_app numeric null,
    kol_ot_sl_smp numeric null,
    kol_ot_kmp_all_mee numeric null,
    kol_ot_sl_ks_mee numeric null,
    kol_ot_sl_ds_mee numeric null,
    kol_ot_sl_app_mee numeric null,
    kol_ot_sl_smp_mee numeric null,
    kol_ot_kmp_all_ekmp numeric null,
    kol_ot_sl_ks_ekmp numeric null,
    kol_ot_sl_ds_ekmp numeric null,
    kol_ot_sl_app_ekmp numeric null,
    kol_ot_sl_smp_ekmp numeric null,
    sum_ot_sl_all numeric null,
    sum_ot_mee_all numeric null,
    sum_ot_ekmp_all numeric null,
    sum_ot_sl_ks numeric null,
    sum_ot_sl_ds numeric null,
    sum_ot_sl_smp numeric null,
    nmomth text null,
    mm text null
)
distributed by (period_cd);

insert into dma_calc.kmp_nums1_tmp_{{params.temp_suffix}} (
    period_cd,
    region_cd,
    kol_p_sl_all,
    kol_p_sl_ks,
    kol_p_sl_ds,
    kol_p_sl_app,
    kol_p_sl_smp,
    sum_p_sl_all,
    sum_p_sl_ks,
    sum_p_sl_ds,
    sum_p_sl_app,
    sum_p_sl_smp,
    kol_ot_kmp_all,
    kol_ot_sl_ks,
    kol_ot_sl_ds,
    kol_ot_sl_app,
    kol_ot_sl_smp,
    kol_ot_kmp_all_mee,
    kol_ot_sl_ks_mee,
    kol_ot_sl_ds_mee,
    kol_ot_sl_app_mee,
    kol_ot_sl_smp_mee,
    kol_ot_kmp_all_ekmp,
    kol_ot_sl_ks_ekmp,
    kol_ot_sl_ds_ekmp,
    kol_ot_sl_app_ekmp,
    kol_ot_sl_smp_ekmp,
    sum_ot_sl_all,
    sum_ot_mee_all,
    sum_ot_ekmp_all,
    sum_ot_sl_ks,
    sum_ot_sl_ds,
    sum_ot_sl_smp,
    nmomth,
    mm )
select
    zs.period_cd,
    zs.region_cd,
    --Количество принятых к оплате случаев
    count( distinct 
        case
            when sl.id is not null then sl.id 
        end 
    )::numeric as kol_p_sl_all,
    count( distinct 
        case
            when zs.usl_ok_id = 1 and sl.id is not null then sl.id 
        end 
    )::numeric as kol_p_sl_ks,
    count( distinct 
        case
            when zs.usl_ok_id = 2 and sl.id is not null then sl.id 
        end 
    )::numeric as kol_p_sl_ds,
    count( distinct 
        case
            when zs.usl_ok_id = 3 and sl.id is not null then sl.id 
        end 
    )::numeric as kol_p_sl_app,
    count( distinct 
        case
            when zs.usl_ok_id = 4 and sl.id is not null then sl.id 
        end 
    )::numeric as kol_p_sl_smp,
    --Объем финансового обеспечения принятых к оплате случаев
    sum(coalesce(sl.sum_m, sl.tarif))/1000 as sum_p_sl_all,
    sum(
        case
            when zs.usl_ok_id = 1 then coalesce(sl.sum_m, sl.tarif)
            else 0 
        end 
    ) as sum_p_sl_ks,
    sum(
        case
            when zs.usl_ok_id =2 then coalesce(sl.sum_m, sl.tarif)
            else 0
        end 
    ) as sum_p_sl_ds,
    sum(
        case
            when zs.usl_ok_id = 3 then coalesce(sl.sum_m, sl.tarif)
            else 0 
        end 
    ) as sum_p_sl_app,
    sum(
        case
            when zs.usl_ok_id = 4 then coalesce(sl.sum_m, sl.tarif)
            else 0 
        end 
    ) as sum_p_sl_smp,
    -- Количество отобранных на КМП
    count( distinct 
        case
            when j.sl_id is not null then j.sl_id 
        end 
    )::numeric as kol_ot_kmp_all,
    count( distinct 
        case
            when zs.usl_ok_id = 1 and j.sl_id is not null then j.sl_id 
        end 
    )::numeric as kol_ot_sl_ks,
    count( distinct 
        case
            when zs.usl_ok_id = 2 and j.sl_id is not null then j.sl_id 
        end 
    )::numeric as kol_ot_sl_ds,
    count( distinct 
        case
            when zs.usl_ok_id = 3 and j.sl_id is not null then j.sl_id 
        end 
    )::numeric as kol_ot_sl_app,
    count( distinct 
        case
            when zs.usl_ok_id = 4 and j.sl_id is not null then j.sl_id 
        end 
    )::numeric as kol_ot_sl_smp,
    -- Количество отобранных на КМП МЭЭ
    count( distinct 
        case
            when j.ctrl_tip = 'МЭЭ' and j.sl_id is not null then j.sl_id 
        end 
    )::numeric as kol_ot_kmp_all_mee,
    count( distinct 
        case
            when zs.usl_ok_id = 1 and j.sl_id is not null and j.ctrl_tip = 'МЭЭ' then j.sl_id 
        end 
    )::numeric as kol_ot_sl_ks_mee,
    count( distinct 
        case
            when zs.usl_ok_id = 2 and j.sl_id is not null and j.ctrl_tip = 'МЭЭ' then j.sl_id 
        end 
    )::numeric as kol_ot_sl_ds_mee,
    count( distinct 
        case
            when zs.usl_ok_id = 3 and j.sl_id is not null and j.ctrl_tip = 'МЭЭ' then j.sl_id 
        end 
    )::numeric as kol_ot_sl_app_mee,
    count( distinct 
        case
            when zs.usl_ok_id = 4 and j.sl_id is not null and j.ctrl_tip = 'МЭЭ' then j.sl_id 
        end 
    )::numeric as kol_ot_sl_smp_mee,
    -- Количество отобранных на КМП ЭКМП
    count( distinct 
        case
            when j.ctrl_tip = 'ЭКМП' and j.sl_id is not null then j.sl_id 
        end 
    )::numeric as kol_ot_kmp_all_ekmp,
    count( distinct 
        case
            when zs.usl_ok_id = 1 and j.sl_id is not null and j.ctrl_tip = 'ЭКМП' then j.sl_id 
        end 
    )::numeric as kol_ot_sl_ks_ekmp,
    count( distinct 
        case
            when zs.usl_ok_id = 2 and j.sl_id is not null  and j.ctrl_tip = 'ЭКМП' then j.sl_id 
        end 
    )::numeric as kol_ot_sl_ds_ekmp,
    count( distinct 
        case
            when zs.usl_ok_id = 3 and j.sl_id is not null and j.ctrl_tip = 'ЭКМП' then j.sl_id 
        end 
    )::numeric as kol_ot_sl_app_ekmp,
    count( distinct 
        case
            when zs.usl_ok_id = 4 and j.sl_id is not null and j.ctrl_tip = 'ЭКМП' then j.sl_id 
        end 
    )::numeric as kol_ot_sl_smp_ekmp,
    --Объем финансового обеспечения отобранных на КМП
    sum(
        case
            when not(j.sl_id is null) then coalesce(sl.sum_m, sl.tarif)
            else 0 
        end 
    )/1000 as sum_ot_sl_all,
    sum(
        case
            when not(j.sl_id is null) and j.ctrl_tip = 'МЭЭ' then coalesce(sl.sum_m, sl.tarif)
            else 0 
        end 
    )/1000 as sum_ot_mee_all,
    sum(
        case
            when not(j.sl_id is null) and j.ctrl_tip = 'ЭКМП' then coalesce(sl.sum_m, sl.tarif)
            else 0 
        end 
    )/1000 as sum_ot_ekmp_all,
    sum(
        case
            when not(j.sl_id is null) and zs.usl_ok_id = 1 then coalesce(sl.sum_m, sl.tarif)
            else 0 
        end 
        ) as sum_ot_sl_ks,
    sum(
        case
            when not(j.sl_id is null) and zs.usl_ok_id = 2 then coalesce(sl.sum_m, sl.tarif)
            else 0 
        end 
    ) as sum_ot_sl_ds,
    sum(
        case
            when not(j.sl_id is null) and zs.usl_ok_id = 4 then coalesce(sl.sum_m, sl.tarif)
            else 0 
        end 
    ) as sum_ot_sl_smp,
    substring(zs.period_cd::text, 5, 2) as nMOMTH,
    case substring(zs.period_cd::text, 5, 2)
        when '01' then 'Янв'
        when '02' then 'Фев'
        when '03' then 'Мар'
        when '04' then 'Апр'
        when '05' then 'Май'
        when '06' then 'Июн'
        when '07' then 'Июл'
        when '08' then 'Авг'
        when '09' then 'Сен'
        when '10' then 'Окт'
        when '11' then 'Ноя'
        else 'Дек' 
    end as mm
from dds.sl as sl
join dds.z_sl as zs on 
    (
        sl.z_sl_id = zs.id
        and sl.master_person_id = zs.master_person_id
        and sl.period_cd = zs.period_cd
        and sl.region_cd = zs.region_cd
    )
left join dma.kmp_result_job as j on
    (
        j.sl_id = sl.id
        and j.master_person_id = sl.master_person_id
        and j.period_cd = sl.period_cd
        and j.region_cd = sl.region_cd
    )
where zs.oplata_cd = 1
    and sl.region_cd = {{params.region_cd}}
    and sl.period_cd = {{params.period_cd}}
group by
    zs.period_cd,
    zs.region_cd;