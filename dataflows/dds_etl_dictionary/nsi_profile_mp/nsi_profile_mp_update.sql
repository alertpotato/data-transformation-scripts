
	UPDATE dds.nsi_profile_mp -- rmz...1119
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,800 ),'')
		, end_dt = cast(stg.end_dt as date)
	from stage.nsi_profile_mp_tmp stg
	where nsi_profile_mp.b_id = cast(stg.b_id as numeric) and nsi_profile_mp.start_dt = cast(stg.start_dt as date)
;
