
	UPDATE dds.nsi_q019
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,1000 ),'')
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_q019_tmp) stg
	where nsi_q019.cd = substr(cast(stg.cd as text),1,3 ) and nsi_q019.start_dt = cast(stg.start_dt as date)
;