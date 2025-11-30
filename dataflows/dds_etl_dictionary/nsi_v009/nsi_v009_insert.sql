

	insert into dds.nsi_v009
	select nextval('dds.nsi_v009_id_seq'::regclass)
		, coalesce(cast(stg.b_id as numeric),-1)
		, coalesce(substr(cast(stg.name as text),1,300 ),'')
		, stg.dl_uslov_id
		, cast(stg.start_dt as date)
		, cast(end_dt as date)
		, now(), now() 
	from stage.nsi_v009_tmp stg
		left join (select b_id, start_dt from dds.nsi_v009) key ON  key.b_id = cast(stg.b_id as numeric) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.b_id is null
	


;
