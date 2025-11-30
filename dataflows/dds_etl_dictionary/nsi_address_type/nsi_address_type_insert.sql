
insert into dds.nsi_address_type 
	select nextval('dds.nsi_address_type_id_seq'::regclass)
	, coalesce(substr(cast(stg.name as text),1,300 ),'')
	, cast(stg.start_dt as date)
	, cast(stg.end_dt as date)
	, now(), now()
from stage.nsi_address_type_tmp stg
left join (select name, start_dt from dds.nsi_address_type) key ON key.name = stg.name and key.start_dt = cast(stg.start_dt as date)
	WHERE key.name is null
;
