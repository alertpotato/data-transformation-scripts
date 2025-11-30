insert into {{params.dds_schema}}.{{params.table_name}} (
	id, lek_pr_type_cd, sl_id, onk_usl_id, regnum_id, code_sh_id, mark_cd, inj_dt,
	dose_inj, insert_dttm, update_dttm, covid19_sh_id, region_cd, period_cd, master_person_id, src_ods_id
)
select
	stg.id,
	stg.lek_pr_type_cd,
	stg.sl_id,
	stg.onk_usl_id,
	stg.regnum_id,
	stg.code_sh_id,
	stg.mark_cd,
	coalesce(stg.inj_dt, cast('{{params.period_dt}}' as date)),
	substr(stg.dose_inj, 1, 60),
	now(),
	now(),
	stg.covid19_sh_id,
	{{params.region_cd}},
	{{params.period_cd}},
	master_person_id,
	src_ods_id
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id;