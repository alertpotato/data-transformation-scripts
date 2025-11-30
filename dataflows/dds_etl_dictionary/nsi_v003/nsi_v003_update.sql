
	UPDATE dds.nsi_v003
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,350 ),'')
		, ierarh_id = case when stg.b_id is null then 0
						when par.id is null then -1
						else par.id end 
		, prim_flg = coalesce(cast(stg.prim_flg as numeric),-1)
		, end_dt = cast(stg.end_dt as date)
	from stage.nsi_v003_tmp as stg 
	left join (select id, b_id from stage.nsi_v003_tmp) par ON stg.ierarh_id = par.b_id 
	where nsi_v003.b_id = cast(stg.b_id as numeric) and nsi_v003.start_dt = cast(stg.start_dt as date)
;
