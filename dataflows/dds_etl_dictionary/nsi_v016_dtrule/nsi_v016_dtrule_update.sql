


	UPDATE dds.nsi_v016_dtrule
	SET 
		update_dttm = now()
		, dr_id = stg.dr_id
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_v016_dtrule_tmp) stg
	join dds.nsi_v016 as v16 
						ON substr(cast(v16.cd as text),1,3) = substr(cast(stg.v16_kod as text),1,3) and v16.start_dt = cast(stg.v16_d_beg as date) and v16.end_dt = cast(stg.v16_d_end as date)
	where nsi_v016_dtrule.dt_id = v16.id and nsi_v016_dtrule.start_dt = cast(stg.start_dt as date)	;

		
		
		