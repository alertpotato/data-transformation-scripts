


	UPDATE dds.nsi_v024
	SET 
		update_dttm = now()
		, local_flg = coalesce(cast(stg.local_flg as numeric),-1)
		, region_cd = coalesce(cast(stg.region_cd as numeric),-1)
		, name = coalesce(substr(cast(stg.name as text),1,500 ),'')
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_v024_tmp) stg
	where nsi_v024.cd = substr(cast(stg.cd as text),1,10 ) and nsi_v024.start_dt = cast(stg.start_dt as date)
;
