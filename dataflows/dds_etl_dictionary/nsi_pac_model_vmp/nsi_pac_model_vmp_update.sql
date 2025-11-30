
	UPDATE dds.nsi_pac_model_vmp  -- rmz...360
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,800 ),'')
		, razdel_cd = cast(stg.razdel_cd as numeric)
		, end_dt = cast(stg.end_dt as date)
	from stage.nsi_pac_model_vmp_tmp stg
	where nsi_pac_model_vmp.b_id = cast(stg.b_id as numeric) and nsi_pac_model_vmp.start_dt = cast(stg.start_dt as date)
;
