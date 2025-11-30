insert into {{params.dds_schema}}.{{params.table_name}} (
    id, type_dat_id, code, mo_id, year, month, nschet, schet_dt, plat_id, summav, coments,
    summap, sank_mek, sank_mee, sank_ekmp, disp_id, region_cd, period_cd, insert_dttm,
    update_dttm, tfoms_id, src_ods_id, src01_zl_list_id, mo_s_id
)
select
    id,
    stg.type_dat_id,
    coalesce(stg.code, '-1'),
    coalesce(stg.mo_id, -1),
    coalesce(stg.year, -1),
    coalesce(stg.month, -1),
    coalesce(stg.nschet, ''),
    coalesce(stg.schet_dt, cast(year || '-' || month || '-01' as date)),
    stg.plat_id,
    coalesce(stg.summav, 0),
    stg.coments,
    stg.summap,
    stg.sank_mek,
    stg.sank_mee,
    stg.sank_ekmp,
    stg.disp_id,
    coalesce(stg.region_cd::numeric, -1),
    coalesce(stg.period_cd, -1),
    now() as insert_dttm,
    now() as update_dttm,
    coalesce(stg.tfoms_id, -1),
    ods_id, 
    coalesce(stg.zl_list_id, ''),
    mo_s_id
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id;