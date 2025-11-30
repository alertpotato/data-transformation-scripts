drop table if exists stage.t_{{ table_name }};

do $$
declare
	sql_txt text;
	p_table_ods text;
	p_table_dds text;
begin	
	p_table_ods := '{{ tab_oid }}';
	p_table_dds := '{{ table_name }}';

	select 'create  table stage.t_'||p_table_dds||' as   
select ttd2.id idd,t."__update_date",
coalesce(ttd2.id, nextval(''dds.' || p_table_dds||'_seq''::regclass)) id_dds,
'||  string_agg('t."' ||mf.field_ods ||'" "'||mf.field_dds, '", '  order by  field_dds ) ||'"  , t.__hash, t.__duplicate
from ods_nsi.'|| p_table_ods||' t 
left join dds.'||p_table_dds ||' ttd2 on  ttd2.b_id = t.'|| (

select field_ods from meta.map_fields_ods_dds mfod where 
table_name = p_table_dds and
field_dds = 'b_id' and end_dt is  null or end_dt> now() limit 1

 )||' and ttd2.src_version = t."__version"
where (t."__duplicate" = false or ttd2.id is not null)'
into sql_txt from meta.map_fields_ods_dds mf where mf.table_name = p_table_dds
and (mf.start_dt <= now() and (mf.end_dt is null or mf.end_dt> now()));

	RAISE NOTICE ' %', sql_txt; 
	execute sql_txt;
end;
$$;