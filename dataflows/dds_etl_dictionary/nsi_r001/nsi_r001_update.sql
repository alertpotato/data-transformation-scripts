
	UPDATE dds.nsi_r001
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_r001_tmp) stg
	where nsi_r001.cd = substr(cast(stg.cd as text),1,4 ) and nsi_r001.start_dt = cast(stg.start_dt as date)
;