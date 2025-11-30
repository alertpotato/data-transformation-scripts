/*
   Заполнение таблицы dma.kmp_dashbord_st_rule
   Задача: KMP-2273
   Витрина: Проект показателей для информационной панели "КЭМ"
   Вкладка: Общая статистика по группам правил КМП
   Версия: 2
   Дата: 11.12.2023
   Автор: Царапкин О.В.
   Изменения: 13.06.2024 - Заменена группа 'По поручению ФОМС' на 'Добор случаев на МЭЭ/ЭКМП'
*/

-- Только для первичного заполнения
-- truncate table dma.kmp_dashbord_st_rule;

insert into dma.kmp_dashbord_st_rule (
    indicator_name,
    kol_mee,
    kol_ekmp,
    order_num,
    insert_dttm,
    update_dttm,
    datasource
)
with t1 as (
select 
    1 as "Показатель",
    sum(
        case 
            when is_type_mee = 1 then 1 
            else 0 
        end
    ) as "МЭЭ случаев",
    sum(
        case 
            when is_type_ekmp = 1 then 1 
            else 0 
        end
    ) as "ЭКМП случаев",
    sum( 
        case 
            when group_code = 'ML' then 1 
            else 0 
        end
    ) as "риск-ориентированных",
    sum( 
        case 
            when npa = 'Добор случаев на МЭЭ/ ЭКМП' then 1 
            else 0 
        end
    ) as "Добор случаев на МЭЭ/ ЭКМП",
    sum( 
        case
            when lower(npa) like '%пациентам с подозрением на онкологическое заболевание%' then 1 
            else 0 
        end
    ) as "По методическим рекомендац",
    sum( 
        case 
            when npa != 'Добор случаев на МЭЭ/ ЭКМП'  
                and lower(npa) not like  '%по способам оплаты%' 
                and lower(npa) not like '%пациентам с подозрением на онкологическое заболевание%' then 1 
            else 0 
        end
    ) as "По Приказу МЗ РФ № 231н" 
from kmp.kmp_rules
where 
    is_type_mee = 1
),
t2 as (
    select 
        2 as "Показатель",
        sum( 
            case 
                when is_type_mee = 1 then 1 
                else 0 
            end
        ) as "МЭЭ случаев",
        sum( 
            case 
                when is_type_ekmp = 1 then 1 
                else 0 
            end
        ) as "ЭКМП случаев",
        sum( 
            case 
                when group_code = 'ML' then 1 
                else 0 
            end
        ) as "риск-ориентированных",
        sum( 
            case 
                when npa = 'Добор случаев на МЭЭ/ ЭКМП' then 1 
                else 0 
            end
        ) as "Добор случаев на МЭЭ/ ЭКМП",
        sum( 
            case 
                when lower(npa) like '%пациентам с подозрением на онкологическое заболевание%' then 1 
                else 0 
            end
        ) as "По методическим рекомендац",
        sum( 
            case 
                when npa != 'Добор случаев на МЭЭ/ ЭКМП' 
                    and lower(npa) not like  '%по способам оплаты%' 
                    and lower(npa) not like '%пациентам с подозрением на онкологическое заболевание%' then 1 
                else 0 
            end
        ) as "По Приказу МЗ РФ № 231н" 
    from kmp.kmp_rules
    where 
        is_type_ekmp = 1
),
t as (select i  from generate_series(1, 5, 1) i)
select 
    case 
        when i = 1 then ('Всего, в том числе') 
        when i = 2 then ('Риск-ориентированных') 
        when i = 3 then ('Добор случаев на МЭЭ/ ЭКМП')
        when i = 4 then ('По методическим рекомендац')
        when i = 5 then ('По Приказу МЗ РФ № 231н')
    end as "Показатель",
    case 
        when i = 1 then (t1."МЭЭ случаев")  
        when i = 2 then (t1."риск-ориентированных") 
        when i = 3 then (t1."Добор случаев на МЭЭ/ ЭКМП")
        when i = 4 then (t1."По методическим рекомендац")
        when i = 5 then (t1."По Приказу МЗ РФ № 231н")
    end as "МЭЭ",
    case 
        when i = 1 then (t2."ЭКМП случаев")  
        when i = 2 then (t2."риск-ориентированных") 
        when i = 3 then (t2."Добор случаев на МЭЭ/ ЭКМП")
        when i = 4 then (t2."По методическим рекомендац")
        when i = 5 then (t2."По Приказу МЗ РФ № 231н")
    end as "ЭКМП",
    i as "Порядок", 
    now() as insert_dttm,
    now() as update_dttm, 
    'kmp.kmp_rules' as datasource
from t, t1, t2;



analyze dma.kmp_dashbord_st_rule;