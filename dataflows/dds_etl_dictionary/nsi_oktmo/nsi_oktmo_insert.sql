
	insert into dds.nsi_oktmo 
		select nextval('dds.nsi_oktmo_id_seq'::regclass)
		, coalesce(substr(cast(stg.ter_cd as text),1,20 ),'')
		, coalesce(substr(cast(stg.cd1 as text),1,20 ),'')
		, coalesce(substr(cast(stg.cd2 as text),1,20 ),'')
		, coalesce(substr(cast(stg.cd3 as text),1,20 ),'')
		, substr(cast(stg.k_number as text),1,20 )
		, coalesce(substr(cast(stg.razdel_cd as text),1,20 ),'')
		, coalesce(substr(cast(stg.name as text),1,500 ),'')
		, substr(cast(stg.add_info as text),1,300 )
		, substr(cast(stg.descr as text),1,8000 )
		, cast(stg.status_cd as numeric)
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now()
	from stage.nsi_oktmo_tmp stg
		left join (select ter_cd, cd1, cd2, cd3, razdel_cd, start_dt from dds.nsi_oktmo) key 
										ON  key.ter_cd = substr(cast(stg.ter_cd as text),1,20 ) and key.cd1 = substr(cast(stg.cd1 as text),1,20 )
											and key.cd2 = substr(cast(stg.cd2 as text),1,20 ) and key.cd3 = substr(cast(stg.cd3 as text),1,20 )
											and key.razdel_cd = substr(cast(stg.razdel_cd as text),1,20) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.ter_cd is null
;

