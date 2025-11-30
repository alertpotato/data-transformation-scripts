
	UPDATE dds.nsi_med_dev_type
	SET 
		update_dttm = now()
		--, id = stg.id
		, rzn_cd = substr(cast(stg.rzn_cd as text),1,60 )
		, parent_id = cast(par.id as numeric)
		, name = coalesce(substr(cast(stg.name as text),1,300), '')
		, actual_flg = coalesce(cast(stg.actual_flg as numeric),-1)
		, order_num = substr(cast(stg.order_num as text),1,60 )
		, end_dt = cast(stg.end_dt as date)
	from stage.nsi_med_dev_type_tmp stg
		left join (select b_id, start_dt from dds.nsi_med_dev_type) key ON  key.b_id = cast(stg.b_id as numeric) and key.start_dt = cast(stg.start_dt as date)
		left join (select id, b_id, rzn_cd from stage.nsi_med_dev_type_tmp) par ON stg.parent_id = par.b_id
	where nsi_med_dev_type.b_id = cast(stg.b_id as numeric) and nsi_med_dev_type.start_dt = cast(stg.start_dt as date)
;