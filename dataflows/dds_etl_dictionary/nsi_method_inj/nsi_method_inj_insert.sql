
insert into dds.nsi_method_inj 
select stg.id
	, coalesce(cast(stg.b_id as numeric),-1)
	, coalesce(substr(cast(stg.name_rus as text),1,300 ),'')
	, coalesce(substr(cast(stg.name_eng as text),1,300 ),'')
--	, cast(stg.parent_id as numeric)
--	, par.id 
	, case when stg.b_id is null then 0
				when par.id is null then -1
				else par.id end
	, substr(cast(stg.nsi_eec_cd as text),1,60 )
	, substr(cast(stg.nsi_eec_element_cd as text),1,60 )
	, cast(stg.start_dt as date)
	, cast(stg.end_dt as date)
	, now(), now()
from stage.nsi_method_inj_tmp stg
	left join (select b_id, start_dt from dds.nsi_method_inj) key ON key.b_id = cast(stg.b_id as numeric) and key.start_dt = cast(stg.start_dt as date)
	left join (select id, b_id from stage.nsi_method_inj_tmp) par ON stg.parent_id = par.b_id
	WHERE key.b_id is null

	;

