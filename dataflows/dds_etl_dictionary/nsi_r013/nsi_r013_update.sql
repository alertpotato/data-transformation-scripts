
	UPDATE dds.nsi_r013
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_r013_tmp) stg
	where nsi_r013.cd = cast(stg.cd as numeric) and nsi_r013.start_dt = cast(stg.start_dt as date)
;