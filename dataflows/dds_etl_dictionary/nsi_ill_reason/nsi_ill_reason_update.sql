
	UPDATE dds.nsi_ill_reason
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, end_dt = cast(stg.end_dt as date)
	from stage.nsi_ill_reason_tmp stg
	where nsi_ill_reason.b_id = cast(stg.b_id as numeric) and nsi_ill_reason.start_dt = cast(stg.start_dt as date)
;
