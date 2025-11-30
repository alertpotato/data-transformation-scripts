

	insert into dds.nsi_v037
	select nextval('dds.nsi_v037_id_seq'::regclass)
		, stg.method_vmp_id 
		, coalesce(cast(stg.cd as numeric),-1)
		, coalesce(cast(stg.parameter_cd as numeric),-1)
		, substr(cast(stg.comment as text),1,2000 )
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now() 
	from stage.nsi_v037_tmp stg
	left join (select cd, start_dt from dds.nsi_v037) key 
							ON key.cd = cast(stg.cd as numeric) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.cd is null
;