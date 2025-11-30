
	UPDATE dds.nsi_f030_podr  
	SET 
		update_dttm = now()
		, address = substr(cast(stg.address as text),1,800 )
		, address_guid = substr(cast(stg.address_guid as text),1,64 )
		, full_name = substr(cast(stg.full_name as text),1,800 )
		, frmo_oid = substr(cast(stg.frmo_oid as text),1,64 )
		, vid_name = substr(cast(stg.vid_name as text),1,800 )
		, usl_name = substr(cast(stg.usl_name as text),1,800 )
		, prof_name = substr(cast(stg.prof_name as text),1,800 )
		, phone_number = substr(cast(stg.phone_number as text),1,20 )
		, out_reason = substr(cast(stg.out_reason as text),1,300 )
		, end_dt = cast(stg.end_dt as date)
	from stage.nsi_f030_podr_tmp stg
	where nsi_f030_podr.uniq_cd = cast(stg.uniq_cd as text) and nsi_f030_podr.reg_cd = coalesce(substr(cast(stg.reg_cd as text),1,20 ),'') 
		 and nsi_f030_podr.start_dt = cast(stg.start_dt as date)
;
