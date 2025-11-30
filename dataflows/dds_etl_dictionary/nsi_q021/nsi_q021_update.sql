
	UPDATE dds.nsi_q021
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,1000 ),'')
		, comment = substr(cast(stg.comment as text),1,1000 )
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_q021_tmp) stg
	where nsi_q021.b_id = substr(cast(stg.b_id as text),1,1 ) and nsi_q021.start_dt = cast(stg.start_dt as date)
;