insert into {{params.dds_schema}}.{{params.table_name}} (
	id, onk_sl_id, usl_tip_id, hir_tip_id, lek_tip_l_id, lek_tip_v_id, pptr_flg,
	luch_tip_id, insert_dttm, update_dttm, region_cd, period_cd, master_person_id, src_ods_id
)
select
	stg.id,
	coalesce(stg.onk_sl_id, -1),
	stg.usl_tip_id,
	stg.hir_tip_id,
	stg.lek_tip_l_id,
	stg.lek_tip_v_id,
	stg.pptr_flg,
	stg.luch_tip_id,
	now(),
	now(),
	{{params.region_cd}},
	{{params.period_cd}},
	stg.master_person_id,
	stg.onk_usl_id
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id;