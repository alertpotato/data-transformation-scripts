
	UPDATE dds.nsi_f009
	SET 
		update_dttm =now()
		,name = coalesce(substr(cast(stg.name as text),1,300 ),'')
	    , end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_f009_tmp) stg
	where nsi_f009.b_id=substr(cast(stg.b_id as text),1,1 ) and nsi_f009.start_dt=cast(stg.start_dt as date)
;