
    insert into dds.nsi_n011
        select nextval('dds.nsi_n011_id_seq'::regclass)
             , coalesce(cast(stg.b_id as numeric),-1)
             ,stg.igh_id
             ,coalesce(substr(cast(stg.cd as text),1,250 ),'')
             ,coalesce(substr(cast(stg.name as text),1,300 ),'')
             ,cast(stg.start_dt as date)
             ,cast(stg.end_dt as date)
             , now(), now()
        from stage.nsi_n011_tmp stg
		left join (select b_id, start_dt from dds.nsi_n011) key ON key.b_id = cast(stg.b_id as numeric) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.b_id is null
;

