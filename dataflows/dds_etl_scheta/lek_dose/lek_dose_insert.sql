insert into {{params.dds_schema}}.{{params.table_name}} (
	id, lek_pr_id, ed_izm_id, dose_inj, method_inj_id, col_inj, insert_dttm,
	update_dttm, region_cd, period_cd, master_person_id, src_ods_id
)
select
	coalesce(stg.id, -1),
	coalesce(stg.lek_pr_id, -1),
	stg.ed_izm_id,
	case when stg.dose_inj is null then -1 when stg.dose_inj > 10000000 then -1 else stg.dose_inj end,
	stg.method_inj_id,
	coalesce(stg.col_inj, -1),
	now(),
	now(),
	{{params.region_cd}},
	{{params.period_cd}},
	master_person_id,
	lek_dose_id
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id;