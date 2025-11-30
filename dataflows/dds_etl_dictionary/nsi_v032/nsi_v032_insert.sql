

	insert into dds.nsi_v032
	select nextval('dds.nsi_v032_id_seq'::regclass)
		, coalesce(substr(cast(stg.cd as text),1,20 ),'')
		, coalesce(substr(cast(stg.name as text),1,1000 ),'')
		, coalesce(cast(stg.schem_id as numeric),-1)
		, coalesce(cast(stg.drug_group_id as numeric),-1)
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now() 
	from stage.nsi_v032_tmp stg
		left join (select cd, start_dt from dds.nsi_v032) key ON  key.cd = cast(stg.cd as text) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.cd is null
	


;

