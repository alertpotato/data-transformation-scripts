
insert into dds.nsi_q019 
	select nextval('dds.nsi_q019_id_seq'::regclass)
		, coalesce(substr(cast(stg.cd as text),1,3 ),'')
		, coalesce(substr(cast(stg.name as text),1,1000 ),'')
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now() 
	from stage.nsi_q019_tmp stg
		left join (select cd, start_dt from dds.nsi_q019) key ON  key.cd = substr(cast(stg.cd as text),1,3 ) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.cd is null
;
