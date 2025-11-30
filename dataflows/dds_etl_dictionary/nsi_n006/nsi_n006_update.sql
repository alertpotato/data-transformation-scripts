


	UPDATE dds.nsi_n006
	SET
		update_dttm = now()
        , ds_gr_id = stg.ds_gr_id
		, st_id = stg.st_id
		, t_id = stg.t_id
		, n_id = stg.n_id
		, m_id = stg.m_id
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_n006_tmp) stg
	where nsi_n006.b_id = cast(stg.b_id as numeric) and nsi_n006.start_dt = cast(stg.start_dt as date)
;