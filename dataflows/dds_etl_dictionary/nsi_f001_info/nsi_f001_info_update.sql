
	UPDATE dds.nsi_f001_info  
	SET 
		update_dttm = now()
		, tfoms_id = coalesce(cast(stg.tfoms_id as numeric),-1)
		, "INDEX" = substr(cast(stg.INDEX as text),1,6 )
		, address = coalesce(substr(cast(stg.address as text),1,500 ),'')
		, fam_dir = coalesce(substr(cast(stg.fam_dir as text),1,120 ),'')
		, im_dir = coalesce(substr(cast(stg.im_dir as text),1,120 ),'')
		, ot_dir = substr(cast(stg.ot_dir as text),1,120 )
		, phone = coalesce(substr(cast(stg.phone as text),1,40 ),'')
		, fax = coalesce(substr(cast(stg.fax as text),1,40 ),'')
		, hot_line = coalesce(substr(cast(stg.hot_line as text),1,40 ),'')
		, e_mail = coalesce(substr(cast(stg.e_mail as text),1,50 ),'')
		, kf_tf = coalesce(cast(stg.kf_tf as numeric),-1)
		, www = substr(cast(stg.www as text),1,100 )
		, end_dt = cast(stg.end_dt as date)
	from stage.nsi_f001_info_tmp stg
	where nsi_f001_info.region_cd = substr(cast(stg.region_cd as text),1,3 ) and nsi_f001_info.start_dt = cast(stg.start_dt as date)
;

