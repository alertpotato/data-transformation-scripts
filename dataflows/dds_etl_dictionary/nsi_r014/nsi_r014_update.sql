
	UPDATE dds.nsi_r014
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_r014_tmp) stg
	where nsi_r014.cd = cast(stg.cd as numeric) and nsi_r014.start_dt = cast(stg.start_dt as date)
;