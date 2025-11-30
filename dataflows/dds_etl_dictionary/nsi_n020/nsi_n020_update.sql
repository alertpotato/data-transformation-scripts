


	UPDATE dds.nsi_n020
	SET
		update_dttm = now()
        , name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_n020_tmp) stg
	where nsi_n020.cd = substr(cast(stg.cd as text),1,6 ) and nsi_n020.start_dt = cast(stg.start_dt as date)


;