


	UPDATE dds.nsi_v018
	SET 
		update_dttm = now()
		, cd = coalesce(substr(cast(stg.cd as text),1,12 ),'')
		, name = coalesce(substr(cast(stg.name as text),1,1000 ),'')
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_v018_tmp) stg
	where nsi_v018.cd = substr(cast(stg.cd as text),1,12 ) and nsi_v018.start_dt = cast(stg.start_dt as date)
;
