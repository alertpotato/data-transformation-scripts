
	insert into dds.nsi_f014
	select nextval('dds.nsi_f014_id_seq'::regclass),
	       coalesce(cast(stg.cd as numeric),-1),
	       cast(stg.vid_id as numeric),
	       coalesce(substr(cast(stg.name as text),1,1000 ),''),
	       substr(cast(stg.osn as text),1,20 ),
	       substr(cast(stg.comment as text),1,100 ),
	       substr(cast(stg.pg_cd as text),1,20 ),
		cast(stg.start_dt as date),
		cast(stg.end_dt as date),
		now(), now() 
	from stage.nsi_f014_tmp stg
		left join (select cd,start_dt from dds.nsi_f014) key on key.cd=cast(stg.cd as numeric) and key.start_dt=cast(stg.start_dt as date)
	WHERE key.cd is null
	

;
