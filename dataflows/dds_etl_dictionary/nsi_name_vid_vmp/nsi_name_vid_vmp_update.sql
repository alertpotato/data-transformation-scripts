
	UPDATE dds.nsi_name_vid_vmp  -- rmz...359
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,800 ),'')
		, razdel_cd = coalesce(cast(stg.razdel_cd as numeric), -1)
		, end_dt = cast(stg.end_dt as date)
	from stage.nsi_name_vid_vmp_tmp stg
	where nsi_name_vid_vmp.b_id = cast(stg.b_id as numeric) and nsi_name_vid_vmp.start_dt = cast(stg.start_dt as date)
;
