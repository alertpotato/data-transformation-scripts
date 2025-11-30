


	UPDATE dds.nsi_v025
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_v025_tmp) stg
	where nsi_v025.cd = substr(cast(stg.cd as text),1,3) and nsi_v025.start_dt = cast(stg.start_dt as date)
;
