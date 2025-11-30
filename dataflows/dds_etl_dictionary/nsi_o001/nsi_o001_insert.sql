	

	
	insert into dds.nsi_o001 
	select nextval('dds.nsi_o001_id_seq'::regclass)
		, coalesce(substr(cast(stg.cd as text),1,3 ),'')
		, coalesce(substr(cast(stg.alpha2_cd as text),1,2 ),'')
		, coalesce(substr(cast(stg.alpha3_cd as text),1,3 ),'')
		, coalesce(substr(cast(stg.name as text),1,500 ),'')
		, substr(cast(stg.nomdescr as text),1,800 )
		, cast(stg.nomakt as numeric)
		, cast(stg.status as numeric)
		, cast(stg.utv_dt as date)
		, cast(stg.vved_dt as date)
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now() 
		from stage.nsi_o001_tmp stg
		left join (select cd, start_dt from dds.nsi_o001) key ON  key.cd = substr(cast(stg.cd as text),1,3 ) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.cd is null
;	