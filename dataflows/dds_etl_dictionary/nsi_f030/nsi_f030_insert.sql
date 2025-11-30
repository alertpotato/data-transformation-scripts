

insert into dds.nsi_f030 -- 11027 rows
select nextval('dds.nsi_f030_id_seq'::regclass)
	, stg.oktmo_id
	, coalesce(substr(cast(stg.uniq_cd as text),1,20 ),'')
	, coalesce(substr(cast(stg.reg_cd as text),1,20 ),'')
	, coalesce(substr(cast(stg.mo_cd as text),1,6 ),'')
	, substr(cast(stg.nam_mop as text),1,1000 )
	, coalesce(substr(cast(stg.nam_mok as text),1,300 ),'')
	, substr(cast(stg.inn as text),1,12 )
	, substr(cast(stg.kpp as text),1,9 )
	, substr(cast(stg.ogrn as text),1,15 )
	, substr(cast(stg.frmo_oid as text),1,64 )
	, case when stg.is_osp_flg = 'да' then 1 else 0 end
	, substr(cast(stg.activity_type_name as text),1,800 )
	, stg.okopf_id 
	, stg.okfs_id
	, substr(cast(stg.founder_name as text),1,800 )
	, substr(cast(stg.addr_j as text),1,800 )
	, substr(cast(stg.address_guid as text),1,64 )
	, substr(cast(stg.phone1 as text),1,20 )
	, substr(cast(stg.e_mail1 as text),1,254 )
	, cast(stg.start_dt as date)
	, cast(stg.end_dt as date)
	, now(), now()
	, substr(cast(stg.out_reason as text),1,300 ) 
from stage.nsi_f030_tmp stg
left join (select uniq_cd, reg_cd, mo_cd, start_dt from dds.nsi_f030) key 
		ON  key.uniq_cd = stg.uniq_cd::text  and  key.reg_cd = coalesce(substr(cast(stg.reg_cd as text),1,20 ),'')  and  key.mo_cd = stg.mo_cd::text
			and key.start_dt = cast(stg.start_dt as date)
WHERE key.uniq_cd is null and key.reg_cd is null and key.mo_cd is null

;
