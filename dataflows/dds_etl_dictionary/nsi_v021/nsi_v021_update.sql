
	UPDATE dds.nsi_v021
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,350 ),'')
		, postname = substr(cast(stg.postname as text),1,400 )
		, idpost_mz = substr(cast(stg.idpost_mz as text),1,4 )
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_v021_tmp) stg
	where nsi_v021.b_id = cast(stg.b_id as numeric) and nsi_v021.start_dt = cast(stg.start_dt as date)
;

