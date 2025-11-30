

	insert into dds.nsi_v024
	select nextval('dds.nsi_v024_id_seq'::regclass)
		, coalesce(cast(stg.local_flg as numeric),-1)
		, coalesce(cast(stg.region_cd as numeric),-1)
		, coalesce(substr(cast(stg.cd as text),1,10 ),'')
		, coalesce(substr(cast(stg.name as text),1,500 ),'')
		, cast(stg.start_dt as date)
		, cast(end_dt as date)
		, now(), now() 
	from stage.nsi_v024_tmp stg
		left join (select cd, start_dt from dds.nsi_v024) key on key.cd = substr(cast(stg.cd as text),1,10 ) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.cd is null
	


;

