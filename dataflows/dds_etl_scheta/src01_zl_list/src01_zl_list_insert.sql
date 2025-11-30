insert into {{params.dds_schema}}.{{params.table_name}} (
	id, type_dat_id, tfoms_id, lpu_id, zglv_sd_z, zglv_data, zglv_version, zglv_filename, zglv_filename_l,
	period_cd,
	region_cd, insert_dttm, update_dttm, smo_id, nschet
)
select
	stg.id,
	coalesce(stg.type_dat_id, -1),
	coalesce(stg.tfoms_id, -1),
	coalesce(stg.lpu_id, -1),
	coalesce(stg.zglv_sd_z::numeric, -1),
	coalesce(stg.zglv_data, stg.dschet),
	coalesce(stg.zglv_version, ''),
	coalesce(stg.zglv_filename, ''),
	coalesce(stg.zglv_filename_l, ''),
	coalesce(stg.period_cd, -1) as period_cd,
	coalesce(stg.region_cd::numeric, -1),
	now() as insert_dttm,
	now() as update_dttm,
	coalesce(stg.smo_id, -1),
	coalesce(stg.nschet, '')
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id;