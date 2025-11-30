


	UPDATE dds.nsi_n012
	SET
		update_dttm = now()
        , igh_id = stg.igh_id
        , ds_igh_id = stg.ds_igh_id
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_n012_tmp) stg
	where nsi_n012.b_id = cast(stg.b_id as numeric) and nsi_n012.start_dt = cast(stg.start_dt as date)


;