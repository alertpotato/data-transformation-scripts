

	insert into dds.nsi_v030
	select nextval('dds.nsi_v030_id_seq'::regclass)
		, coalesce(substr(cast(stg.cd as text),1,20 ),'')
		, coalesce(substr(cast(stg.name as text),1,300 ),'')
		, coalesce(cast(stg.degree_severity_cd as numeric),-1)
		, substr(cast(stg.comment as text),1,2000 )
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now() 
	from stage.nsi_v030_tmp stg
		left join (select cd, start_dt from dds.nsi_v030) key ON  key.cd = cast(stg.cd as text) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.cd is null
	


;