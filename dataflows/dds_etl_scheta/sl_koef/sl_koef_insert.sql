insert into {{params.dds_schema}}.{{params.table_name}} (
	id, ksg_kpg_id, idsl, z_sl, insert_dttm, update_dttm, region_cd, period_cd, master_person_id, src_ods_id
)
select
	stg.id,
	coalesce(stg.ksg_kpg_id, -1),
	stg.idsl,
	stg.z_sl,
	now(),
	now(),
	{{params.region_cd}},
	{{params.period_cd}},
	stg.master_person_id,
	stg.src_ods_id
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id;