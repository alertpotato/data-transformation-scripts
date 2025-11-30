
	UPDATE dds.nsi_v037
	SET 
		update_dttm = now()
		, method_vmp_id = stg.method_vmp_id
		, parameter_cd = coalesce(cast(stg.parameter_cd as numeric),-1)
		, comment = substr(cast(stg.comment as text),1,2000 )
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_v037_tmp) stg
	where nsi_v037.cd = cast(stg.cd as numeric) and nsi_v037.start_dt = cast(stg.start_dt as date)
;