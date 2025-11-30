/*
   Витрина: Проект показателей для информационной панели "КЭМ"
   вкладка Достижение показателей
   Версия: 1
   Дата: 11.12.2023
   Автор: Каменев Д.В.
   Описание: Вставка данных в результирующую таблицу dma.kmp_indicator_mo_profil
   Сведения по проведенных экспертиз. Выводится в Полиматику.
   Изменение:
       29.01.2024 - изменение схемы у таблицы rmp_v04 с dma_pre на ods
       12.04.2024 - добавлено условие kmp.sl_id = (select min(sl_id) from dma.kmp_result_exp where sank_id = kmp.sank_id)
                    для уникализации количества случаев (Абыденов В.)
*/
insert into dma.kmp_indicator_mo_profil
(
    "period",
    region_filter,
    region,
    founder_cd,
    founder_name,
    mo_id,
    mo_name,
    profile_name,
    exp_name,
    rang_cd,
    vid_mp,
    kol_exp_mee,
    kol_exp_ekmp,
    s_sum_exp_mee,
    s_sum_exp_ekmp,
    sum_fine_exp_mee,
    sum_fine_exp_ekmp,
    insert_dttm,
    update_dttm,
    "year",
    kol_exp_else,
    s_sum_exp_else,
    sum_fine_exp_else
)
select
    s."period"::int4,
    s.region_filter::int2,
    s.subject as region,
    s.founder_cd,
    s.founder_name,
    s.mcod as mo_id,
    s.mcod_name as mo_name,
    s.profil as profile_name, 
    s.signature_expert as exp_name,
    s.rang_cd::int2,
    s.vid_pm,
    s.kol_exp_mee::numeric(20,2),
    s.kol_exp_ekmp::numeric(20,2),
    s.s_sum_exp_mee::numeric(20,2),
    s.s_sum_exp_ekmp::numeric(20,2),
    s.sum_fine_mee::numeric(20,2) as sum_fine_exp_mee,
    s.sum_fine_ekmp::numeric(20,2) as sum_fine_exp_ekmp,
    now() as insert_dttm,
    now() as update_dttm,
    "year"::int2,
    s.kol_exp_else::numeric(20,2),
    s.s_sum_exp_else::numeric(20,2),
    s.sum_fine_exp_else::numeric(20,2)
