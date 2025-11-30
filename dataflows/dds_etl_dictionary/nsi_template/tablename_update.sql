
	UPDATE dds.___TABLENAME
	SET 
		update_dttm =now()
		,end_dt = cast(stg.end_dt as date)
		,___SOMECOLUMN=coalesce(substr(cast(stg.___SOMECOLUMN as text),1,300 ),'')
	from (select * from stage.___TABLENAME_tmp) stg
	where ___TABLENAME.___UNIQUE_COLUMN=stg.___UNIQUE_COLUMN and ___TABLENAME.start_dt=stg.start_dt
;