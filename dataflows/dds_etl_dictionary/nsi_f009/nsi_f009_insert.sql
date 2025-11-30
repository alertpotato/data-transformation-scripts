
	insert into dds.nsi_f009
	select nextval('dds.nsi_f009_id_seq'::regclass),
	       coalesce(substr(cast(stg.b_id as text),1,1 ),''),
	       coalesce(substr(cast(stg.name as text),1,300 ),''),
	       cast(stg.start_dt as date),
	       cast(stg.end_dt as date),
	       now(), now()
	from stage.nsi_f009_tmp stg
		left join (select b_id, start_dt from dds.nsi_f009) key on key.b_id=substr(cast(stg.b_id as text),1,1 ) and key.start_dt=cast(stg.start_dt as date)
	WHERE key.b_id is null
	

;
