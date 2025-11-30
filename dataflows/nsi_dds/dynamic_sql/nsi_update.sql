select (select
'update dds.{{ table_name }} t set ' ||
string_agg('"' ||mf.field_dds || '"=sub."' || mf.field_dds ,'", '  order by  field_dds)||'", "update_dttm" = sub."ts"
from( select ' || string_agg('"' ||mf.field_dds ||'"' ,', '  order by  field_dds) ||', clock_timestamp() ts, id
 from stage.{{ table_name }}
) sub
where t.id = sub.id /*and t.start_dt = sub.start_dt*/'
    from meta.map_fields_ods_dds mf 
    where mf.table_name = '{{ table_name }}'   and mf.field_dds is not null  and mf.field_dds != 'id'
and field_ods is not null and mf.field_dds != '' and field_ods != '' --and mf.field_dds not in ('id')
and (mf.start_dt <= now() and (mf.end_dt is null or mf.end_dt> now()))) sql_txt
	  from meta.map_fields_ods_dds mf 
            where mf.table_name =   '{{ table_name }}' and field_ods is not null and field_dds is not null
            and field_ods !='' and field_dds !=''   and (mf.start_dt <= now() and (mf.end_dt is null or mf.end_dt> now())) and field_dds = 'id';