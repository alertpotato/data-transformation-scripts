


	UPDATE dds.nsi_n010
	SET
		update_dttm = now()
        , cd = coalesce(substr(cast(stg.cd as text),1,300 ),'')
		, name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_n010_tmp) stg
	where nsi_n010.b_id = cast(stg.b_id as numeric) and nsi_n010.start_dt = cast(stg.start_dt as date)
;