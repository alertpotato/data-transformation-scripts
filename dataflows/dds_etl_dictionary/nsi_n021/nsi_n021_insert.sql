
   insert into dds.nsi_n021
        select nextval('dds.nsi_n021_id_seq'::regclass)
            , coalesce(substr(cast(stg.b_id as text),1,15 ),'')
            , coalesce(substr(cast(stg.cd as text),1,10 ),'')
            , stg.lekp_id
            , cast(stg.start_dt as date)
            , cast(stg.end_dt as date)
            , now(), now()
        from stage.nsi_n021_tmp stg
		left join (select b_id, start_dt from dds.nsi_n021) key ON key.b_id = substr(cast(stg.b_id as text),1,15 ) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.b_id is null


;

