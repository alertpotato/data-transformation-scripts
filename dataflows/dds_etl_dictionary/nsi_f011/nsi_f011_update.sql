
	UPDATE dds.nsi_f011
	SET 
		update_dttm =now()
		,name = coalesce(substr(cast(stg.name as text),1,300 ),'')
	    ,doc_series_mask = substr(cast(stg.doc_series_mask as text),1,100 )
	    ,doc_num_mask = substr(cast(stg.doc_num_mask as text),1,100 )
	    , end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_f011_tmp) stg
	where nsi_f011.b_id=cast(stg.b_id as numeric) and nsi_f011.start_dt=cast(stg.start_dt as date)
;