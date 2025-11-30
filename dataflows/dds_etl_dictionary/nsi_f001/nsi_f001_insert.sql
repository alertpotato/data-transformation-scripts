
	insert into dds.nsi_f001 
	select nextval('dds.nsi_f001_id_seq'::regclass)
		, substr(cast(stg.region_cd as text),1,3 )
		, coalesce(cast(stg.region_id as numeric),-1)
	     ,coalesce(cast(stg.okato_id as numeric),-1)
	     ,coalesce(substr(cast(stg.tf_ogrn as text),1,15 ),'')
	     ,coalesce(substr(cast(stg.name_tfk as text),1,300 ),'')
	     ,coalesce(substr(cast(stg.name_tfp as text),1,300 ),'')
	     ,cast(stg.start_dt as date)
	     ,cast(stg.end_dt as date)
	     , now(), now()
	from stage.nsi_f001_tmp stg
		left join (select region_cd, start_dt from dds.nsi_f001) key on key.region_cd = cast(stg.region_cd as text) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.region_cd is null
	

;
