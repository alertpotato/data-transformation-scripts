insert into {{params.dds_schema}}.{{params.table_name}} (
	id, sl_id, ksg_id, ver_ksg, ksg_pg_flg, koef_z, koef_up, bztsz, koef_d, koef_u,
	sl_k_flg, it_sl, gr, insert_dttm, update_dttm, kpg_id, region_cd, period_cd,
	master_person_id, src_ods_id
)
select
	stg.id,
	coalesce(stg.sl_id, 0),
	stg.ksg_id,
	stg.ver_ksg,
	stg.ksg_pg_flg,
	stg.koef_z,
	stg.koef_up,
	stg.bztsz,
	stg.koef_d,
	stg.koef_u,
	stg.sl_k_flg,
	stg.it_sl,
	stg.gr /*gr рмп*/,
	now(),
	now(),
	stg.kpg_id,
	{{params.region_cd}},
	{{params.period_cd}},
	master_person_id,
	ksg_kpg_id
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id;
