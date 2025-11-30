do $$
declare
	sql_txt text;
begin
	select  format('drop table if exists stage.%s', '{{ table_name }}') into sql_txt
	from meta.map_fields_ods_dds mf 
	where mf.table_name =   '{{ table_name }}' and field_ods is not null and field_dds is not null
		and field_ods !='' and field_dds !=''   and (mf.start_dt <= now() and (mf.end_dt is null or mf.end_dt> now()));
	
	RAISE NOTICE ' %', sql_txt; 
	execute sql_txt;
end;
$$;