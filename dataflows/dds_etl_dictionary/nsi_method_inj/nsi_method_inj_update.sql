
UPDATE dds.nsi_method_inj
SET 
	update_dttm = now()
	, name_rus = coalesce(substr(cast(stg.name_rus as text),1,300 ),'')
	, name_eng = coalesce(substr(cast(stg.name_eng as text),1,300 ),'')
--	, parent_id = cast(stg.parent_id as numeric)
	, parent_id = case when stg.parent_id is null then 0
						when par.id is null then -1
						else par.id end
	, nsi_eec_cd = substr(cast(stg.nsi_eec_cd as text),1,60 )
	, nsi_eec_element_cd = substr(cast(stg.nsi_eec_element_cd as text),1,60 )
	, end_dt = cast(stg.end_dt as date)
from stage.nsi_method_inj_tmp stg
	left join (select b_id, start_dt from dds.nsi_method_inj) key ON  key.b_id = cast(stg.b_id as numeric) and key.start_dt = cast(stg.start_dt as date)
	left join (select id, b_id from stage.nsi_method_inj_tmp) par ON stg.parent_id = par.b_id
where nsi_method_inj.b_id = cast(stg.b_id as numeric) and nsi_method_inj.start_dt = cast(stg.start_dt as date)
;
