

	insert into dds.nsi_r007 
	select nextval('dds.nsi_r007_id_seq'::regclass)
		, coalesce(cast(stg.cd as numeric),-1)
		, coalesce(substr(cast(stg.name as text),1,300 ),'')
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now() 
	from stage.nsi_r007_tmp stg
		left join (select cd, start_dt from dds.nsi_r007) key ON  key.cd = cast(stg.cd as numeric) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.cd is null
	

;
