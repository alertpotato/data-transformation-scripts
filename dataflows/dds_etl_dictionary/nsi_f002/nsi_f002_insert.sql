	insert into dds.nsi_f002
	select nextval('dds.nsi_f002_id_seq'::regclass),
		coalesce(substr(cast(stg.smo_cd as text),1,5 ),''),
		coalesce(cast(stg.okato_id as numeric),-1),
		coalesce(cast(stg.tfoms_id as numeric),-1),
		substr(cast(stg.nam_smop as text),1,1000 ),
		coalesce(substr(cast(stg.nam_smok as text),1,300 ),''),
		substr(cast(stg.ogrn as text),1,15 ),
		substr(cast(stg.inn as text),1,12 ),
		substr(cast(stg.kpp as text),1,9 ),
		cast(stg.start_dt as date),
		cast(stg.end_dt as date),
		now(), now()
	from stage.nsi_f002_tmp stg
		left join (select smo_cd,start_dt from dds.nsi_f002) key on key.smo_cd=substr(cast(stg.smo_cd as text),1,5 ) and key.start_dt=cast(stg.start_dt as date)
	WHERE key.smo_cd is null
	

;
