	

	
	insert into dds.nsi_o003 
	select nextval('dds.nsi_o003_id_seq'::regclass)
		, coalesce(substr(cast(stg.cd as text),1,8 ),'')
		, coalesce(substr(cast(stg.name as text),1,500 ),'')
		, coalesce(substr(cast(stg.razdel_cd as text),1,1 ),'')
		, coalesce(substr(cast(stg.prazdel_cd as text),1,2 ),'')
		, substr(cast(stg.nomdescr as text),1,800 )
		, cast(stg.nomakt as numeric)
		, cast(stg.status as numeric)
		, cast(stg.utv_dt as date)
		, cast(stg.vved_dt as date)
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now()
		from stage.nsi_o003_tmp stg
		left join (select id, razdel_cd, cd, start_dt from dds.nsi_o003) key 
									ON  key.cd = coalesce(substr(cast(stg.cd as text),1,8 ), '') 
										and key.razdel_cd = substr(cast(stg.razdel_cd as text),1,1 )
										and key.start_dt = cast(stg.start_dt as date)
	WHERE key.id is null
;
	