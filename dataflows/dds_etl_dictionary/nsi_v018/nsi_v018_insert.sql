

	insert into dds.nsi_v018
	select nextval('dds.nsi_v018_id_seq'::regclass)
		, coalesce(substr(cast(stg.cd as text),1,12 ),'')
		, coalesce(substr(cast(stg.name as text),1,1000 ),'')
		, cast(stg.start_dt as date)
		, cast(end_dt as date)
		, now(), now() 
	from stage.nsi_v018_tmp stg
		left join (select cd, start_dt from dds.nsi_v018) key on key.cd = substr(cast(stg.cd as text),1,12 ) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.cd is null
	


;

