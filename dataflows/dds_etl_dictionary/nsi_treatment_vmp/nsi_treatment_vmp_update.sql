
	UPDATE dds.nsi_treatment_vmp -- rmz...620
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,800 ),'')
		, end_dt = cast(stg.end_dt as date)
	from stage.nsi_treatment_vmp_tmp stg
	where nsi_treatment_vmp.b_id = cast(stg.b_id as numeric) and nsi_treatment_vmp.start_dt = cast(stg.start_dt as date)
;
