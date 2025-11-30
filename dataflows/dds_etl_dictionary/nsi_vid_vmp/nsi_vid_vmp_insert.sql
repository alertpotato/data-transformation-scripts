
	
insert into dds.nsi_vid_vmp 
	select nextval('dds.nsi_vid_vmp_id_seq'::regclass)
		, coalesce(cast(stg.b_id as numeric), -1)
		, stg.profile_mp_id --coalesce(cast(stg.profile_mp_id as numeric), -1)
		, stg.name_vid_vmp_id
		, stg.mkb10_id
		, stg.pac_model_vmp_id
		, stg.treatment_vmp_id
		, stg.method_vmp_id
		, coalesce(cast(stg.group_cd as numeric), -1)
		, coalesce(cast(stg.part_cd as numeric), -1)
		, cast(stg.finance as numeric)
		, cast(stg.sort_num as numeric)
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now() 
	from stage.nsi_vid_vmp_tmp stg
		left join (select b_id, start_dt from dds.nsi_vid_vmp) key ON  key.b_id = cast(stg.b_id as numeric) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.b_id is null
	
;

