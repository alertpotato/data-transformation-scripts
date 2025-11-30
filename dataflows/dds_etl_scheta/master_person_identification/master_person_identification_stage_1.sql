create temp table ident_data_head as
select
    p.ods_id,
    t.doc_ods_id zl_list_id,
    /*h.enp,
    h.oip, */
    p.npolis, 
    p.enp, 
    p.vpolis
    , p.spolis
    , p.zap_id
	, p.sn_polis
from {{params.ods_schema}}.zap_patient p
inner join stage.head_zl_list_{{params.temp_suffix}} t on p.zl_list_id = t.doc_ods_id
distributed by (ods_id);

create temp table agg as 
with ident_data as (
select
    p.ods_id,
    p.zl_list_id,
    p.enp,
    h.oip
from ident_data_head p
    inner join ods_erzl.policy_history h
    on p.enp = h.enp
        and p.vpolis is null
)
select
    f.ods_id,
    f.zl_list_id,
    f.oip
from (
    select distinct
        z.ods_id,
        z.zl_list_id,
        z.enp,
        z.oip
    from (
            select 
                s.ods_id
            from ident_data s
            group by s.ods_id
            having count(distinct s.oip) = 1
         ) t
        inner join ident_data z
        on z.ods_id = t.ods_id
    ) f
distributed by (oip);

analyze agg;

create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    f.ods_id,
    f.zl_list_id,
    f.oip,
    m.enp_num as main_enp,
    m.id as master_person_id
from agg f
inner join dds.master_person as m on m.oip = f.oip      
-- для увеличения производительности:
where exists (select 1 from dds.master_person m2 where m2.oip = f.oip)	
distributed by (ods_id);


--НАЧАЛО 1
-- Проверяем ЕНП напрямую в dds.master_person
insert into stage.{{params.table_name}}_{{params.temp_suffix}}
(
    ods_id,
    zl_list_id,
    oip,
    main_enp,
    master_person_id
)
select
    p.ods_id,
    p.zl_list_id,
    mp.oip as oip,
    mp.enp_num as main_enp,
    mp.id as master_person_id
from ident_data_head p
    inner join dds.master_person as mp
    on p.enp = mp.enp_num -- Ищем по ЕНП
        and p.enp is not null
        and not exists (select 1 from stage.{{params.table_name}}_{{params.temp_suffix}} d where d.ods_id = p.ods_id and d.zl_list_id = p.zl_list_id)
;


insert into stage.{{params.table_name}}_{{params.temp_suffix}}
(
    ods_id,
    zl_list_id,
    oip,
    main_enp,
    master_person_id
)
select
    p.ods_id,
    p.zl_list_id,
    mp.oip as oip,
    mp.enp_num as main_enp,
    mp.id as master_person_id
from ident_data_head p
    inner join dds.master_person as mp
    on p.npolis = mp.enp_num -- Ищем по ДПФС, чаще там ЕНП
        and p.npolis is not null
        and p.vpolis in ('2','3')
        and not exists (select 1 from stage.{{params.table_name}}_{{params.temp_suffix}} d where d.ods_id = p.ods_id and d.zl_list_id = p.zl_list_id)
;
--КОНЕЦ 1






-- Добавляем сведения по ВС и ПЕО, где явно указан ЕНП.
-- По ВС есть проблема в ods_erzl.policy_history, вместо ДПФС ВС в номер полиса вписан ЕНП.
-- Поэтому мы не сможем идентифицировать ЗЛ, если будет указан только номер временного свидетельства.
create temp table ident_data_2 as 
select
    p.ods_id,
    p.zl_list_id,
    p.enp,
    h.oip
from ident_data_head p
    inner join ods_erzl.policy_history h
    on p.enp = h.enp
        and h.pcy_type != 'С'
        and p.vpolis is not null
        and p.vpolis in ('2','3')
        and p.enp is not null
        and not exists (select 1 from stage.{{params.table_name}}_{{params.temp_suffix}} d where d.ods_id = p.ods_id and d.zl_list_id = p.zl_list_id)
distributed by (ods_id);


