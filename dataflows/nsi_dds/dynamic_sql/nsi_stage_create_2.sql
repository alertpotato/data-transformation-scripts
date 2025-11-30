do $$
declare
	sql_txt text;
begin
select  'create table stage.{{ table_name }}  as
              select ' ||
              replace(replace(
     string_agg(
       coalesce(
       	txt_sql,  
       	case 
	          when mf.field_dds = 'id' then  't.id_dds "id"'
              when mf.ref_field_name is null then 't."' || mf.field_dds || '"'
              when mf.table_name = mf.ref_table_name then 'ttd_' || mf.field_dds ||  '.id_dds ' ||  mf.field_dds
              else 'ttd_' || mf.field_dds || '.id '  ||  mf.field_dds
              end
       ),
       ', ' order by  field_dds
     )
     || ', '
     ,'t."start_dt"',
     '
to_date(to_char( case when t."__duplicate" = true then t.start_dt else
coalesce(coalesce(lag(t.end_dt) over(partition by  t.b_id  order by t."start_dt")
,t."start_dt"),t.end_dt)end, ''yyyy-mm-dd''), ''yyyy-mm-dd'')
start_dt'), 't."end_dt"',

     'to_date(coalesce(to_char(lead(t."start_dt") over(partition by  t.b_id  order by t."start_dt"), ''yyyy-mm-dd''),''2099-01-01'')
, ''yyyy-mm-dd'') end_dt
')
     ||'t.__hash  
     from stage.t_{{ table_name }} t'
     || coalesce((select string_agg(s.sq, ' ') from (select  ' 
				left join ods_nsi.'|| replace((regexp_split_to_array(replace(replace(regexp_replace(
        (regexp_matches(pg_catalog.obj_description(pgc2.oid, 'pg_class'), '\(OID.*\)'))[1]
        , '\(OID\s*', 'rmz__'), ')', '__all'), '.', '_'), ', '))[1] ||  '__all', '__all__all', '__all')||'_ext'
        || ' tto_' || mf.field_dds || ' on tto_' || mf.field_dds || '.' 
           || (select field_ods from meta.map_fields_ods_dds mf2 where mf2.table_name = mf.ref_table_name
		    and (mf.start_dt <= now() and (mf.end_dt is null or mf.end_dt> now()))      
           and mf2.field_dds = mf.ref_field_name) || ' = t.' ||field_dds ||'  and to_date(to_char(tto_' || mf.field_dds || '."__start_date", ''yyyy-mm-dd''), ''yyyy-mm-dd'') <= t."start_dt" 
		and coalesce(tto_' || mf.field_dds || '."__end_date", to_date(''31.12.9999'', ''DD.MM.YYYY'')) > t."start_dt" 
		and tto_' || mf.field_dds || '."__duplicate" = false  ' || 
		case when mf.table_name = mf.ref_table_name then
			'left join stage.t_{{ table_name }} ttd_' || mf.field_dds || ' on ttd_' || mf.field_dds || '.src_id = tto_' || mf.field_dds || '.__id '
			else 
			'left join dds.' ||mf.ref_table_name ||' ttd_' || mf.field_dds || ' on ttd_' || mf.field_dds || '.src_id = tto_' || mf.field_dds || '.__id ' end sq
            from meta.map_fields_ods_dds mf           
        join information_schema.tables t2 on t2.table_name = mf.ref_table_name
        join pg_catalog.pg_class pgc2 ON t2.table_name = pgc2.relname
        join pg_namespace pn2 on pgc2.relnamespace = pn2.oid and t2.table_schema = pn2.nspname 
            where mf.table_name =   '{{ table_name }}'     and (mf.start_dt <= now() and (mf.end_dt is null or mf.end_dt> now()))           
            and mf.field_ods is not null and mf.field_dds is not null
            and mf.field_ods !='' and mf.field_dds !='' 
            and mf.ref_table_name is not null
            and t2.table_type='BASE TABLE' 
        AND t2.table_schema='dds') s), '') ||
              ' where (t."__duplicate" = false or t.idd is not null)
		and
to_timestamp(to_char(t."__update_date", ''yyyy-mm-dd hh24:mi:ss.ms''), ''yyyy-mm-dd hh24:mi:ss.ms'') >
to_timestamp(to_char((select nsi_max_timestamp 
from meta.nsi_last_update_date 
where nsi_table_name = ''{{ table_name }}''), ''yyyy-mm-dd hh24:mi:ss.ms''), ''yyyy-mm-dd hh24:mi:ss.ms'')'
into sql_txt
	  from meta.map_fields_ods_dds mf 
            where mf.table_name =   '{{ table_name }}' and field_ods is not null and field_dds is not null
            and field_ods !='' and field_dds !=''
           and (mf.start_dt <= now() and (mf.end_dt is null or mf.end_dt> now()));
	
	RAISE NOTICE ' %', sql_txt; 
	execute sql_txt;
end;
$$;