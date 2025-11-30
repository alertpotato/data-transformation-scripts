

insert into dds.nsi_f001_mtr 
select nextval('dds.nsi_f001_mtr_id_seq'::regclass)
	, coalesce(cast(stg.tfoms_id as numeric),-1)
	, substr(cast(stg.region_cd as text),1,3 )
	, coalesce(substr(cast(stg.bic as text),1,9 ),'')
	, coalesce(substr(cast(stg.inn as text),1,10 ),'')
	, coalesce(substr(cast(stg.kpp as text),1,9 ),'')
	, coalesce(cast(stg.kbk as numeric),-1)
	, coalesce(substr(cast(stg.oktmo as text),1,8 ),'')
	, coalesce(substr(cast(stg.l_naim as text),1,300 ),'')
	, coalesce(substr(cast(stg.l_b as text),1,300 ),'')
	, coalesce(substr(cast(stg.l_rs as text),1,20 ),'')
	, coalesce(substr(cast(stg.t_naim as text),1,300 ),'')
	, coalesce(substr(cast(stg.t_b as text),1,300 ),'')
	, coalesce(substr(cast(stg.t_rs as text),1,20 ),'')
	, cast(stg.start_dt as date)
	, cast(stg.end_dt as date)
	, now(), now()
from stage.nsi_f001_mtr_tmp stg
left join (select region_cd, start_dt from dds.nsi_f001_mtr) key 
	ON key.region_cd = substr(cast(stg.region_cd as text),1,3 ) and key.start_dt = cast(stg.start_dt as date)
WHERE key.region_cd is null  
;

