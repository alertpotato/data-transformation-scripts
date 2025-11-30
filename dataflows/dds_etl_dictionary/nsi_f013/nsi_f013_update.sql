
	UPDATE dds.nsi_f013
	SET 
		update_dttm =now(),
	    smo_id = coalesce(cast(stg.smo_id as numeric),-1),
		cd = coalesce(substr(cast(stg.cd as text),1,3 ),''),
		address = coalesce(substr(cast(stg.address as text),1,300 ),''),
		phone = coalesce(substr(cast(stg.phone as text),1,40 ),''),
		end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_f013_tmp) stg
	where nsi_f013.smo_id=cast(stg.smo_id as numeric) and nsi_f013.start_dt=cast(stg.start_dt as date)
;