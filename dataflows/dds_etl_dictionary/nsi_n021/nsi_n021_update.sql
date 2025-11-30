


    UPDATE dds.nsi_n021
	SET
		update_dttm = now()
        , cd = coalesce(substr(cast(stg.cd as text),1,10 ),'')
        , lekp_id = stg.lekp_id
        , end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_n021_tmp) stg
	where nsi_n021.b_id = substr(cast(stg.b_id as text),1,15 ) and nsi_n021.start_dt = cast(stg.start_dt as date)


;