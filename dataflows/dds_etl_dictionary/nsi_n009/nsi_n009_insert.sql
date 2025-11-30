

	insert into dds.nsi_n009
        select nextval('dds.nsi_n009_id_seq'::regclass)
             , coalesce(cast(stg.b_id as numeric),-1)
             ,stg.mrf_id
             ,stg.ds_mrf_id
             ,cast(stg.start_dt as date)
             ,cast(stg.end_dt as date)
             , now(), now() 
        from stage.nsi_n009_tmp stg
		left join (select b_id, start_dt from dds.nsi_n009) key ON key.b_id = cast(stg.b_id as numeric) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.b_id is null
;

