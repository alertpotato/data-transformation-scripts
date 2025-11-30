
	UPDATE dds.nsi_v036
	SET 
		update_dttm = now()
		, usl_id = stg.usl_id
		, parameter_cd = coalesce(cast(stg.parameter_cd as numeric),-1)
		, comment = substr(cast(stg.comment as text),1,2000 )
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_v036_tmp) stg
	where nsi_v036.cd = substr(cast(stg.cd as text),1,20 ) and nsi_v036.start_dt = cast(stg.start_dt as date)
;