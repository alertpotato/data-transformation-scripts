
	UPDATE dds.nsi_f014
	SET 
		update_dttm =now(),
		vid_id = cast(stg.vid_id as numeric),
	    name = coalesce(substr(cast(stg.name as text),1,1000 ),''),
	    osn = substr(cast(stg.osn as text),1,20 ),
	    comment = substr(cast(stg.comment as text),1,100 ),
	    pg_cd = substr(cast(stg.pg_cd as text),1,20 ),
	    end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_f014_tmp) stg
	where nsi_f014.cd=cast(stg.cd as numeric) and nsi_f014.start_dt=cast(stg.start_dt as date)
;