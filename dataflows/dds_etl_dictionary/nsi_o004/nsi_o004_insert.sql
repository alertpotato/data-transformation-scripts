
insert into dds.nsi_o004
	select nextval('dds.nsi_o004_id_seq'::regclass)
		, coalesce(substr(cast(stg.cd as text),1,2 ),'')
		, coalesce(substr(cast(stg.name as text),1,500 ),'')
		, coalesce(substr(cast(stg.alg as text),1,120 ),'')
		, cast(stg.nomakt as numeric)
		, cast(stg.status as numeric)
		, cast(stg.utv_dt as date)
		, cast(stg.vved_dt as date)
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now() 
		from stage.nsi_o004_tmp stg
		left join (select cd, start_dt from dds.nsi_o004) key ON  key.cd = substr(cast(stg.cd as text),1,2 ) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.cd is null
;	