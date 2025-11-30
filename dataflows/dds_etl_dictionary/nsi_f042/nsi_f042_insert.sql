	insert into dds.nsi_f042 (id, cd, ekmp_id, n_expert_cd, oktmo_id, isk_id, start_dt, end_dt, insert_dttm, update_dttm)
	select nextval('dds.nsi_f042_id_seq'::regclass)
		,coalesce(substr(cast(stg.cd as text),1,20 ),'')
		,coalesce(substr(cast(stg.ekmp_id as text),1,20 ),'')
		,coalesce(substr(cast(stg.n_expert_cd as text),1,20 ),'')
		,coalesce(cast(stg.oktmo_id as numeric),-1)
		,cast(stg.isk_id as numeric)
		,cast(stg.start_dt as date)
		,cast(end_dt as date)
		, now()
		, now()
	from stage.nsi_f042_tmp stg
		left join (select ekmp_id,start_dt from dds.nsi_f042) key on key.ekmp_id=cast(stg.ekmp_id as text) and key.start_dt=cast(stg.start_dt as date)
	WHERE key.ekmp_id is null


;