

	insert into dds.nsi_v026
	select nextval('dds.nsi_v026_id_seq'::regclass)
		, coalesce(substr(cast(stg.cd as text),1,4 ),'')
		, coalesce(substr(cast(stg.name as text),1,300 ),'')
		, stg.ump_id
		, cast(stg.koef_z as numeric)
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now() 
	from stage.nsi_v026_tmp stg
		left join (select cd, ump_id, start_dt from dds.nsi_v026) key 
			ON key.cd = substr(cast(stg.cd as text),1,4) and key.ump_id = stg.ump_id and  key.start_dt = cast(stg.start_dt as date)
	WHERE key.cd is null
	


;
