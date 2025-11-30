
	UPDATE dds.nsi_o001
	SET 
		update_dttm = now()
		, alpha2_cd = coalesce(substr(cast(stg.alpha2_cd as text),1,2 ),'')
		, alpha3_cd = coalesce(substr(cast(stg.alpha3_cd as text),1,3 ),'')
		, name = coalesce(substr(cast(stg.name as text),1,500 ),'')
		, nomdescr = substr(cast(stg.nomdescr as text),1,800 )
		, nomakt = cast(stg.nomakt as numeric)
		, status = cast(stg.status as numeric)
		, utv_dt = cast(stg.utv_dt as date)
		, vved_dt = cast(stg.vved_dt as date)
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_o001_tmp) stg
	where nsi_o001.cd = substr(cast(stg.cd as text),1,3 ) and nsi_o001.start_dt = cast(stg.start_dt as date)
;