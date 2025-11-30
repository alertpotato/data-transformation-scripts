--Заполнение таблиц данными по статистике загрузки счетов с DDS и DMA

do $$
declare
   full_query  text := '';
   table_rec   record;
   row_nr      integer := 1;
begin
    for table_rec in (
             -- собираем объекты со схем(dds and dma)
            with reg as (
                select distinct 
                    n.nspname 
                    , c.relname
                    , a.attname
                from pg_class c
                inner join pg_attribute a on c.oid = a.attrelid
                left join pg_catalog.pg_namespace n on n.oid = c.relnamespace
                where 1 = 1
                    and c.oid not in (select parchildrelid from pg_catalog.pg_partition_rule)
                    and c.relkind in ('r')
                    and ((n.nspname in ('dds') and relname in ('src01_zl_list'))
                          or 
                          n.nspname in ('dma')
                        )
                    and a.attname in ('region_cd', 'period_cd')
                    and relname not in ('disp_datamart_v01', 'dn_mp_old', 'dn_showcase')
                )
            select 
                nspname as table_schema
                , relname as table_name
                , ' select '''|| nspname || '''::text as table_schema,'''|| relname || '''::text as table_name
                , lpad(cast(region_cd as varchar), 2, ''0'')::text as region_cd
                , period_cd::text'
                ' from '|| nspname || '.'|| relname ||'' 
                ' group by ''
                '|| nspname || '''::text,''
                '|| relname || '''::text
                , lpad(cast(region_cd as varchar), 2, ''0'')::text
                , period_cd::text' as sql_select
            from reg
            group by 
                nspname
                , relname
            having count(relname) = 2
            order by 
                nspname
                , relname
    )
    loop
        -- проверяем наличие предыдущей select и собираем схемы+объекты через union all
        if row_nr > 1 then  
            full_query := full_query || ' union all ';
        end if;
        -- собираем select
        full_query := full_query || table_rec.sql_select;  
        row_nr := row_nr + 1;
        -- добавляем данные в объект dev.sys_schema_region
        execute 'insert into dev.sys_schema_region '||table_rec.sql_select;
    end loop;


end $$;