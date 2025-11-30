


	UPDATE dds.nsi_n019
	SET
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_n019_tmp) stg
	where nsi_n019.b_id = cast(stg.b_id as numeric) and nsi_n019.start_dt = cast(stg.start_dt as date)
;