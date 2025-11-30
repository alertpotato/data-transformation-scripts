
	UPDATE dds.nsi_address_type
	SET 
		update_dttm = now()
		, end_dt = cast(stg.end_dt as date)
	from stage.nsi_address_type_tmp stg
	where nsi_address_type.name = substr(cast(stg.name as text),1,300) and nsi_address_type.start_dt = cast(stg.start_dt as date)
;
