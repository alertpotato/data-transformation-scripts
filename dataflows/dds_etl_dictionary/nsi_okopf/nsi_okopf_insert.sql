

	insert into dds.nsi_okopf 
	select	nextval('dds.nsi_okopf_id_seq'::regclass)
		, coalesce(substr(cast(stg.cd as text),1,20 ),'')
		, coalesce(substr(cast(stg.name as text),1,300 ),'')
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now()
	from stage.nsi_okopf_tmp stg
	left join (select cd, start_dt from dds.nsi_okopf) key ON key.cd = substr(cast(stg.cd as text),1,20) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.cd is null 

	


;
