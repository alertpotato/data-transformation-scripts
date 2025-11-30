
	UPDATE dds.nsi_vid_vmp
	SET 
		update_dttm = now()
		, profile_mp_id = stg.profile_mp_id 
		, name_vid_vmp_id = stg.name_vid_vmp_id
		, mkb10_id = stg.mkb10_id
		, pac_model_vmp_id = stg.pac_model_vmp_id
		, treatment_vmp_id = stg.treatment_vmp_id
		, method_vmp_id = stg.method_vmp_id
		, group_cd = coalesce(cast(stg.group_cd as numeric), -1)
		, part_cd = coalesce(cast(stg.part_cd as numeric), -1)
		, finance = cast(stg.finance as numeric)
		, sort_num = cast(stg.sort_num as numeric)
		, end_dt = cast(stg.end_dt as date)
	from stage.nsi_vid_vmp_tmp stg
	where nsi_vid_vmp.b_id = cast(stg.b_id as numeric) and nsi_vid_vmp.start_dt = cast(stg.start_dt as date)

;
