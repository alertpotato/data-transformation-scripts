
	UPDATE dds.nsi_okopf
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, end_dt = cast(stg.end_dt as date)
	from stage.nsi_okopf_tmp stg
	where nsi_okopf.cd = substr(cast(stg.cd as text),1,20) and nsi_okopf.start_dt = cast(stg.start_dt as date);
