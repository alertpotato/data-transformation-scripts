
	UPDATE dds.nsi_okfs
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, end_dt = cast(stg.end_dt as date)
	from stage.nsi_okfs_tmp stg
	where nsi_okfs.cd = substr(cast(stg.cd as text),1,20) and nsi_okfs.start_dt = cast(stg.start_dt as date)
;
