

	insert into dds.nsi_v033
	select nextval('dds.nsi_v033_id_seq'::regclass)
		, coalesce(substr(cast(stg.cd as text),1,20 ),'')
		, coalesce(cast(stg.schem_drug_group_id as numeric),-1)
		, substr(cast(stg.drug_cd as text),1,20 )
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now() 
	from stage.nsi_v033_tmp stg
		left join (select cd, start_dt from dds.nsi_v033) key ON  key.cd = cast(stg.cd as text) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.cd is null
	


;
