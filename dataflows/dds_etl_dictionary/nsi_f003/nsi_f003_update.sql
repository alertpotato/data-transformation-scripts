
	UPDATE dds.nsi_f003
	SET 
		update_dttm =now(),
	    mo_cd = coalesce(substr(cast(stg.mo_cd as text),1,6 ),''),
	    okato_id = coalesce(cast(stg.okato_id as numeric),-1),
	    tfoms_id = cast(stg.tfoms_id as numeric),
	    vedpri_id = cast(stg.vedpri_id as numeric),
	    org_id = cast(stg.org_id as numeric),
	    nam_mop = substr(cast(stg.nam_mop as text),1,1000 ),
	    nam_mok = coalesce(substr(cast(stg.nam_mok as text),1,300 ),''),
	    ogrn = substr(cast(stg.ogrn as text),1,15 ),
	    inn = substr(cast(stg.inn as text),1,12 ),
	    kpp = substr(cast(stg.kpp as text),1,9 ),
		end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_f003_tmp) stg
	where nsi_f003.mo_cd=substr(cast(stg.mo_cd as text),1,6 ) and nsi_f003.start_dt=cast(stg.start_dt as date)
;