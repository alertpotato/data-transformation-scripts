
	UPDATE dds.nsi_q017
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,800 ),'')
		, comment = substr(cast(stg.comment as text),1,800 )
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_q017_tmp) stg
	where nsi_q017.b_id = substr(cast(stg.b_id as text),1,4 ) and nsi_q017.start_dt = cast(stg.start_dt as date)
;