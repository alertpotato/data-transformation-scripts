

	

 
	insert into dds.nsi_v019
	select nextval('dds.nsi_v019_id_seq'::regclass)
		, coalesce(cast(stg.b_id as numeric),-1)
		, coalesce(substr(cast(stg.name as text),1,1000 ),'')
		, substr(cast(stg.diag as text),1,3000 )
		, substr(cast(stg.hvid_cd as text),1,12 )
		, cast(stg.hgr_num as numeric)
		, stg.modp_id
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now() 
	from stage.nsi_v019_tmp stg
		left join (select b_id, start_dt, modp_id, hvid_cd, hgr_num from dds.nsi_v019) key 
														ON key.b_id = cast(stg.b_id as numeric) 
															and key.start_dt = cast(stg.start_dt as date)
															and (key.modp_id = stg.modp_id 
																or (key.modp_id is null and stg.modp_id = -1)
																or (key.modp_id is null and stg.modp_id is null))
															and key.hvid_cd = substr(cast(stg.hvid_cd as text),1,12 )
															and (key.hgr_num = cast(stg.hgr_num as numeric) or (key.hgr_num is null and stg.hgr_num is null))
	WHERE key.b_id is null
	


;

