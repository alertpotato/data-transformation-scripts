insert into {{params.dds_schema}}.{{params.table_name}} (
	id, onk_sl_id, diag_dt, diag_tip_cd, diag_mrf_id, diag_igh_id, diag_rslt_mrf_id,
	diag_rslt_igh_id, rec_rslt_flg, insert_dttm, update_dttm, region_cd, period_cd, master_person_id, src_ods_id
)
select
	stg.id,
	coalesce(stg.onk_sl_id, -1),
	coalesce(stg.diag_dt, cast('{{params.period_dt}}' as date)),
	stg.diag_tip_cd,
	stg.diag_mrf_id,
	stg.diag_igh_id,
	stg.diag_rslt_mrf_id,
	stg.diag_rslt_igh_id,
	stg.rec_rslt_flg,
	now(),
	now(),
	{{params.region_cd}},
	{{params.period_cd}},
	master_person_id,
	src_ods_id
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id;