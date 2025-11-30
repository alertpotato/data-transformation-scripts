insert into {{params.dds_schema}}.{{params.table_name}} (
	id, mr_num, usl_id, prvs_id, md_cd, insert_dttm, update_dttm, mo_id, region_cd, period_cd,
	master_person_id, src_ods_id
)
select
	stg.id,
	stg.mr_num,
	stg.usl_id,
	stg.prvs_id,
	stg.md_cd,
	now(),
	now(),
	stg.mo_id,
	{{params.region_cd}},
	{{params.period_cd}},
	stg.master_person_id,
	stg.src_ods_id
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id;