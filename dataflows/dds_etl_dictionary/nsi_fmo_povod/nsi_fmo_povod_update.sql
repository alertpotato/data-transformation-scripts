
	UPDATE dds.nsi_fmo_povod
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, full_name = substr(cast(stg.full_name as text),1,600)
		, end_dt = cast(stg.end_dt as date)
	from stage.nsi_fmo_povod_tmp stg
	where nsi_fmo_povod.b_id = cast(stg.b_id as numeric) and nsi_fmo_povod.start_dt = cast(stg.start_dt as date)
;
