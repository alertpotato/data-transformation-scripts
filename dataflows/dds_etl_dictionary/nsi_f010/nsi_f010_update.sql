
	UPDATE dds.nsi_f010
	SET 
		update_dttm =now(),
	    okato_id = cast(stg.okato_id as numeric),
        okrug_cd = cast(stg.okrug_cd as numeric),
        okrug_id = coalesce(cast(stg.okrug_id as numeric),-1),
        name = coalesce(substr(cast(stg.name as text),1,300 ),''),
        start_dt = cast(stg.start_dt as date),
        end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_f010_tmp) stg
	where nsi_f010.region_cd=substr(cast(stg.region_cd as text),1,3 ) and nsi_f010.start_dt=cast(stg.start_dt as date)
;