insert into stage.{{params.table_name}}_{{params.temp_suffix}}
(
    ods_id,
    zl_list_id,
    oip,
    main_enp,
    master_person_id
)
select 
    f.ods_id,
    f.zl_list_id,
    f.oip,
    m.enp_num as main_enp,
    m.id as master_person_id
from (
    select distinct
        z.ods_id,
        z.zl_list_id,
        z.enp,
        z.oip
    from (
            select 
                s.ods_id
            from ident_data_2 s
            group by s.ods_id
            having count(distinct s.oip) = 1
         ) t
        inner join ident_data_2 z
        on z.ods_id = t.ods_id
    ) f
    inner join dds.master_person as m 
    on m.oip = f.oip;
   
   

-- Идентифицируем ВС и ПЕО по полю npolis            
create temp table ident_data_3 as
select
    p.ods_id,
    p.zl_list_id,
    h.enp,
    h.oip
from ident_data_head p
    inner join ods_erzl.policy_history h
    on p.npolis = h.enp
        and h.pcy_type != 'С' -- сразу убираем ПСО, мы все равно по ним не ищем.
        and p.vpolis is not null
        and p.vpolis in ('2','3') -- только ВС и ПЕО
        and p.enp is null -- Всё что могли выше по ЕНП идентифицировали
        and not exists (select 1 from stage.{{params.table_name}}_{{params.temp_suffix}} d where d.ods_id = p.ods_id and d.zl_list_id = p.zl_list_id)
distributed by (ods_id);

insert into stage.{{params.table_name}}_{{params.temp_suffix}}
(
    ods_id,
    zl_list_id,
    oip,
    main_enp,
    master_person_id
)
select
    f.ods_id,
    f.zl_list_id,
    f.oip,
    m.enp_num as main_enp,
    m.id as master_person_id
from (
    select distinct
        z.ods_id,
        z.zl_list_id,
        z.enp,
        z.oip
    from (
            select 
                s.ods_id
            from ident_data_3 s
            group by s.ods_id
            having count(distinct s.oip) = 1
         ) t
        inner join ident_data_3 z
        on z.ods_id = t.ods_id
    ) f
    inner join dds.master_person as m 
    on m.oip = f.oip; 

   
                
-- Идентифицируем ВС и ПЕО по полю npolis в pcy_ser_num
create temp table ident_data_4 as
select
    p.ods_id,
    p.zl_list_id,
    h.enp,
    h.oip
from ident_data_head p
    inner join ods_erzl.policy_history h
    on p.npolis = h.pcy_ser_num
        and p.vpolis is not null
        and p.vpolis in ('2','3') -- только ВС и ПЕО
        and p.enp is null -- Всё что могли выше по ЕНП идентифицировали
        and not exists (select 1 from stage.{{params.table_name}}_{{params.temp_suffix}} d where d.ods_id = p.ods_id and d.zl_list_id = p.zl_list_id)
        and h.pcy_type != 'С' -- сразу убираем ПСО, мы все равно по ним не ищем.
distributed by (ods_id);

insert into stage.{{params.table_name}}_{{params.temp_suffix}}
(
    ods_id,
    zl_list_id,
    oip,
    main_enp,
    master_person_id
)
select
    f.ods_id,
    f.zl_list_id,
    f.oip,
    m.enp_num as main_enp,
    m.id as master_person_id
from (
    select distinct
        z.ods_id,
        z.zl_list_id,
        z.enp,
        z.oip
    from (
            select 
                s.ods_id
            from ident_data_4 s
            group by s.ods_id
            having count(distinct s.oip) = 1
         ) t
        inner join ident_data_4 z
        on z.ods_id = t.ods_id
    ) f
    inner join dds.master_person as m 
    on m.oip = f.oip;       
        

create temp table ident_data_5 as 
select
    p.ods_id,
    p.zl_list_id,
    h.enp,
    h.oip
from ident_data_head p
    inner join ods_erzl.policy_history h
    on p.enp = h.enp
        and p.vpolis is not null
        and p.vpolis = '1' -- ПСО
        and p.enp is not null -- с указанным ЕНП
        and not exists (select 1 from stage.{{params.table_name}}_{{params.temp_suffix}} d where d.ods_id = p.ods_id and d.zl_list_id = p.zl_list_id)
distributed by (ods_id);


