

	insert into dds.nsi_v016_dtrule --172 rows
	select nextval('dds.nsi_v016_dtrule_id_seq'::regclass)
		, coalesce(v16.id ,-1)
		, stg.dr_id 
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now()
	from stage.nsi_v016_dtrule_tmp as stg
	join dds.nsi_v016 as v16 
						ON v16.cd = substr(cast(stg.v16_kod as text),1,3) and v16.start_dt = cast(stg.v16_d_beg as date) and v16.end_dt = cast(stg.v16_d_end as date)
	left join (select id, dt_id, start_dt from dds.nsi_v016_dtrule) key 
						ON key.dt_id = v16.id and key.start_dt = cast(stg.start_dt as date)
	WHERE key.dt_id is null
	


;