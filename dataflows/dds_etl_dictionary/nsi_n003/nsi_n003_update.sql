


	UPDATE dds.nsi_n003
	SET
		update_dttm = now()
        , ds_t_id = stg.ds_t_id
        , cd = coalesce(substr(cast(stg.cd as text),1,5 ),'')
        , name = coalesce(substr(cast(stg.name as text),1,500 ),'')
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_n003_tmp) stg
	where nsi_n003.b_id = cast(stg.b_id as numeric) and nsi_n003.start_dt = cast(stg.start_dt as date)
;