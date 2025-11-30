/*
   Витрина: Проект показателей для информационной панели "КЭМ" вкладка Достижение показателей
   Версия: 1
   Дата: 06.12.2023
   Автор: Каменев Д.В.
   Описание: Вставка данных в результирующую таблицу dma.kmp_dashbord_gl_period
             19.02.2024 - Добавлена вставка полей ssum_prov_mee_all и ssum_prov_ekmp_all
*/
insert into dma.kmp_dashbord_gl_period 
(
    period_cd,
    yy,
    region_cd,
    num_month,
    mm,
    kol_prov_all,
    kol_prov_mee_all,
    kol_prov_mee_ks,
    kol_prov_mee_ds,
    kol_prov_mee_app,
    kol_prov_mee_smp,
    kol_prov_ekmp_all,
    kol_prov_ekmp_ks,
    kol_prov_ekmp_ds,
    kol_prov_ekmp_app,
    kol_prov_ekmp_smp,
    sum_prov_mee_all,
    sum_prov_ekmp_all,
    kol_p_sl_all,
    kol_p_sl_ks,
    kol_p_sl_ds,
    kol_p_sl_app,
    kol_p_sl_smp,
    sum_p_sl_all,
    sum_p_sl_ks,
    sum_p_sl_ds,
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
    percent_mee,
    percent_ks_mee,
    percent_ds_mee,
    percent_app_mee,
    percent_smp_mee,
    percent_ekmp,
    percent_ks_ekmp,
    percent_ds_ekmp,
    percent_app_ekmp,
    percent_smp_ekmp,
    sum_p_sl_app,
    ssum_prov_ekmp_ks,
    ssum_prov_ekmp_ds,
    ssum_prov_ekmp_app,
    ssum_prov_ekmp_smp,
    sum_prov_ekmp_ks,
    sum_prov_ekmp_ds,
    sum_prov_ekmp_app,
    sum_prov_ekmp_smp,
    ssum_prov_mee_ks,
    ssum_prov_mee_ds,
    ssum_prov_mee_app,
    ssum_prov_mee_smp,
    sum_prov_mee_ks,
    sum_prov_mee_ds,
    sum_prov_mee_app,
    sum_prov_mee_smp,
    ssum_prov_mee_all,
    ssum_prov_ekmp_all
)
select
    n1.period_cd,
    substring(n1.period_cd::text , 1, 4)::numeric as YY,
    n1.region_cd,
    n1.nMOMTH::numeric as num_month,
    n1.mm,
    --Количество проведенных экспертиз КМП
    coalesce(n.kol_prov_all,0) as kol_prov_all,
    --Количество проведенных экспертиз МЭЭ
    coalesce(n.kol_prov_mee_all, 0) as kol_prov_mee_all,
    coalesce(n.kol_prov_mee_ks, 0)  as kol_prov_mee_ks,
    coalesce(n.kol_prov_mee_ds, 0)  as kol_prov_mee_ds,
    coalesce(n.kol_prov_mee_app, 0) as kol_prov_mee_app,
    coalesce(n.kol_prov_mee_smp, 0) as kol_prov_mee_smp,
    --Количество проведенных экспертиз ЭКМП
    coalesce(n.kol_prov_ekmp_all, 0) as kol_prov_ekmp_all,
    coalesce(n.kol_prov_ekmp_ks, 0) as kol_prov_ekmp_ks,
    coalesce(n.kol_prov_ekmp_ds, 0) as kol_prov_ekmp_ds,
    coalesce(n.kol_prov_ekmp_app, 0) as kol_prov_ekmp_app,
    coalesce(n.kol_prov_ekmp_smp, 0) as kol_prov_ekmp_smp,
    --сумма снятия по проведенным экспертизам
    coalesce(n.sum_prov_mee_all, 0) as sum_prov_mee_all,
    coalesce(n.sum_prov_ekmp_all, 0) as sum_prov_ekmp_all,
    --Количество принятых к оплате случаев
    n1.kol_p_sl_all,
    n1.kol_p_sl_ks,
    n1.kol_p_sl_ds,
    n1.kol_p_sl_app,
    n1.kol_p_sl_smp,
    --Объем финансового обеспечения принятых к оплате случаев
    n1.sum_p_sl_all,
    n1.sum_p_sl_ks,
    n1.sum_p_sl_ds,
    n1.sum_p_sl_smp,
    -- Количество отобранных на КМП
    n1.kol_ot_kmp_all, --as "Количество отобранных на КМП"
    n1.kol_ot_sl_ks,
    n1.kol_ot_sl_ds,
    n1.kol_ot_sl_app,
    n1.kol_ot_sl_smp,
    -- Количество отобранных на КМП МЭЭ
    n1.kol_ot_kmp_all_mee,
    n1.kol_ot_sl_ks_mee,
    n1.kol_ot_sl_ds_mee,
    n1.kol_ot_sl_app_mee,
    n1.kol_ot_sl_smp_mee,
    -- Количество отобранных на КМП ЭКМП
    n1.kol_ot_kmp_all_ekmp,
    n1.kol_ot_sl_ks_ekmp,
    n1.kol_ot_sl_ds_ekmp,
    n1.kol_ot_sl_app_ekmp,
    n1.kol_ot_sl_smp_ekmp,
    --Объем финансового обеспечения  отобранных на КМП
    n1.sum_ot_sl_all, --as "Сумма оплаты отобранных для КЭМ"
    n1.sum_ot_mee_all,
    n1.sum_ot_ekmp_all,
    n1.sum_ot_sl_ks,
    n1.sum_ot_sl_ds,
    n1.sum_ot_sl_smp,
    -- Количество отобранных на КМП МЭЭ
    case
        when n1.kol_p_sl_all is not null and n1.kol_p_sl_all<>0 then round(coalesce(n.kol_prov_mee_all,0)/n1.kol_p_sl_all,4) 
        else 0 
    end as percent_mee,  --"МЭЭ"
    case 
        when n1.kol_p_sl_ks is not null and n1.kol_p_sl_ks<>0 then round(coalesce(n.kol_prov_mee_ks,0)/n1.kol_p_sl_ks,4)
        else 0
    end as percent_ks_mee,   --"КС_МЭЭ"
    case 
        when n1.kol_p_sl_ds is not null and n1.kol_p_sl_ds<>0 then round(coalesce(n.kol_prov_mee_ds,0)/n1.kol_p_sl_ds,4) 
        else 0 
	end as percent_ds_mee,   --"ДС_МЭЭ"
    case 
        when n1.kol_p_sl_app is not null and n1.kol_p_sl_app<>0 then round(coalesce(n.kol_prov_mee_app,0)/n1.kol_p_sl_app,4) 
        else 0 
	end as percent_app_mee, --"АПП_МЭЭ"
    case 
        when n1.kol_p_sl_smp is not null and n1.kol_p_sl_smp<>0 then round(coalesce(n.kol_prov_mee_smp,0)/n1.kol_p_sl_smp,4) 
        else 0 
    end as percent_smp_mee,   --"СМП_МЭЭ"
    -- Количество отобранных на КМП ЭКМП
    case 
        when n1.kol_p_sl_all is not null and n1.kol_p_sl_all <> 0 then round(coalesce(n.kol_prov_ekmp_all,0)/n1.kol_p_sl_all,4) 
        else 0 
    end as percent_ekmp, --"ЭКМП"
    case 
        when n1.kol_p_sl_ks is not null and n1.kol_p_sl_ks <> 0 then round(coalesce(n.kol_prov_ekmp_ks,0)/n1.kol_p_sl_ks,4) 
        else 0 
    end as percent_ks_ekmp,  --"КС_ЭКМП"
    case 
        when n1.kol_p_sl_ds is not null and n1.kol_ot_sl_ds <> 0 then round(coalesce(n.kol_prov_ekmp_ds,0)/n1.kol_p_sl_ds,4) 
        else 0 
    end as percent_ds_ekmp, --"ДС_ЭКМП"
    case 
        when n1.kol_p_sl_app  is not null and n1.kol_p_sl_app <> 0 then round(coalesce(n.kol_prov_ekmp_app,0)/n1.kol_p_sl_app,4) 
        else 0 
    end as percent_app_ekmp,  --"АПП_ЭКМП"
    case 
        when n1.kol_p_sl_smp  is not null and n1.kol_p_sl_smp <> 0 then round(coalesce(n.kol_prov_ekmp_smp,0)/n1.kol_p_sl_smp,4) 
        else 0 
    end as percent_smp_ekmp,  --"СМП_ЭКМП"
    n1.sum_p_sl_app,
    -- Сумма удержаний ЭКМП 17.10.2023
    coalesce(n.ssum_prov_ekmp_ks, 0) as ssum_prov_ekmp_ks,
    coalesce(n.ssum_prov_ekmp_ds, 0) as ssum_prov_ekmp_ds,
    coalesce(n.ssum_prov_ekmp_app, 0) as ssum_prov_ekmp_app,
    coalesce(n.ssum_prov_ekmp_smp, 0) as ssum_prov_ekmp_smp,
    -- Сумма штрафов ЭКМП 17.10.2023
    coalesce(n.sum_prov_ekmp_ks, 0) as sum_prov_ekmp_ks,
    coalesce(n.sum_prov_ekmp_ds, 0)  as sum_prov_ekmp_ds,
    coalesce(n.sum_prov_ekmp_app, 0) as sum_prov_ekmp_app,
    coalesce(n.sum_prov_ekmp_smp, 0) as sum_prov_ekmp_smp,
    -- Сумма удержаний МЭЭ 17.10.2023
    coalesce(n.ssum_prov_mee_ks, 0) as ssum_prov_mee_ks,
    coalesce(n.ssum_prov_mee_ds, 0) as ssum_prov_mee_ds,
    coalesce(n.ssum_prov_mee_app, 0) as ssum_prov_mee_app,
    coalesce(n.ssum_prov_mee_smp, 0) as ssum_prov_mee_smp,
    -- Сумма штрафов МЭЭ 17.10.2023
    coalesce(n.sum_prov_mee_ks, 0) as sum_prov_mee_ks,
    coalesce(n.sum_prov_mee_ds, 0)  as sum_prov_mee_ds,
    coalesce(n.sum_prov_mee_app, 0) as sum_prov_mee_app,
    coalesce(n.sum_prov_mee_smp, 0) as sum_prov_mee_smp,
    -- Добавлены новые поля 19.02.2024
    coalesce(n.ssum_prov_mee_all, 0) as ssum_prov_mee_all,
    coalesce(n.ssum_prov_ekmp_all, 0) as ssum_prov_ekmp_all
from dma_calc.kmp_nums1_tmp_{{params.temp_suffix}} as n1
    left join dma_calc.kmp_nums0_tmp_{{params.temp_suffix}} as n on n.region_cd = n1.region_cd and n.period_cd = n1.period_cd;