insert into {{params.dds_schema}}.{{params.table_name}} (
	id, sl_id, serv_b_id, lpu_id, lpu_reg_cd, podr_cd, profil_id,
	vid_vme_id, det_flg, in_dt, out_dt, p_otk_flg, ds_id, usl_id, kol_usl, tarif, sumv_usl,
	prvs_id, md_cd, npl_cd, comentu, region_cd, period_cd, insert_dttm, update_dttm,
	usl_cd, centr_usl_id, gen_flg, master_person_id, src_ods_id, usl_level_cd
)
select
	stg.id,
	stg.sl_id,
	coalesce(substr(stg.serv_b_id, 1, 36), ''),
	coalesce(stg.lpu_id, -1),
	substr(stg.lpu_reg_cd, 1, 8),
	substr(stg.podr_cd, 1, 20),
	stg.profil_id,
	stg.vid_vme_id,
	stg.det_flg,
	coalesce(stg.in_dt, cast('{{params.period_dt}}' as date)),
	coalesce(stg.out_dt, cast('{{params.period_dt}}' as date)),
	stg.p_otk_flg,
	stg.ds_id,
	coalesce(stg.usl_id, -1),
	stg.kol_usl,
	stg.tarif,
	coalesce(stg.sumv_usl, 0),
	stg.prvs_id,
	coalesce(substr(md_cd, 1, 25), ''),
	stg.npl_cd,
	substr(stg.comentu, 1, 250),
	coalesce(stg.region_cd::numeric, -1),
	coalesce(stg.period_cd, -1),
	now(),
	now(),
	coalesce(substr(stg.usl_cd, 1, 20), ''),
	stg.centr_usl_id,
	stg.gen_flg,
	stg.master_person_id,
	stg.uslid,
	usl_level_cd
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id
--where stg.sl_id is not null
;