
	UPDATE dds.nsi_f001
	SET 
		 update_dttm =now()
	     , region_id = coalesce(cast(stg.region_id as numeric),-1)
	     ,okato_id = coalesce(cast(stg.okato_id as numeric),-1)
	     ,tf_ogrn =coalesce(substr(cast(stg.tf_ogrn as text),1,15 ),'')
	     ,name_tfp = coalesce(substr(cast(stg.name_tfp as text),1,300 ),'')
	     ,name_tfk = coalesce(substr(cast(stg.name_tfk as text),1,300 ),'')
		 , end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_f001_tmp) stg
	where nsi_f001.region_cd = cast(stg.region_cd as text) and nsi_f001.start_dt = cast(stg.start_dt as date)
;
