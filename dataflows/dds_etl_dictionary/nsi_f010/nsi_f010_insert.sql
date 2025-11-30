
	insert into dds.nsi_f010
	select nextval('dds.nsi_f010_id_seq'::regclass),
	       coalesce(substr(cast(stg.region_cd as text),1,3 ),''),
	       cast(stg.okato_id as numeric),
	       cast(stg.okrug_cd as numeric),
	       coalesce(cast(stg.okrug_id as numeric),-1),
	       coalesce(substr(cast(stg.name as text),1,300 ),''),
	       cast(stg.start_dt as date),
	       cast(stg.end_dt as date),
	       now(), now()
	from stage.nsi_f010_tmp stg
	    left join (select region_cd, start_dt from dds.nsi_f010) key on key.region_cd=substr(cast(stg.region_cd as text),1,3 ) and key.start_dt=cast(stg.start_dt as date)
	WHERE key.region_cd is null
	

;
