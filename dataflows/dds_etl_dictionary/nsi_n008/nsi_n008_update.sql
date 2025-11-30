
	UPDATE dds.nsi_n008
	SET 
		update_dttm = now()
		, mrf_id = stg.mrf_id
		, name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_n008_tmp) stg
	where nsi_n008.b_id = cast(stg.b_id as numeric) and nsi_n008.start_dt = cast(stg.start_dt as date)
;
