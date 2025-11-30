

	insert into dds.nsi_n002
        select nextval('dds.nsi_n002_id_seq'::regclass)
             ,coalesce(cast(stg.b_id as numeric),-1)
             ,stg.ds_st_id
             ,coalesce(substr(cast(stg.cd as text),1,5 ),'')
             ,cast(stg.start_dt as date)
             ,cast(stg.end_dt as date)
             , now(), now()
        from stage.nsi_n002_tmp stg
		left join (select b_id, start_dt from dds.nsi_n002) key ON key.b_id = cast(stg.b_id as numeric) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.b_id is null
;

