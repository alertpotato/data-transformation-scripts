

	insert into dds.nsi_v036
	select nextval('dds.nsi_v036_id_seq'::regclass)
		, stg.usl_id
		, coalesce(substr(cast(stg.cd as text),1,20 ),'')
		, coalesce(cast(stg.parameter_cd as numeric),-1)
		, substr(cast(stg.comment as text),1,2000 )
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now() 
	from stage.nsi_v036_tmp stg
	left join (select cd, start_dt from dds.nsi_v036) key 
							ON key.cd = substr(cast(stg.cd as text),1,20 ) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.cd is null
;

