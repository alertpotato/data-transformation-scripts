insert into {{params.dds_schema}}.{{params.table_name}} (
	ins_policy_id, person_id, master_person_id, src01_zl_list_id, src01_zap_id, 
	src01_pac_id, period_cd, region_cd, insert_dttm, update_dttm
)
select
	stg.ins_policy_id,
	stg.person_id,
	stg.master_person_id,
	coalesce(substr(stg.src01_zl_list_id, 1, 36), ''),
	coalesce(substr(stg.src01_zap_id, 1, 36), ''),
	coalesce(substr(stg.src01_pac_id, 1, 100), ''),
	stg.period_cd,
	coalesce(stg.region_cd::numeric, -1),
	now(),
	now()
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id;