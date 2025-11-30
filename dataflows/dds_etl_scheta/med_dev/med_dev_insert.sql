insert into {{params.dds_schema}}.{{params.table_name}} (
	id, usl_id, med_dt, med_dev_type_id, number_ser, insert_dttm, update_dttm, region_cd, period_cd,
	master_person_id, src_ods_id
)
select
	stg.id,
	stg.usl_id,
	coalesce(stg.med_dt, cast('{{params.period_dt}}' as date)),
	coalesce(stg.med_dev_type_id, -1),
	coalesce(substr(stg.number_ser, 1, 100), ''),
	now(),
	now(),
	{{params.region_cd}},
	{{params.period_cd}},
	master_person_id,
	src_ods_id
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id;