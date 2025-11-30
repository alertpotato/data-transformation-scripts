
	UPDATE dds.nsi_f001_mtr  
	SET 
		update_dttm = now()
		, bic = coalesce(substr(cast(stg.bic as text),1,9 ),'')
		, inn = coalesce(substr(cast(stg.inn as text),1,10 ),'')
		, kpp = coalesce(substr(cast(stg.kpp as text),1,9 ),'')
		, kbk = coalesce(cast(stg.kbk as numeric),-1)
		, oktmo = coalesce(substr(cast(stg.oktmo as text),1,8 ),'')
		, l_naim = coalesce(substr(cast(stg.l_naim as text),1,300 ),'')
		, l_b = coalesce(substr(cast(stg.l_b as text),1,300 ),'')
		, l_rs = coalesce(substr(cast(stg.l_rs as text),1,20 ),'')
		, t_naim = coalesce(substr(cast(stg.t_naim as text),1,300 ),'')
		, t_b = coalesce(substr(cast(stg.t_b as text),1,300 ),'')
		, t_rs = coalesce(substr(cast(stg.t_rs as text),1,20 ),'')
		, end_dt = cast(stg.end_dt as date)
	from stage.nsi_f001_mtr_tmp stg
	where nsi_f001_mtr.region_cd = substr(cast(stg.region_cd as text),1,3 ) and nsi_f001_mtr.start_dt = cast(stg.start_dt as date)
	

;
