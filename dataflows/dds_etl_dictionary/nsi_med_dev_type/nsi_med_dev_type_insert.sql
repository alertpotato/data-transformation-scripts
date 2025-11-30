
insert into dds.nsi_med_dev_type
	select 
		stg.id
		, cast(stg.b_id as numeric)
		, substr(cast(stg.rzn_cd as text),1,60 )
		, cast(par.id as numeric)
		, coalesce(substr(cast(stg.name as text),1,300), '')
		, coalesce(cast(stg.actual_flg as numeric),-1)
		, substr(cast(stg.order_num as text),1,60 )
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now()
	from stage.nsi_med_dev_type_tmp stg
		left join (select b_id, start_dt from dds.nsi_med_dev_type) key ON  key.b_id = cast(stg.b_id as numeric) and key.start_dt = cast(stg.start_dt as date)
		left join (select id, b_id, rzn_cd from stage.nsi_med_dev_type_tmp) par ON stg.parent_id = par.b_id
	WHERE key.b_id is null

;

