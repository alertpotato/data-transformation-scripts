
	UPDATE dds.nsi_v033
	SET 
		update_dttm = now()
		, schem_drug_group_id = coalesce(cast(stg.schem_drug_group_id as numeric),-1)
		, drug_cd = substr(cast(stg.drug_cd as text),1,20 )
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_v033_tmp) stg
	where nsi_v033.cd = cast(stg.cd as text) and nsi_v033.start_dt = cast(stg.start_dt as date)
;