

	insert into dds.nsi_r001 
	select nextval('dds.nsi_r001_id_seq'::regclass)
		, coalesce(substr(cast(stg.cd as text),1,4 ),'')
		, coalesce(substr(cast(stg.name as text),1,300 ),'')
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now() 
	from stage.nsi_r001_tmp stg
		left join (select cd, start_dt from dds.nsi_r001) key ON  key.cd = substr(cast(stg.cd as text),1,4 ) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.cd is null
	

;
