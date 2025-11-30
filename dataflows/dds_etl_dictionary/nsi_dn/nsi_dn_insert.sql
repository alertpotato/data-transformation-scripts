insert into dds.nsi_dn 
	select nextval('dds.nsi_dn_id_seq'::regclass)
	, coalesce(substr(cast(stg.name as text),1,300 ),'')
	, cast(stg.start_dt as date)
	, cast(stg.end_dt as date)
	, now(), now()
from stage.nsi_dn_tmp stg
left join (select name, start_dt from dds.nsi_dn) key ON key.name = stg.name and key.start_dt = cast(stg.start_dt as date)
	WHERE key.name is null
;
