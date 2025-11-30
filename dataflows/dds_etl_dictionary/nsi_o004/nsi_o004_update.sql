
	UPDATE dds.nsi_o004
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,500 ),'')
		, alg = coalesce(substr(cast(stg.alg as text),1,120 ),'')
		, nomakt = cast(stg.nomakt as numeric)
		, status = cast(stg.status as numeric)
		, utv_dt = cast(stg.utv_dt as date)
		, vved_dt = cast(stg.vved_dt as date)
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_o004_tmp) stg
	where nsi_o004.cd = substr(cast(stg.cd as text),1,2 ) and nsi_o004.start_dt = cast(stg.start_dt as date)
;