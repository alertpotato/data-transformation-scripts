	select (select 'insert into ' || 'dds.{{ table_name }}('
|| string_agg('"' ||mf.field_dds, '", ' order by  field_dds)
    || '", insert_dttm, update_dttm, dict_code)
 select ' || string_agg('"' ||mf.field_dds, '", ' order by  field_dds)
    || '",  clock_timestamp(), clock_timestamp(), m.dict_code from stage.{{ table_name }}
 left join
(select row_number() over(partition by table_name) rn,table_name, urn dict_code from nds.ods_nsi.dictionary_metadata where table_name || ''_ext'' = ''{{ table_name_ods }}'' ) m
     on
    1=1 and m.rn = 1
	where id>(select coalesce(max(id), 0) from dds.{{ table_name }})'
    from meta.map_fields_ods_dds mf 
    where mf.table_name = '{{ table_name }}'  and mf.field_dds is not null
and field_ods is not null and (mf.start_dt <= now() and (mf.end_dt is null or mf.end_dt> now()))) sql_txt

	  from meta.map_fields_ods_dds mf
            where mf.table_name =   '{{ table_name }}' and field_ods is not null and field_dds is not null
            and field_ods !='' and field_dds !=''   and (mf.start_dt <= now() and (mf.end_dt is null or mf.end_dt> now())) and field_dds = 'id';