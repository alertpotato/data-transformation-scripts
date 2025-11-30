

	insert into dds.nsi_n020
        select nextval('dds.nsi_n020_id_seq'::regclass)
             ,coalesce(substr(cast(stg.cd as text),1,6 ),'')
             ,coalesce(substr(cast(stg.name as text),1,300 ),'')
             ,cast(stg.start_dt as date)
             ,cast(stg.end_dt as date)
             , now(), now()
        from stage.nsi_n020_tmp stg
		left join (select cd, start_dt  from dds.nsi_n020) key on key.cd = substr(cast(stg.cd as text),1,6 ) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.cd is null
	

;
