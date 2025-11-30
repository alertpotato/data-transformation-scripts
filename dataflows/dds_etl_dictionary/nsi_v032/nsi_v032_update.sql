
	UPDATE dds.nsi_v032
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,1000 ),'')
		, schem_id = coalesce(cast(stg.schem_id as numeric),-1)
		, drug_group_id = coalesce(cast(stg.drug_group_id as numeric),-1)
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_v032_tmp) stg
	where nsi_v032.cd = cast(stg.cd as text) and nsi_v032.start_dt = cast(stg.start_dt as date)
;