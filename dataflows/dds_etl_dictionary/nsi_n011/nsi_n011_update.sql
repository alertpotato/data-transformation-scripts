


    UPDATE dds.nsi_n011
	SET
		update_dttm = now()
        ,igh_id = stg.igh_id
        ,cd = coalesce(substr(cast(stg.cd as text),1,250 ),'')
        ,name = coalesce(substr(cast(stg.name as text),1,300 ),'')
        , end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_n011_tmp) stg
	where nsi_n011.b_id = cast(stg.b_id as numeric) and nsi_n011.start_dt = cast(stg.start_dt as date)


;