

	insert into dds.nsi_med_usl
	select nextval('dds.nsi_med_usl_id_seq'::regclass)
		, coalesce(cast(stg.b_id as numeric),-1)
		, coalesce(substr(cast(stg.cd as text),1,60 ),'')
		, coalesce(substr(cast(stg.name as text),1,800 ),'')
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now() 
	from stage.nsi_med_usl_tmp stg
	left join (select b_id, cd, start_dt from dds.nsi_med_usl) key 
							ON key.b_id = cast(stg.b_id as numeric) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.b_id is null

	


;

