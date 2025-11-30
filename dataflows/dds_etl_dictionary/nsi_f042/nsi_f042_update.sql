
	UPDATE dds.nsi_f042
	SET 
		update_dttm =now()
	    ,cd = coalesce(substr(cast(stg.cd as text),1,20 ),'')
		,ekmp_id = coalesce(substr(cast(stg.ekmp_id as text),1,20 ),'')
		,n_expert_cd = coalesce(substr(cast(stg.n_expert_cd as text),1,20 ),'')
		,oktmo_id = coalesce(cast(stg.oktmo_id as numeric),-1)
		,isk_id = cast(stg.isk_id as numeric)
		,end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_f042_tmp) stg
	where nsi_f042.ekmp_id=cast(stg.ekmp_id as text) and nsi_f042.start_dt=cast(stg.start_dt as date)
;