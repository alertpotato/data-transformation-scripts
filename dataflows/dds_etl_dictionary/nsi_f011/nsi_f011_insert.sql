	insert into dds.nsi_f011
	select nextval('dds.nsi_f011_id_seq'::regclass),
	       coalesce(cast(stg.b_id as numeric),-1),
	       coalesce(substr(cast(stg.name as text),1,300 ),''),
	       substr(cast(stg.doc_series_mask as text),1,100 ),
	       substr(cast(stg.doc_num_mask as text),1,100 ),
		cast(stg.start_dt as date),
		cast(stg.end_dt as date),
		now(), now() 
	from stage.nsi_f011_tmp stg
		left join (select b_id,start_dt from dds.nsi_f011) key on key.b_id=cast(stg.b_id as numeric) and key.start_dt=cast(stg.start_dt as date)
	WHERE key.b_id is null
	

;
