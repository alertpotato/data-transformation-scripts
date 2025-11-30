UPDATE dds.nsi_v019_diag
SET 
	update_dttm = now()
	, ds_id = stg.ds_id
	, end_dt = cast(stg.end_dt as date)
from (select * from stage.nsi_v019_diag_tmp) stg
where nsi_v019_diag.hm_id = stg.hm_id and nsi_v019_diag.start_dt = cast(stg.start_dt as date)
;