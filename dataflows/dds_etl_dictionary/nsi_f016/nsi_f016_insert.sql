
	insert into dds.nsi_f016
	select nextval('dds.nsi_f016_id_seq'::regclass),
	       coalesce(substr(cast(stg.cd as text),1,15 ),''),
	       coalesce(substr(cast(stg.name as text),1,1000 ),''),
		cast(stg.start_dt as date),
		cast(stg.end_dt as date),
		now(), now() 
	from stage.nsi_f016_tmp stg
		left join (select cd, start_dt from dds.nsi_f016) key on key.cd=substr(cast(stg.cd as text),1,15 ) and key.start_dt=cast(stg.start_dt as date)
	WHERE key.cd is null
	

;
