


	UPDATE dds.nsi_v023
	SET 
		update_dttm = now()
		, local_flg = cast(stg.local_flg as numeric)
		, region_cd = coalesce(cast(stg.region_cd as numeric),-1)
		, ump_id = stg.ump_id
		, name = substr(cast(stg.name as text),1,300 )
		, koef_z = cast(stg.koef_z as numeric)
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_v023_tmp) stg
	where nsi_v023.cd = substr(cast(stg.cd as text),1,20 ) and nsi_v023.ump_id = stg.ump_id
		and nsi_v023.koef_z = cast(stg.koef_z as numeric) and nsi_v023.start_dt = cast(stg.start_dt as date)
	
	;
