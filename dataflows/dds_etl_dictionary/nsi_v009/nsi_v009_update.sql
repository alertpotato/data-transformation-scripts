
	UPDATE dds.nsi_v009
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, dl_uslov_id = stg.dl_uslov_id
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_v009_tmp) stg
	where nsi_v009.b_id = cast(stg.b_id as numeric) and nsi_v009.start_dt = cast(stg.start_dt as date)
;
