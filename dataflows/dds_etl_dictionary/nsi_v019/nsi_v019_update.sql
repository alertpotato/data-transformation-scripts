
	UPDATE dds.nsi_v019
	SET 
		update_dttm = now()
		, name = coalesce(substr(cast(stg.name as text),1,1000 ),'-1')
		, diag = coalesce(substr(cast(stg.diag as text),1,3000 ),'-1')
--		, hvid_cd = substr(cast(stg.hvid_cd as text),1,12 )
--		, hgr_num = cast(stg.hgr_num as numeric)
--		, modp_id = stg.modp_id
		, end_dt = cast(stg.end_dt as date)
	from (select * from stage.nsi_v019_tmp) stg
	where nsi_v019.b_id = cast(stg.b_id as numeric)
		and nsi_v019.start_dt = cast(stg.start_dt as date)
		and nsi_v019.hvid_cd = substr(cast(stg.hvid_cd as text),1,12 )
		and (nsi_v019.hgr_num = cast(stg.hgr_num as numeric) or (nsi_v019.hgr_num is null and stg.hgr_num is null))
		and (nsi_v019.modp_id = stg.modp_id or (nsi_v019.modp_id is null and stg.modp_id = -1) or (nsi_v019.modp_id is null and stg.modp_id is null)) 
;
