
	UPDATE dds.nsi_v001
	SET 
		update_dttm = now()
		, cd = coalesce(substr(cast(stg.cd as text),1,100 ),'')
		, name = coalesce(substr(cast(stg.name as text),1,800 ),'')
		, active_flg = coalesce(cast(stg.active_flg as numeric),-1)
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_v001_tmp) stg
	where nsi_v001.b_id = cast(stg.b_id as numeric) and nsi_v001.start_dt = cast(stg.start_dt as date)
;