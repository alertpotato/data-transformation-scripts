

insert into dds.nsi_pac_model_vmp -- rmz...360
	select nextval('dds.nsi_pac_model_vmp_id_seq'::regclass)
	, coalesce(cast(stg.b_id as numeric), -1)
	, coalesce(substr(cast(stg.name as text),1,800 ),'')
	, cast(stg.razdel_cd as numeric)
	, cast(stg.start_dt as date)
	, cast(stg.end_dt as date)
	, now(), now()
from stage.nsi_pac_model_vmp_tmp stg
left join (select b_id, start_dt from dds.nsi_pac_model_vmp) key ON key.b_id = cast(stg.b_id as numeric) and key.start_dt = cast(stg.start_dt as date)
	WHERE key.b_id is null
;

