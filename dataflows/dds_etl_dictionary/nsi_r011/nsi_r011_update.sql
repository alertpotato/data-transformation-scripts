
	UPDATE dds.nsi_r011
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_r011_tmp) stg
	where nsi_r011.cd = cast(stg.cd as numeric) and nsi_r011.start_dt = cast(stg.start_dt as date)
;