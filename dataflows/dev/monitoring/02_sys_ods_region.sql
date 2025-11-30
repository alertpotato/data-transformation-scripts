
--Заполнение таблиц данными по статистике загрузки счетов с ODS


do $$
declare
    full_query  text := '';
    table_rec   record;
    row_nr      integer := 1;
begin
    for table_rec in (
             -- собираем объекты со схем(ods_регион_new)
            with reg as (
                select distinct 
                    n.nspname 
                    , c.relname
                    , a.attname
                    , substring(n.nspname, 5, 2) as reg_cd 
                from pg_class c
                inner join pg_attribute a on c.oid = a.attrelid
                left join pg_catalog.pg_namespace n on n.oid = c.relnamespace
                where 1 = 1
                    and c.oid not in (select parchildrelid from pg_catalog.pg_partition_rule)
                    and c.relkind in ('r')
                    and nspname like 'ods_%_new' 
                    and nspname not in ('ods_999_new')
                    and relname in ('zl_list_zglv')
                    and a.attname in ('zglv_filename')
                )
            select 
                nspname as table_schema
                , relname as table_name
                , ' select '''|| nspname || '''::text as table_schema,'''|| relname || '''::text as table_name, 
                '''|| reg_cd || '''::text as region_cd, ''20''|| substring(zglv_filename from ''_(.{4})'') as period_cd'
                ' from '|| nspname || '.'|| relname ||'' 
                ' group by ''
                '|| nspname || '''::text,''
                '|| relname || '''::text, '''|| reg_cd || '''::text
                , ''20''|| substring(zglv_filename from ''_(.{4})'')' as sql_select
            from reg
            group by 
                nspname
                , relname
                , reg_cd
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