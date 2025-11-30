	insert into dds.nsi_v001 
	select nextval('dds.nsi_v001_id_seq'::regclass)
		, coalesce(cast(stg.b_id as numeric),-1)
		, coalesce(substr(cast(stg.cd as text),1,100 ),'')
		, coalesce(substr(cast(stg.name as text),1,800 ),'')
		, coalesce(cast(stg.active_flg as numeric),-1)
		, cast(stg.start_dt as date)
		, cast(end_dt as date)
		, now(), now() 
	from stage.nsi_v001_tmp stg
		left join (select b_id, start_dt from dds.nsi_v001) key ON  key.b_id = cast(stg.b_id as numeric) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.b_id is null
	

;

