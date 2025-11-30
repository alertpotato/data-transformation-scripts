insert into {{params.dds_schema}}.{{params.table_name}} (
	id, sl_id, ds_id, ds_v_cd, ds_pr_flg, insert_dttm, update_dttm, region_cd, period_cd,
	master_person_id, src_ods_id
)
select
	stg.id,
	stg.sl_id,
	stg.ds_id,
	stg.ds_v_cd,
	stg.ds_pr_flg,
	now(),
	now(),
	{{params.region_cd}},
	{{params.period_cd}},
	stg.master_person_id,
	stg.src_ods_id
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id;