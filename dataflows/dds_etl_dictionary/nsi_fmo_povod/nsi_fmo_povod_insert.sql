



	insert into dds.nsi_fmo_povod 
		select nextval('dds.nsi_fmo_povod_id_seq'::regclass)
		, coalesce(cast(stg.b_id as numeric),-1)
		, coalesce(substr(cast(stg.name as text),1,300 ),'')
		, substr(cast(stg.full_name as text),1,600)
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now()
	from stage.nsi_fmo_povod_tmp stg
	left join (select b_id, start_dt from dds.nsi_fmo_povod) key ON key.b_id = stg.b_id and key.start_dt = cast(stg.start_dt as date)
		WHERE key.b_id is null



;