from (
        select
            kmp."period",
            substring(kmp."period", 1, 4)::int as "year",
            kmp.region_filter,
            w.subject,
            kmp.founder_cd,
            kmp.founder_name,
            kmp.mcod,
            kmp.mcod_name,
            kmp.profil,
            kmp.signature_expert,
            case 
                when zs.usl_ok_id = 1 then 1
                when zs.usl_ok_id = 2 then 2
                when zs.usl_ok_id = 3 then 3
                when zs.usl_ok_id = 4 then 4
            end as rang_cd,
            case
                when zs.usl_ok_id = 1 then 'КС'
                when zs.usl_ok_id = 2 then 'ДС'
                when zs.usl_ok_id = 3 then 'АПП'
                when zs.usl_ok_id = 4 then 'СМП'
            end as vid_pm,
            sum(case
                    when zs.usl_ok_id in (1,2,3,4) and kmp.type_exp = 'МЭЭ' and kmp.sl_id is not null 
                        and kmp.sl_id = (select min(sl_id) from dma.kmp_result_exp where sank_id = kmp.sank_id) then 1
                    else 0 end)::int as kol_exp_mee,
            sum(case
                    when zs.usl_ok_id in (1,2,3,4) and kmp.type_exp = 'ЭКМП' and kmp.sl_id is not null 
                        and kmp.sl_id = (select min(sl_id) from dma.kmp_result_exp where sank_id = kmp.sank_id) then 1
                    else 0 end)::int as kol_exp_ekmp,
            sum(case
                    when zs.usl_ok_id in (1,2,3,4) and kmp.type_exp not in ('ЭКМП','МЭЭ') and kmp.sl_id is not null 
                        and kmp.sl_id = (select min(sl_id) from dma.kmp_result_exp where sank_id = kmp.sank_id) then 1
                    else 0 end)::int as kol_exp_else,
            sum(case
                    when zs.usl_ok_id in (1,2,3,4) and kmp.type_exp = 'МЭЭ' and coalesce(kmp.s_sum_exp, 0) > 0 then kmp.s_sum_exp
                    else 0 end) as s_sum_exp_mee,
            sum(case
                    when zs.usl_ok_id in (1,2,3,4) and kmp.type_exp = 'ЭКМП' and coalesce(kmp.s_sum_exp, 0) > 0 then kmp.s_sum_exp
                    else 0 end) as s_sum_exp_ekmp,
            sum(case
                    when zs.usl_ok_id in (1,2,3,4) and kmp.type_exp not in ('ЭКМП','МЭЭ') and coalesce(kmp.s_sum_exp, 0) > 0 then kmp.s_sum_exp
                    else 0 end) as s_sum_exp_else,
            sum(case
                    when zs.usl_ok_id in (1,2,3,4) and kmp.type_exp = 'МЭЭ' and coalesce(kmp.sum_fine_exp, 0) > 0 then kmp.sum_fine_exp 
                    else 0 end) as sum_fine_mee,
            sum(case
                    when zs.usl_ok_id in (1,2,3,4) and kmp.type_exp = 'ЭКМП' and coalesce(kmp.sum_fine_exp, 0) > 0 then kmp.sum_fine_exp
                    else 0 end) as sum_fine_ekmp,
            sum(case
                    when zs.usl_ok_id in (1,2,3,4) and kmp.type_exp not in('ЭКМП','МЭЭ') and coalesce(kmp.sum_fine_exp, 0) > 0
                    then kmp.sum_fine_exp else 0 end) as sum_fine_exp_else
        from dma.kmp_result_exp as kmp
        left join kmp.dm_sl_f as zs on kmp.sl_id = zs.sl_id
        left join kmp.okrug_mtr as w on w.region = kmp.region_filter
        where kmp.region_filter not in (999, 99)
        group by
            kmp."period",
            kmp.region_filter,
            w.subject,
            kmp.founder_cd,
            kmp.founder_name,
            kmp.mcod,
            kmp.mcod_name,
            kmp.profil,
            kmp.signature_expert,
            zs.usl_ok_id
        union all
        select
            kmp."period",
            substring(kmp."period", 1, 4)::int as "year",
            kmp.region_filter,
            w.subject,
            kmp.founder_cd,
            kmp.founder_name,
            kmp.mcod,
            kmp.mcod_name,
            kmp.profil,
            kmp.signature_expert,
            0 as rang_cd,
            'Всего' as vid_pm,
            sum(case
                    when kmp.type_exp = 'МЭЭ' and kmp.sl_id is not null 
                        and kmp.sl_id = (select min(sl_id) from dma.kmp_result_exp where sank_id = kmp.sank_id) then 1
                    else 0 end)::int as kol_exp_mee,
            sum(case
                    when kmp.type_exp = 'ЭКМП' and kmp.sl_id is not null
                        and kmp.sl_id = (select min(sl_id) from dma.kmp_result_exp where sank_id = kmp.sank_id) then 1
                    else 0 end)::int as kol_exp_ekmp,
            sum(case
                    when kmp.type_exp not in('ЭКМП','МЭЭ') and kmp.sl_id is not null 
                        and kmp.sl_id = (select min(sl_id) from dma.kmp_result_exp where sank_id = kmp.sank_id) then 1
                    else 0 end)::int as kol_exp_else,
            sum(case
                    when kmp.type_exp = 'МЭЭ' and coalesce(kmp.s_sum_exp, 0) > 0 then kmp.s_sum_exp
                    else 0 end) as s_sum_exp_mee,
            sum(case
                    when kmp.type_exp = 'ЭКМП' and coalesce(kmp.s_sum_exp, 0) > 0 then kmp.s_sum_exp
                    else 0 end) as s_sum_exp_ekmp,
            sum(case
                    when kmp.type_exp not in ('ЭКМП','МЭЭ') and coalesce(kmp.s_sum_exp, 0) > 0 then kmp.s_sum_exp
                    else 0 end) as s_sum_exp_else,
            sum(case
                    when kmp.type_exp = 'МЭЭ' and coalesce(kmp.sum_fine_exp, 0) > 0 then kmp.sum_fine_exp
                    else 0 end) as sum_fine_mee,
            sum(case
                    when kmp.type_exp = 'ЭКМП' and coalesce(kmp.sum_fine_exp, 0) > 0 then kmp.sum_fine_exp
                    else 0 end) as sum_fine_ekmp,
            sum(case
                    when kmp.type_exp not in('ЭКМП','МЭЭ') and coalesce(kmp.sum_fine_exp, 0) > 0 then kmp.sum_fine_exp
                    else 0 end) as sum_fine_exp_else
        from dma.kmp_result_exp as kmp
        left join kmp.dm_sl_f as zs on kmp.sl_id = zs.sl_id
        left join kmp.okrug_mtr as w on w.region = kmp.region_filter
        where kmp.region_filter not in (999, 99)
        group by
            kmp."period",
            kmp.region_filter,
            w.subject,
            kmp.founder_cd,
            kmp.founder_name,
            kmp.mcod,
            kmp.mcod_name,
            kmp.profil,
            kmp.signature_expert
        union all  
        select
            kmp."period",
            substring(kmp."period", 1, 4)::int as "year",
            kmp.region_filter,
            'ФМО' as subject,
            kmp.founder_cd,
            kmp.founder_name,
            kmp.mcod,
            kmp.mcod_name,
            kmp.profil,
            kmp.signature_expert,
            5 as rang_cd,
            'СМП' as vid_pm,
            sum(case
                    when lower(kmp.vidpom) = 'специализированная медицинская помощь'
                        and kmp.type_exp = 'МЭЭ' and kmp.sl_b_id is not null 
                        and kmp.sl_id = (select min(sl_id) from dma.kmp_result_exp where sank_id = kmp.sank_id) then 1
                    else 0 end)::int as kol_exp_mee,
            sum(case
                    when lower(kmp.vidpom) = 'специализированная медицинская помощь'
                        and kmp.type_exp = 'ЭКМП' and kmp.sl_b_id is not null 
                        and kmp.sl_id = (select min(sl_id) from dma.kmp_result_exp where sank_id = kmp.sank_id) then 1
                    else 0 end)::int as kol_exp_ekmp,
            sum(case
                    when lower(kmp.vidpom) = 'специализированная медицинская помощь'
                        and kmp.type_exp not in('ЭКМП','МЭЭ') and kmp.sl_b_id is not null 
                        and kmp.sl_id = (select min(sl_id) from dma.kmp_result_exp where sank_id = kmp.sank_id) then 1
                    else 0 end)::int as kol_exp_else,
            sum(case
                    when lower(kmp.vidpom) = 'специализированная медицинская помощь'
                        and kmp.type_exp = 'МЭЭ' and coalesce(kmp.s_sum_exp, 0) > 0 then kmp.s_sum_exp
                    else 0 end) as s_sum_exp_mee,
            sum(case
                    when lower(kmp.vidpom) = 'специализированная медицинская помощь'
                        and kmp.type_exp = 'ЭКМП' and coalesce(kmp.s_sum_exp, 0) > 0 then kmp.s_sum_exp
                    else 0 end) as s_sum_exp_ekmp,
            sum(case
                    when lower(kmp.vidpom) = 'специализированная медицинская помощь'
                        and kmp.type_exp not in('ЭКМП','МЭЭ') and coalesce(kmp.s_sum_exp, 0) > 0 then kmp.s_sum_exp
                    else 0 end) as s_sum_exp_else,
            sum(case
                    when lower(kmp.vidpom) = 'специализированная медицинская помощь'
                        and kmp.type_exp = 'МЭЭ' and coalesce(kmp.sum_fine_exp, 0) > 0 then kmp.sum_fine_exp
                    else 0 end) as sum_fine_mee,
            sum(case
                    when lower(kmp.vidpom) = 'специализированная медицинская помощь'
                        and kmp.type_exp = 'ЭКМП' and coalesce(kmp.sum_fine_exp, 0) > 0 then kmp.sum_fine_exp
                    else 0 end) as sum_fine_ekmp,
            sum(case
                    when lower(kmp.vidpom) = 'специализированная медицинская помощь'
                        and kmp.type_exp not in('ЭКМП','МЭЭ') and coalesce(kmp.sum_fine_exp, 0) > 0 then kmp.sum_fine_exp
                    else 0 end) as sum_fine_exp_else
        from dma.kmp_result_exp as kmp
        left join ods.rmp_v04 as rmp on kmp.sl_b_id = rmp.sl_id
        where kmp.region_filter in (999, 99)
        group by
            kmp."period",
            kmp.region_filter,
            kmp.founder_cd,
            kmp.founder_name,
            kmp.mcod,
            kmp.mcod_name,
            kmp.profil,
            kmp.signature_expert
        union all
        select
            kmp."period",
            substring(kmp."period", 1, 4)::int as "year",
            kmp.region_filter,
            'ФМО' as subject,
            kmp.founder_cd,
            kmp.founder_name,
            kmp.mcod,
            kmp.mcod_name,
            kmp.profil,
            kmp.signature_expert,
            7 as rang_cd,
            'ВМП3' as vid_pm,
            sum(case
                    when substring(rmp.kmk, 10, 1) in ('3','4','5','6','7','8')
                        and lower(kmp.vidpom) in ('высокотехнологичная специализированная медицинская помощь','высокотехнологичная медицинская помощь')
                        and kmp.type_exp = 'МЭЭ' and kmp.sl_id is not null 
                        and kmp.sl_id = (select min(sl_id) from dma.kmp_result_exp where sank_id = kmp.sank_id) then 1
                    else 0 end)::int as kol_exp_mee,
            sum(case
                    when substring(rmp.kmk, 10, 1) in ('3','4','5','6','7','8')
                        and lower(kmp.vidpom) in ('высокотехнологичная специализированная медицинская помощь','высокотехнологичная медицинская помощь')
                        and kmp.type_exp = 'ЭКМП' and kmp.sl_id is not null 
                        and kmp.sl_id = (select min(sl_id) from dma.kmp_result_exp where sank_id = kmp.sank_id) then 1
                    else 0 end)::int as kol_exp_ekmp,
            sum(case
                    when substring(rmp.kmk, 10, 1) in ('3','4','5','6','7','8')
                        and lower(kmp.vidpom) in ('высокотехнологичная специализированная медицинская помощь','высокотехнологичная медицинская помощь')
                        and kmp.type_exp not in('ЭКМП','МЭЭ') and kmp.sl_id is not null 
                        and kmp.sl_id = (select min(sl_id) from dma.kmp_result_exp where sank_id = kmp.sank_id) then 1
                    else 0 end)::int as kol_exp_else,
            sum(case
                    when substring(rmp.kmk, 10, 1) in ('3','4','5','6','7','8')
                        and lower(kmp.vidpom) in ('высокотехнологичная специализированная медицинская помощь','высокотехнологичная медицинская помощь')
                        and kmp.type_exp = 'МЭЭ' and coalesce(kmp.s_sum_exp, 0) > 0 then kmp.s_sum_exp
                    else 0 end) as s_sum_exp_mee,
            sum(case
                    when substring(rmp.kmk, 10, 1) in ('3','4','5','6','7','8')
                        and lower(kmp.vidpom) in ('высокотехнологичная специализированная медицинская помощь','высокотехнологичная медицинская помощь')
                        and kmp.type_exp = 'ЭКМП' and coalesce(kmp.s_sum_exp, 0) > 0 then kmp.s_sum_exp
                    else 0 end) as s_sum_exp_ekmp,
            sum(case
                    when substring(rmp.kmk, 10, 1) in ('3','4','5','6','7','8')
                        and lower(kmp.vidpom) in ('высокотехнологичная специализированная медицинская помощь','высокотехнологичная медицинская помощь')
                        and     kmp.type_exp not in('ЭКМП','МЭЭ') and coalesce(kmp.s_sum_exp, 0) > 0 then kmp.s_sum_exp
                    else 0 end) as s_sum_exp_else,
            sum(case
                    when substring(rmp.kmk, 10, 1) in ('3','4','5','6','7','8')
                        and lower(kmp.vidpom) in ('высокотехнологичная специализированная медицинская помощь','высокотехнологичная медицинская помощь')
                        and kmp.type_exp = 'МЭЭ' and coalesce(kmp.sum_fine_exp, 0) > 0 then kmp.sum_fine_exp
                    else 0 end) as sum_fine_mee,
            sum(case
                    when substring(rmp.kmk, 10, 1) in ('3','4','5','6','7','8')
                        and lower(kmp.vidpom) in ('высокотехнологичная специализированная медицинская помощь','высокотехнологичная медицинская помощь')
                        and kmp.type_exp = 'ЭКМП' and coalesce(kmp.sum_fine_exp, 0) > 0 then kmp.sum_fine_exp
                    else 0 end) as sum_fine_ekmp,
            sum(case
                    when substring(rmp.kmk, 10, 1) in ('3','4','5','6','7','8')
                        and lower(kmp.vidpom) in ('высокотехнологичная специализированная медицинская помощь','высокотехнологичная медицинская помощь')
                        and kmp.type_exp not in('ЭКМП','МЭЭ') and coalesce(kmp.sum_fine_exp, 0) > 0 then kmp.sum_fine_exp
                    else 0 end) as sum_fine_exp_else
        from dma.kmp_result_exp as kmp
        left join ods.rmp_v04 as rmp on kmp.sl_b_id = rmp.sl_id
        where kmp.region_filter in (999, 99)
        group by
            kmp."period",
            kmp.region_filter,
            kmp.founder_cd,
            kmp.founder_name,
            kmp.mcod,
            kmp.mcod_name,
            kmp.profil,
            kmp.signature_expert
        union all
        select
            kmp."period",
            substring(kmp."period", 1, 4)::int as "year",
            kmp.region_filter,
            'ФМО' as subject,
            kmp.founder_cd,
            kmp.founder_name,
            kmp.mcod,
            kmp.mcod_name,
            kmp.profil,
            kmp.signature_expert,
            6 as rang_cd,
            'ВМП' as vid_pm,
            sum(case
                    when lower(kmp.vidpom) in ('высокотехнологичная специализированная медицинская помощь','высокотехнологичная медицинская помощь')
                        and kmp.type_exp = 'МЭЭ' and kmp.sl_b_id is not null 
                        and kmp.sl_id = (select min(sl_id) from dma.kmp_result_exp where sank_id = kmp.sank_id) then 1
                    else 0 end)::int as kol_exp_mee,
            sum(case
                    when lower(kmp.vidpom) in ('высокотехнологичная специализированная медицинская помощь','высокотехнологичная медицинская помощь')
                        and kmp.type_exp = 'ЭКМП' and kmp.sl_b_id is not null 
                        and kmp.sl_id = (select min(sl_id) from dma.kmp_result_exp where sank_id = kmp.sank_id) then 1
                    else 0 end)::int as kol_exp_ekmp,
            sum(case
                    when lower(kmp.vidpom) in ('высокотехнологичная специализированная медицинская помощь','высокотехнологичная медицинская помощь')
                        and kmp.type_exp not in('ЭКМП','МЭЭ') and kmp.sl_b_id is not null 
                        and kmp.sl_id = (select min(sl_id) from dma.kmp_result_exp where sank_id = kmp.sank_id) then 1
                    else 0 end)::int as kol_exp_else,
            sum(case 
                    when lower(kmp.vidpom) in ('высокотехнологичная специализированная медицинская помощь','высокотехнологичная медицинская помощь')
                        and kmp.type_exp = 'МЭЭ' and coalesce(kmp.s_sum_exp, 0) > 0 then kmp.s_sum_exp
                    else 0 end)as s_sum_exp_mee,
            sum(case
                    when lower(kmp.vidpom) in ('высокотехнологичная специализированная медицинская помощь','высокотехнологичная медицинская помощь')
                        and kmp.type_exp = 'ЭКМП' and coalesce(kmp.s_sum_exp, 0) > 0 then kmp.s_sum_exp
                    else 0 end)as s_sum_exp_ekmp,
            sum(case
                    when lower(kmp.vidpom) in ('высокотехнологичная специализированная медицинская помощь','высокотехнологичная медицинская помощь')
                        and kmp.type_exp not in('ЭКМП','МЭЭ') and coalesce(kmp.s_sum_exp, 0) > 0 then kmp.s_sum_exp
                    else 0 end) as s_sum_exp_else,
            sum(case
                    when lower(kmp.vidpom) in ('высокотехнологичная специализированная медицинская помощь','высокотехнологичная медицинская помощь')
                        and kmp.type_exp = 'МЭЭ' and coalesce(kmp.sum_fine_exp, 0) > 0    then kmp.sum_fine_exp
                    else 0 end)as sum_fine_mee,
            sum(case
                    when lower(kmp.vidpom) in ('высокотехнологичная специализированная медицинская помощь','высокотехнологичная медицинская помощь')
                        and kmp.type_exp = 'ЭКМП' and coalesce(kmp.sum_fine_exp, 0) > 0 then kmp.sum_fine_exp
                    else 0 end)as sum_fine_ekmp,
            sum(case
                    when lower(kmp.vidpom) in ('высокотехнологичная специализированная медицинская помощь','высокотехнологичная медицинская помощь')
                        and kmp.type_exp not in('ЭКМП','МЭЭ') and  coalesce(kmp.sum_fine_exp, 0) > 0 then kmp.sum_fine_exp
                    else 0 end) as sum_fine_exp_else
        from dma.kmp_result_exp as kmp
        left join ods.rmp_v04 as rmp on kmp.sl_b_id = rmp.sl_id
        where kmp.region_filter in (999, 99)
        group by
            kmp."period",
            kmp.region_filter,
            kmp.founder_cd,
            kmp.founder_name,
            kmp.mcod,
            kmp.mcod_name,
            kmp.profil,
            kmp.signature_expert
        union all
        select
            kmp."period",
            substring(kmp."period", 1, 4)::int as "year",
            kmp.region_filter,
            'ФМО' as subject,
            kmp.founder_cd,
            kmp.founder_name,
            kmp.mcod,
            kmp.mcod_name,
            kmp.profil,
            kmp.signature_expert,
            0 as rang_cd,
            'Всего' as vid_pm,
            sum(case
                    when kmp.type_exp = 'МЭЭ' and kmp.sl_b_id is not null 
                        and kmp.sl_id = (select min(sl_id) from dma.kmp_result_exp where sank_id = kmp.sank_id) then 1
                    else 0 end)::int as kol_exp_mee,
            sum(case
                    when kmp.type_exp = 'ЭКМП' and kmp.sl_b_id is not null 
                        and kmp.sl_id = (select min(sl_id) from dma.kmp_result_exp where sank_id = kmp.sank_id) then 1
                    else 0 end)::int as kol_exp_ekmp,
            sum(case
                    when kmp.type_exp not in('ЭКМП','МЭЭ') and kmp.sl_b_id is not null 
                        and kmp.sl_id = (select min(sl_id) from dma.kmp_result_exp where sank_id = kmp.sank_id) then 1
                    else 0 end)::int as kol_exp_else,
            sum(case
                    when kmp.type_exp = 'МЭЭ' and coalesce(kmp.s_sum_exp, 0) > 0 then kmp.s_sum_exp
                    else 0 end) as s_sum_exp_mee,
            sum(case
                    when kmp.type_exp = 'ЭКМП' and coalesce(kmp.s_sum_exp, 0) > 0 then kmp.s_sum_exp
                    else 0 end) as s_sum_exp_ekmp,
            sum(case
                    when kmp.type_exp not in('ЭКМП','МЭЭ') and coalesce(kmp.s_sum_exp, 0) > 0 then kmp.s_sum_exp
                    else 0 end) as s_sum_exp_else,
            sum(case
                    when kmp.type_exp = 'МЭЭ' and coalesce(kmp.sum_fine_exp, 0) > 0 then kmp.sum_fine_exp
                    else 0 end) as sum_fine_mee,
            sum(case
                    when kmp.type_exp = 'ЭКМП' and coalesce(kmp.sum_fine_exp, 0) > 0 then kmp.sum_fine_exp
                    else 0 end) as sum_fine_ekmp,
            sum(case
                    when kmp.type_exp not in('ЭКМП','МЭЭ') and coalesce(kmp.sum_fine_exp, 0) > 0 then kmp.sum_fine_exp
                    else 0 end) as sum_fine_exp_else
        from dma.kmp_result_exp as kmp
        left join ods.rmp_v04 as rmp on kmp.sl_b_id = rmp.sl_id
        where kmp.region_filter in (999, 99)
        group by
            kmp."period",
            kmp.region_filter,
            kmp.founder_cd,
            kmp.founder_name,
            kmp.mcod,
            kmp.mcod_name,
            kmp.profil,
            kmp.signature_expert
    ) s
where s."period"::int4 = {{params.period_cd}}
    and s.region_filter::int2 = {{params.region_cd}}
;