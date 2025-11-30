

	insert into dds.nsi_n006
        select nextval('dds.nsi_n006_id_seq'::regclass)
			, coalesce(cast(stg.b_id as numeric),-1)
			, stg.ds_gr_id
			, stg.st_id
			, stg.t_id
			, stg.n_id
			, stg.m_id
            , cast(stg.start_dt as date)
            , cast(stg.end_dt as date)
            , now(), now()
        from stage.nsi_n006_tmp stg
		left join (select b_id, start_dt from dds.nsi_n006) key ON key.b_id = cast(stg.b_id as numeric) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.b_id is null
;

