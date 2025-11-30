
	UPDATE dds.nsi_v031
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, man_ind_mnn_flg = cast(stg.man_ind_mnn_flg as numeric)
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_v031_tmp) stg
	where nsi_v031.cd = cast(stg.cd as numeric) and nsi_v031.start_dt = cast(stg.start_dt as date)
;