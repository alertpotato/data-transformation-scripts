create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    l.lpu_id,
   -- l.period::date,
    l.ods_id as zl_list_ods_id,
    l.tfoms,
    z.zglv_filename_l,
    z.zglv_version,
    z.zglv_sd_z,
    z.ods_id as zglv_ods_id,
    z.zglv_data::date,
    z.zglv_filename,
    s.ods_id as schet_ods_id,
    s.schet_code,
    s.schet_code_mo,
    s.schet_coments,
    s.schet_disp,
    s.schet_dschet::date,
    s.schet_month::integer,
    s.schet_sank_mek::numeric,
    s.schet_year::integer,
    s.schet_summav::numeric,
    s.schet_summap::numeric,
    s.schet_sank_mee::numeric,
    s.schet_sank_ekmp::numeric,
    s.schet_plat,
    s.schet_nschet,
    l.ods_id doc_ods_id,
    l.ods_id,
	to_date({{params.period_cd}}||'01', 'yyyymmdd') as period
from {{params.ods_schema}}.zl_list l
inner join stage.zl_list_schet_nd_{{params.temp_suffix}} d on d.ods_zl_list_id = l.ods_id
join {{params.meta_schema}}.log_document_load ldl on ldl.doc_ods_id = l.ods_id
join {{params.ods_schema}}.zl_list_zglv z on (l.ods_id = z.ods_zl_list_id)
join {{params.ods_schema}}.zl_list_schet s on (l.ods_id = s.ods_zl_list_id)    
where
    ldl.etl_proc_id = {{params.etl_proc_id}}
    and l.tfoms::numeric = {{params.region_cd}}
distributed by (doc_ods_id);