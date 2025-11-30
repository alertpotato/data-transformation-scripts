
	UPDATE dds.nsi_f016
	SET 
		update_dttm =now(),
		name = coalesce(substr(cast(stg.name as text),1,1000 ),''),
		end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_f016_tmp) stg
	where nsi_f016.cd=substr(cast(stg.cd as text),1,15 ) and nsi_f016.start_dt=cast(stg.start_dt as date)
;