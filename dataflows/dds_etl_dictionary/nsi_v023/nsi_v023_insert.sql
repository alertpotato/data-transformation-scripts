

	insert into dds.nsi_v023
	select nextval('dds.nsi_v023_id_seq'::regclass)
		, cast(stg.local_flg as numeric)
		, coalesce(cast(stg.region_cd as numeric),-1)
		, stg.ump_id
		, substr(cast(stg.cd as text),1,20 )
		, substr(cast(stg.name as text),1,300 )
		, cast(stg.koef_z as numeric)
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now() 
	from stage.nsi_v023_tmp stg
		left join (select cd, ump_id, koef_z, start_dt from dds.nsi_v023) key 
				ON key.cd = substr(cast(stg.cd as text),1,20 ) and key.ump_id = stg.ump_id
					and key.koef_z = cast(stg.koef_z as numeric) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.cd is null
	


;