


	UPDATE dds.nsi_v026
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, ump_id = stg.ump_id
		, koef_z = cast(stg.koef_z as numeric)
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_v026_tmp) stg
	where nsi_v026.cd = substr(cast(stg.cd as text),1,4 ) and nsi_v026.ump_id = stg.ump_id and nsi_v026.start_dt = cast(stg.start_dt as date)
;