insert into stage.{{params.table_name}}_{{params.temp_suffix}}
(
    ods_id,
    zl_list_id,
    oip,
    main_enp,
    master_person_id
)
select
    f.ods_id,
    f.zl_list_id,
    f.oip,
    m.enp_num as main_enp,
    m.id as master_person_id
from (
    select distinct
        z.ods_id,
        z.zl_list_id,
        z.enp,
        z.oip
    from (
            select 
                s.ods_id
            from ident_data_5 s
            group by s.ods_id
            having count(distinct s.oip) = 1
         ) t
        inner join ident_data_5 z
        on z.ods_id = t.ods_id
    ) f
    inner join dds.master_person as m 
    on m.oip = f.oip; 

                
   
create temp table ident_data_6 as 
select
    p.ods_id,
    p.zl_list_id,
    h.enp,
    h.oip
from ident_data_head p
    inner join ods_erzl.policy_history h
    on (p.spolis = h.pcy_ser and p.npolis = h.pcy_num)
        and h.pcy_type = 'С' -- только ПСО
        and p.vpolis is not null
        and p.vpolis = '1' -- ПСО
        and p.enp is null  -- степерь без ЕНП
        and not exists (select 1 from stage.{{params.table_name}}_{{params.temp_suffix}} d where d.ods_id = p.ods_id and d.zl_list_id = p.zl_list_id)        
distributed by (ods_id);


insert into stage.{{params.table_name}}_{{params.temp_suffix}}
(
    ods_id,
    zl_list_id,
    oip,
    main_enp,
    master_person_id
)
select
    f.ods_id,
    f.zl_list_id,
    f.oip,
    m.enp_num as main_enp,
    m.id as master_person_id
from (
    select distinct
        z.ods_id,
        z.zl_list_id,
        z.enp,
        z.oip
    from (
            select 
                s.ods_id
            from ident_data_6 s
            group by s.ods_id
            having count(distinct s.oip) = 1
         ) t
        inner join ident_data_6 z
        on z.ods_id = t.ods_id
    ) f
inner join dds.master_person as m 
on m.oip = f.oip; 


   
create temp table ident_data_7 as
select
    p.ods_id,
    p.zl_list_id,
    h.enp,
    h.oip
from ident_data_head p
    inner join ods_erzl.policy_history h
    on (p.sn_polis = h.pcy_ser_num)
        and h.pcy_type = 'С' -- только ПСО
        and p.vpolis is not null
        and p.vpolis = '1' -- ПСО
        and p.enp is null  -- степерь без ЕНП
        and not exists (select 1 from stage.{{params.table_name}}_{{params.temp_suffix}} d where d.ods_id = p.ods_id and d.zl_list_id = p.zl_list_id)
distributed by (ods_id);


insert into stage.{{params.table_name}}_{{params.temp_suffix}}
(
    ods_id,
    zl_list_id,
    oip,
    main_enp,
    master_person_id
)
select
    f.ods_id,
    f.zl_list_id,
    f.oip,
    m.enp_num as main_enp,
    m.id as master_person_id
from (
    select distinct
        z.ods_id,
        z.zl_list_id,
        z.enp,
        z.oip
    from (
            select 
                s.ods_id
            from ident_data_7 s
            group by s.ods_id
            having count(distinct s.oip) = 1
         ) t
        inner join ident_data_7 z
        on z.ods_id = t.ods_id
    ) f
    inner join dds.master_person as m 
    on m.oip = f.oip; 
    
               
    
create temp table ident_data_8 as 
select
    p.ods_id,
    p.zl_list_id,
    h.enp,
    h.oip
from ident_data_head p
    inner join ods_erzl.policy_history h
    on ((p.enp = h.enp and p.enp is not null) or ((p.npolis = h.enp or p.npolis = h.pcy_ser_num) and p.enp is null))
        and h.pcy_type != 'С' -- только ПСО
        and p.vpolis is not null
        and p.vpolis in ('4','5')
        and not exists (select 1 from stage.{{params.table_name}}_{{params.temp_suffix}} d where d.ods_id = p.ods_id and d.zl_list_id = p.zl_list_id)
distributed by (ods_id);

