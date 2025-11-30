
	UPDATE dds.nsi_v020
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,1000 ),'')
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_v020_tmp) stg
	where nsi_v020.b_id = cast(stg.b_id as numeric) and nsi_v020.start_dt = cast(stg.start_dt as date)
;