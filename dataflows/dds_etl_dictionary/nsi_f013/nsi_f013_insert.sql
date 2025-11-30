	insert into dds.nsi_f013
	select nextval('dds.nsi_f013_id_seq'::regclass),
		coalesce(cast(stg.smo_id as numeric),-1),
		coalesce(substr(cast(stg.cd as text),1,3 ),''),
		coalesce(substr(cast(stg.address as text),1,300 ),''),
		coalesce(substr(cast(stg.phone as text),1,40 ),''),
		cast(stg.start_dt as date),
		cast(stg.end_dt as date),
		now(), now()
	from stage.nsi_f013_tmp stg
		left join (select smo_id,start_dt from dds.nsi_f013) key on key.smo_id=cast(stg.smo_id as numeric) and key.start_dt=cast(stg.start_dt as date)
	WHERE key.smo_id is null
	

;
