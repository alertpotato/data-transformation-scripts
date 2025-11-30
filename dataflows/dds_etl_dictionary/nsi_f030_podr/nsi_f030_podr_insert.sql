

insert into dds.nsi_f030_podr 
select nextval('dds.nsi_f030_podr_id_seq'::regclass)
	, coalesce(cast(stg.mo_id as numeric),-1)
	, substr(cast(stg.address as text),1,800 )
	, substr(cast(stg.address_guid as text),1,64 )
	, coalesce(substr(cast(stg.uniq_cd as text),1,20 ),'')
	, coalesce(substr(cast(stg.reg_cd as text),1,20 ),'')
	, substr(cast(stg.full_name as text),1,800 )
	, substr(cast(stg.frmo_oid as text),1,64 )
	, substr(cast(stg.vid_name as text),1,800 )
	, substr(cast(stg.usl_name as text),1,800 )
	, substr(cast(stg.prof_name as text),1,800 )
	, substr(cast(stg.phone_number as text),1,20 )
	, cast(stg.start_dt as date)
	, cast(stg.end_dt as date)
	, now(), now()
	, substr(cast(stg.out_reason as text),1,300 )
from stage.nsi_f030_podr_tmp stg
left join (select uniq_cd, reg_cd, start_dt from dds.nsi_f030_podr) key 
	ON key.uniq_cd = cast(stg.uniq_cd as text) and key.reg_cd = coalesce(substr(cast(stg.reg_cd as text),1,20 ),'') --and key.mo_cd = cast(stg.mcod as text)
		and key.start_dt = cast(stg.start_dt as date)
WHERE key.uniq_cd is null or key.reg_cd is null -- key.mo_cd is null;

