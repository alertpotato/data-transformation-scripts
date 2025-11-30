

	insert into dds.nsi_v017
	select nextval('dds.nsi_v017_id_seq'::regclass)
		, coalesce(cast(stg.b_id as numeric),-1)
		, coalesce(substr(cast(stg.name as text),1,300 ),'')
		, cast(stg.start_dt as date)
		, cast(end_dt as date)
		, now(), now() 
	from stage.nsi_v017_tmp stg
		left join (select b_id, start_dt from dds.nsi_v017) key ON  key.b_id = cast(stg.b_id as numeric) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.b_id is null
	


;

