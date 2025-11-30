

	UPDATE dds.nsi_o002
	SET 
		update_dttm = now()
		, cd_1 = coalesce(substr(cast(stg.cd_1 as text),1,3 ),'')
		, cd_2 = coalesce(substr(cast(stg.cd_2 as text),1,3 ),'')
		, cd_3 = coalesce(substr(cast(stg.cd_3 as text),1,3 ),'')
		, razdel_cd = coalesce(substr(cast(stg.razdel_cd as text),1,1 ),'')
		, name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, centrum = substr(cast(stg.centrum as text),1,80 )
		, nomdescr = substr(cast(stg.nomdescr as text),1,800 )
		, nomakt = cast(stg.nomakt as numeric)
		, status = cast(stg.status as numeric)
		, utv_dt = cast(stg.utv_dt as date)
		, vved_dt = cast(stg.vved_dt as date)
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_o002_tmp) stg
	where nsi_o002.ter_cd = substr(cast(stg.ter_cd as text),1,2 ) 
		and nsi_o002.cd_1 = substr(cast(stg.cd_1 as text),1,3 ) and nsi_o002.cd_2 = substr(cast(stg.cd_2 as text),1,3 ) 
		and nsi_o002.cd_3 = substr(cast(stg.cd_3 as text),1,3 ) and nsi_o002.razdel_cd = substr(cast(stg.razdel_cd as text),1,1)
		and nsi_o002.start_dt = cast(stg.start_dt as date)
;
