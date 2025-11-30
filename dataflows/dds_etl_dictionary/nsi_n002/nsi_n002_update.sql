


	UPDATE dds.nsi_n002
	SET
		update_dttm = now()
		, cd = coalesce(substr(cast(stg.cd as text),1,5 ),'')
		, ds_st_id = stg.ds_st_id
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_n002_tmp) stg
	where nsi_n002.b_id = cast(stg.b_id as numeric) and nsi_n002.start_dt = cast(stg.start_dt as date)
;