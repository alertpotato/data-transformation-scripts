
	UPDATE dds.nsi_f030  
	SET 
		update_dttm = now()
		, oktmo_id = stg.oktmo_id
/*		, uniq_cd = coalesce(substr(cast(stg.uniq_cd as text),1,20 ),'')
		, reg_cd = coalesce(substr(cast(stg.reg_cd as text),1,20 ),'')
		, mo_cd = coalesce(substr(cast(stg.mo_cd as text),1,6 ),'')  */
		, nam_mop = substr(cast(stg.nam_mop as text),1,1000 )
		, nam_mok = coalesce(substr(cast(stg.nam_mok as text),1,300 ),'')
		, inn = substr(cast(stg.inn as text),1,12 )
		, kpp = substr(cast(stg.kpp as text),1,9 )
		, ogrn = substr(cast(stg.ogrn as text),1,15 )
		, frmo_oid = substr(cast(stg.frmo_oid as text),1,64 )
		, is_osp_flg = case when stg.is_osp_flg = 'да' then 1 else 0 end
		, activity_type_name = substr(cast(stg.activity_type_name as text),1,800 )
		, okopf_id = stg.okopf_id 
		, okfs_id = stg.okfs_id
		, founder_name = substr(cast(stg.founder_name as text),1,800 )
		, addr_j = substr(cast(stg.addr_j as text),1,800 )
		, address_guid = substr(cast(stg.address_guid as text),1,64 )
		, phone1 = substr(cast(stg.phone1 as text),1,20 )
		, e_mail1 = substr(cast(stg.e_mail1 as text),1,254 )
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_f030_tmp) stg
	where nsi_f030.uniq_cd = stg.uniq_cd::text  and  nsi_f030.reg_cd = coalesce(substr(cast(stg.reg_cd as text),1,20 ),'')  and  nsi_f030.mo_cd = stg.mo_cd::text
			and nsi_f030.start_dt = cast(stg.start_dt as date)
	
;
