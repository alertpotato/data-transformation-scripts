
	UPDATE dds.nsi_v030
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, degree_severity_cd = coalesce(cast(stg.degree_severity_cd as numeric),-1)
		, comment = substr(cast(stg.comment as text),1,2000 )
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_v030_tmp) stg
	where nsi_v030.cd = cast(stg.cd as text) and nsi_v030.start_dt = cast(stg.start_dt as date)
;