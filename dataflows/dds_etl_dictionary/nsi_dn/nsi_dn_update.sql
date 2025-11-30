
	UPDATE dds.nsi_dn
	SET 
		update_dttm = now()
--		, name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, end_dt = cast(stg.end_dt as date)
	from stage.nsi_dn_tmp stg
	where nsi_dn.name = substr(cast(stg.name as text),1,300 ) and nsi_dn.start_dt = cast(stg.start_dt as date)
;
