
	UPDATE dds.nsi_o003
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,500 ),'')
		, prazdel_cd = coalesce(substr(cast(stg.prazdel_cd as text),1,2 ),'')
		, nomdescr = substr(cast(stg.nomdescr as text),1,800 )
		, nomakt = cast(stg.nomakt as numeric)
		, status = cast(stg.status as numeric)
		, utv_dt = cast(stg.utv_dt as date)
		, vved_dt = cast(stg.vved_dt as date)
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_o003_tmp) stg
	where nsi_o003.razdel_cd = substr(cast(stg.razdel_cd as text),1,1 ) 
		and nsi_o003.cd = coalesce(substr(cast(stg.cd as text),1,8 ), '')   
		and nsi_o003.start_dt = cast(stg.start_dt as date)
	;