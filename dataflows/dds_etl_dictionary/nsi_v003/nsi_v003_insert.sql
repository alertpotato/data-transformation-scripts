

	insert into dds.nsi_v003 
	select stg.id
		, coalesce(cast(stg.b_id as numeric),-1)
		, coalesce(substr(cast(stg.name as text),1,350 ),'')
		, case when stg.b_id is null then 0
				when par.id is null then -1
				else par.id end
		, coalesce(cast(stg.prim_flg as numeric),-1)
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now() 
	from stage.nsi_v003_tmp stg
		left join (select b_id, start_dt from dds.nsi_v003) key ON key.b_id = cast(stg.b_id as numeric) and key.start_dt = cast(stg.start_dt as date)
		left join (select id, b_id from stage.nsi_v003_tmp) par ON stg.ierarh_id = par.b_id 
	WHERE key.b_id is null
	
	


;
