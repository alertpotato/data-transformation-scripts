
	UPDATE dds.nsi_mkb10
	SET 
		update_dttm = now()
--		, parent_id = cast(dds_i.id as numeric)
		, parent_id = case when stg.b_id is null then 0
						when par.id is null then -1
						else par.id end
		, cd = coalesce(substr(cast(stg.cd as text),1,100 ),'')
		, rec_cd = substr(cast(stg.rec_cd as text),1,100 )
		, name = coalesce(substr(cast(stg.name as text),1,800 ),'')
		, additional_cd = cast(stg.additional_cd as numeric)
		, active_flg = coalesce(cast(stg.active_flg as numeric),-1)
		, end_dt = cast(stg.end_dt as date)
	from stage.nsi_mkb10_tmp as stg
	left join (select id, b_id from stage.nsi_mkb10_tmp) par ON stg.parent_id = par.b_id 
	where nsi_mkb10.b_id = stg.b_id and nsi_mkb10.start_dt = cast(stg.start_dt as date)
;
