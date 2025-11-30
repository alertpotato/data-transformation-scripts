insert into {{params.dds_schema}}.{{params.table_name}} (
    schet_id, src01_zl_list_id, period_cd, region_cd, insert_dttm, update_dttm
)
select
    coalesce(stg.id, -1),
    coalesce(stg.zl_list_id, ''),
    coalesce(stg.period_cd, -1),
    coalesce(stg.region_cd::numeric, -1),
    now() as insert_dttm,
    now() as update_dttm
from stage.schet_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id
;