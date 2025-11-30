

insert into dds.nsi_o002 
	select nextval('dds.nsi_o002_id_seq'::regclass)
		, coalesce(substr(cast(stg.ter_cd as text),1,2 ),'')
		, coalesce(substr(cast(stg.cd_1 as text),1,3 ),'')
		, coalesce(substr(cast(stg.cd_2 as text),1,3 ),'')
		, coalesce(substr(cast(stg.cd_3 as text),1,3 ),'')
		, coalesce(substr(cast(stg.razdel_cd as text),1,1 ),'')
		, coalesce(substr(cast(stg.name as text),1,300 ),'')
		, substr(cast(stg.centrum as text),1,80 )
		, substr(cast(stg.nomdescr as text),1,800 )
		, cast(stg.nomakt as numeric)
		, cast(stg.status as numeric)
		, cast(stg.utv_dt as date)
		, cast(stg.vved_dt as date)
		, cast(stg.start_dt as date)
		, cast(stg.end_dt as date)
		, now(), now() 
	from stage.nsi_o002_tmp stg
		left join (select ter_cd, cd_1, cd_2, cd_3, razdel_cd, start_dt from dds.nsi_o002) key 
										ON  key.ter_cd = substr(cast(stg.ter_cd as text),1,2 ) and key.cd_1 = substr(cast(stg.cd_1 as text),1,3 )
											and key.cd_2 = substr(cast(stg.cd_2 as text),1,3 ) and key.cd_3 = substr(cast(stg.cd_3 as text),1,3 )
											and key.razdel_cd = substr(cast(stg.razdel_cd as text),1,1) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.ter_cd is null		


;