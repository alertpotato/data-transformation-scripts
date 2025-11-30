
	UPDATE dds.nsi_med_usl
	SET 
		update_dttm = now()
		, cd = coalesce(substr(cast(stg.cd as text),1,60 ),'')
		, name = coalesce(substr(cast(stg.name as text),1,800 ),'')
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_med_usl_tmp) stg
	where nsi_med_usl.b_id = cast(stg.b_id as numeric) and nsi_med_usl.start_dt = cast(stg.start_dt as date)
;