insert into stage.{{params.table_name}}_{{params.temp_suffix}}
(
    ods_id,
    zl_list_id,
    oip,
    main_enp,
    master_person_id
)
select
    f.ods_id,
    f.zl_list_id,
    f.oip,
    m.enp_num as main_enp,
    m.id as master_person_id
from (
    select distinct
        z.ods_id,
        z.zl_list_id,
        z.enp,
        z.oip
    from (
            select 
                s.ods_id
            from ident_data_8 s
            group by s.ods_id
            having count(distinct s.oip) = 1
         ) t
        inner join ident_data_8 z
        on z.ods_id = t.ods_id
    ) f
    inner join dds.master_person as m 
    on m.oip = f.oip;
                
                
   
-- Добавляем тех, где убираем историческое задвоение и по дате лечения найдем главный енп    
create temp table ident_data_9 as 
select
    p.ods_id,
    p.zl_list_id,
    p.enp,
    h.oip
from ident_data_head p
    inner join {{params.ods_schema}}.zap_z_sl sl 
    on sl.zap_id = p.zap_id
    inner join ods_erzl.policy_history h
    on p.enp = h.enp
        and p.vpolis is null
        and not exists (select 1 from stage.{{params.table_name}}_{{params.temp_suffix}} d where d.ods_id = p.ods_id and d.zl_list_id = p.zl_list_id)
        and (to_date(coalesce(h.pcy_date_e,'2999-12-31'), 'YYYY-MM-DD') >= to_date(sl.date_z_1, 'YYYY-MM-DD') 
        and to_date(h.pcy_date_b, 'YYYY-MM-DD') <= to_date(sl.date_z_2, 'YYYY-MM-DD'))
distributed by (ods_id);


create temp table agg_9 as 
select distinct
	z.ods_id,
	z.zl_list_id,
	z.enp,
	z.oip
from (
		select 
			s.ods_id
		from ident_data_9 s
		group by s.ods_id
		having count(distinct s.oip) = 1
	 ) t
	inner join ident_data_9 z
	on z.ods_id = t.ods_id
distributed by (oip);


insert into stage.{{params.table_name}}_{{params.temp_suffix}}
(
    ods_id,
    zl_list_id,
    oip,
    main_enp,
    master_person_id
)
select
    f.ods_id,
    f.zl_list_id,
    f.oip,
    m.enp_num as main_enp,
    m.id as master_person_id
from agg_9 f
    inner join dds.master_person as m 
    on m.oip = f.oip;
    
    
---- проверка на дубли
-- Проверяем ЕНП в истории изменения
create temp table ident_data_10 as 
select distinct on (h.enp_num)
    p.ods_id,
    p.zl_list_id,
    h.enp_num as enp,
    h.oip
from ident_data_head p
inner join dds.master_person_history h
    on p.enp = h.enp_num
        and p.enp is not null
        and h.change_id = 1 -- Была смена ЕНП
        and not exists (select 1 from stage.{{params.table_name}}_{{params.temp_suffix}} d where d.ods_id = p.ods_id and d.zl_list_id = p.zl_list_id)
order by h.enp_num, h.update_dttm desc
distributed by (oip);


insert into stage.{{params.table_name}}_{{params.temp_suffix}}
(
    ods_id,
    zl_list_id,
    oip,
    main_enp,
    master_person_id
)
select
    p.ods_id,
    p.zl_list_id,
    mp.oip as oip,
    mp.enp_num as main_enp,
    mp.id as master_person_id
from ident_data_10 as p
    inner join dds.master_person as mp
    on p.oip = mp.oip;


-- Проверяем ПЕО в истории изменения
create temp table ident_data_11 as 
select distinct on (h.enp_num)
    p.ods_id,
    p.zl_list_id,
    h.enp_num as enp,
    h.oip
from ident_data_head p
    inner join dds.master_person_history  h
    on p.npolis = h.enp_num
        and p.npolis is not null
        and p.vpolis in ('2','3')
        and h.change_id = 1 -- Была смена ЕНП
        and not exists (select 1 from stage.{{params.table_name}}_{{params.temp_suffix}} d where d.ods_id = p.ods_id and d.zl_list_id = p.zl_list_id)
order by h.enp_num, h.update_dttm desc
distributed by (oip);


