

	insert into dds.nsi_v016 
	select nextval('dds.nsi_v016_id_seq'::regclass)
		, coalesce(substr(cast(stg.cd as text),1,3 ),'')
		, coalesce(substr(cast(stg.name as text),1,300 ),'')
		, cast(stg.start_dt as date)
		, cast(end_dt as date)
		, now(), now() 
	from stage.nsi_v016_tmp stg
		left join (select id, cd, start_dt from dds.nsi_v016) key on key.cd = substr(cast(stg.cd as text),1,3 ) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.cd is null
	


;
