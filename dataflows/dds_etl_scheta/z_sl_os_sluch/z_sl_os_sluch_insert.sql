insert into {{params.dds_schema}}.{{params.table_name}} (
	id, z_s_id, os_sluch_cd, insert_dttm, update_dttm, region_cd, period_cd, master_person_id, src_ods_id
)
select
	stg.id,
	stg.z_s_id,
	stg.os_sluch_cd::numeric,
	now(),
	now(),
	{{params.region_cd}},
	{{params.period_cd}},
	stg.master_person_id,
	stg.src_ods_id
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id
where stg.os_sluch_cd is not null
;