insert into stage.{{params.table_name}}_{{params.temp_suffix}}
(
    ods_id,
    zl_list_id,
    oip,
    main_enp,
    master_person_id
)
select
    p.ods_id,
    p.zl_list_id,
    mp.oip as oip,
    mp.enp_num as main_enp,
    mp.id as master_person_id
from ident_data_11 as p
inner join dds.master_person as mp
    on p.oip = mp.oip;



-- Проверям ПСО, у которого ЕНП может сменится.
create temp table ident_data_12 as 
    select
        p.ods_id,
        p.zl_list_id,
        h.enp,
        h.oip
    from ident_data_head p
        inner join ods_erzl.policy_history h
        on (p.sn_polis = h.pcy_ser_num)
            and h.pcy_type = 'С' -- только ПСО
            and p.vpolis = '1' -- ПСО
            and not exists (select 1 from stage.{{params.table_name}}_{{params.temp_suffix}} d where d.ods_id = p.ods_id and d.zl_list_id = p.zl_list_id) 
UNION
    select
        p.ods_id,
        p.zl_list_id,
        h.enp,
        h.oip
    from ident_data_head p
        inner join ods_erzl.policy_history h
        on (p.spolis = h.pcy_ser and p.npolis = h.pcy_num)
            and h.pcy_type = 'С' -- только ПСО
            and p.vpolis = '1' -- ПСО
            and not exists (select 1 from stage.{{params.table_name}}_{{params.temp_suffix}} d where d.ods_id = p.ods_id and d.zl_list_id = p.zl_list_id);


-- НАЧАЛО Добавление 2
insert into stage.{{params.table_name}}_{{params.temp_suffix}}
(
    ods_id,
    zl_list_id,
    oip,
    main_enp,
    master_person_id
)
select
    f.ods_id,
    f.zl_list_id,
    f.oip,
    m.enp_num as main_enp,
    m.id as master_person_id
from (
    select distinct on (h.enp_num)
        z.ods_id,
        z.zl_list_id,
        h.enp_num as enp,
        h.oip
    from (
            select 
                s.ods_id
            from ident_data_12 s
            group by s.ods_id
            having count(distinct s.oip) = 1
         ) t
        inner join ident_data_12 z
        on z.ods_id = t.ods_id
        inner join dds.master_person_history as h
        on z.enp = h.enp_num
            and h.change_id = 1 -- Была смена ЕНП
    order by h.enp_num, h.update_dttm desc    
) f
inner join dds.master_person as m 
on m.oip = f.oip;
-- КОНЕЦ Добавление 2

-- Добавляем к идентификации поиск временных свидетельств по истории страхования из ЦС ЕРЗ
create temp table ident_data_13 as 
select
    p.ods_id,
    p.zl_list_id,
    pod.enp
from ident_data_head p
inner join ods_erzl.policy_open_data_history as pod
on p.npolis = pod.policy_number
    and pod.policy_type_id = 5 -- ВС
    and p.vpolis = '2' -- ВС
    and p.npolis is not null
    and not exists (select 1 from stage.{{params.table_name}}_{{params.temp_suffix}} d where d.ods_id = p.ods_id and d.zl_list_id = p.zl_list_id)
distributed by (enp);


create temp table ident_data_14 as
    select
        p.ods_id,
        p.zl_list_id,
        p.enp,
        h.oip
    from ident_data_13 as p
    inner join ods_erzl.policy_history as h
    on p.enp = h.enp
distributed by (ods_id);


insert into stage.{{params.table_name}}_{{params.temp_suffix}}
(
    ods_id,
    zl_list_id,
    oip,
    main_enp,
    master_person_id
)
select 
    f.ods_id,
    f.zl_list_id,
    f.oip,
    m.enp_num as main_enp,
    m.id as master_person_id
from 
(
    select distinct
        z.ods_id,
        z.zl_list_id,
        z.enp,
        z.oip
    from 
    (
        select 
            s.ods_id
        from ident_data_14 as s
        group by s.ods_id
        having count(distinct s.oip) = 1
    ) t
    inner join ident_data_14 as z
    on z.ods_id = t.ods_id
) f
inner join dds.master_person as m 
on m.oip = f.oip;