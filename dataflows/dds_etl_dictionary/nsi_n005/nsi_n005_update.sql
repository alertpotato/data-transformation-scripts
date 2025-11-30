


	UPDATE dds.nsi_n005
	SET
		update_dttm = now()
        , ds_m_id = stg.ds_m_id
        , cd = coalesce(substr(cast(stg.cd as text),1,5 ),'')
        , name = coalesce(substr(cast(stg.name as text),1,500 ),'')
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_n005_tmp) stg
	where nsi_n005.b_id = cast(stg.b_id as numeric) and nsi_n005.start_dt = cast(stg.start_dt as date)
;