
	UPDATE dds.nsi_f002
	SET 
		update_dttm =now(),
	    okato_id = coalesce(cast(stg.okato_id as numeric),-1),
		tfoms_id = coalesce(cast(stg.tfoms_id as numeric),-1),
		nam_smop = substr(cast(stg.nam_smop as text),1,1000 ),
		nam_smok = coalesce(substr(cast(stg.nam_smok as text),1,300 ),''),
		ogrn = substr(cast(stg.ogrn as text),1,15 ),
		inn = substr(cast(stg.inn as text),1,12 ),
		kpp = substr(cast(stg.kpp as text),1,9 ),
		end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_f002_tmp) stg
	where nsi_f002.smo_cd=substr(cast(stg.smo_cd as text),1,5 ) and nsi_f002.start_dt=cast(stg.start_dt as date)
;