insert into dds.nsi_v019_diag
select nextval('dds.nsi_v019_diag_id_seq'::regclass)
	, stg.hm_id
	, stg.ds_id
	, cast(stg.start_dt as date)
	, cast(end_dt as date)
	, now(), now() 
from stage.nsi_v019_diag_tmp stg
	left join (select hm_id, start_dt from dds.nsi_v019_diag) key ON key.hm_id = stg.hm_id and key.start_dt = cast(stg.start_dt as date)
WHERE key.hm_id is null
;