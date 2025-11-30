
UPDATE dds.nsi_oktmo
	SET 
		update_dttm = now()
		, k_number = substr(cast(stg.k_number as text),1,20 )
		, razdel_cd = coalesce(substr(cast(stg.razdel_cd as text),1,20 ),'')
		, name = coalesce(substr(cast(stg.name as text),1,500 ),'')
		, add_info = substr(cast(stg.add_info as text),1,300 )
		, descr = substr(cast(stg.descr as text),1,8000 )
		, status_cd = cast(stg.status_cd as numeric)
		, end_dt = cast(stg.end_dt as date)
	from stage.nsi_oktmo_tmp stg
	where nsi_oktmo.ter_cd = substr(cast(stg.ter_cd as text),1,20 ) 
		and nsi_oktmo.cd1 = substr(cast(stg.cd1 as text),1,20 ) and nsi_oktmo.cd2 = substr(cast(stg.cd2 as text),1,20 ) 
		and nsi_oktmo.cd3 = substr(cast(stg.cd3 as text),1,20 ) and nsi_oktmo.razdel_cd = substr(cast(stg.razdel_cd as text),1,20)
		and nsi_oktmo.start_dt = cast(stg.start_dt as date)
	
	;
