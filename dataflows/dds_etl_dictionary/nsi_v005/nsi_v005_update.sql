
	UPDATE dds.nsi_v005
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_v005_tmp) stg
	where nsi_v005.b_id = cast(stg.b_id as numeric) and nsi_v005.start_dt = cast(stg.start_dt as date)
;