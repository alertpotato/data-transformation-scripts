
insert into dds.nsi_q017 
	select nextval('dds.nsi_q017_id_seq'::regclass)
		, coalesce(substr(cast(stg.b_id as text),1,4 ),'')
		, coalesce(substr(cast(stg.name as text),1,800 ),'')
		, substr(cast(stg.comment as text),1,800 )
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now() 
	from stage.nsi_q017_tmp stg
		left join (select b_id, start_dt from dds.nsi_q017) key ON  key.b_id = substr(cast(stg.b_id as text),1,4 ) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.b_id is null
;

