
	UPDATE dds.nsi_v015
	SET 
		update_dttm = now()
		, cd = coalesce(cast(stg.cd as numeric),-1)
		, name = coalesce(substr(cast(stg.name as text),1,300 ),'')
		, high_id = case when stg.b_id is null then 0
				when par.id is null then -1
				else par.id end
		, okso_cd = cast(stg.okso_cd as numeric)
		, end_dt = cast(stg.end_dt as date)
	from stage.nsi_v015_tmp as stg 
	left join (select id, b_id from stage.nsi_v015_tmp) par ON stg.high_id = par.b_id 
	where nsi_v015.b_id = cast(stg.b_id as numeric) and nsi_v015.start_dt = cast(stg.start_dt as date)
;
