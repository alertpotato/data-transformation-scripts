


	UPDATE dds.nsi_n016
	SET
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_n016_tmp) stg
	where nsi_n016.b_id = cast(stg.b_id as numeric) and nsi_n016.start_dt = cast(stg.start_dt as date)
;