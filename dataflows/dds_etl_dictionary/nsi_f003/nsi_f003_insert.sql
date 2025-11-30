	insert into dds.nsi_f003
	select nextval('dds.nsi_f003_id_seq'::regclass),
	       coalesce(substr(cast(stg.mo_cd as text),1,6 ),''),
	       coalesce(cast(stg.okato_id as numeric),-1),
	       cast(stg.tfoms_id as numeric),
	       cast(stg.vedpri_id as numeric),
	       cast(stg.org_id as numeric),
	       substr(cast(stg.nam_mop as text),1,1000 ),
	       coalesce(substr(cast(stg.nam_mok as text),1,300 ),''),
	       substr(cast(stg.ogrn as text),1,15 ),
	       substr(cast(stg.inn as text),1,12 ),
	       substr(cast(stg.kpp as text),1,9 ),
		cast(stg.start_dt as date),
		cast(stg.end_dt as date),
		now(), now()
	from stage.nsi_f003_tmp stg
		left join (select mo_cd,start_dt from dds.nsi_f003) key on key.mo_cd=substr(cast(stg.mo_cd as text),1,6 ) and key.start_dt=cast(stg.start_dt as date)
	WHERE key.mo_cd is null
	

;
