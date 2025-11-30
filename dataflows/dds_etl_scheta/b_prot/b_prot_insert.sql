insert into {{params.dds_schema}}.{{params.table_name}} (
    id, onk_sl_id, prot_id, prot_dt, insert_dttm, update_dttm, region_cd, period_cd, master_person_id, src_ods_id
)
select
    stg.id,
    coalesce(stg.onk_sl_id, -1),
    stg.prot_id,
    coalesce(stg.prot_dt, cast('{{params.period_dt}}' as date)),
    now(),
    now(),
    {{params.region_cd}},
    {{params.period_cd}},
    master_person_id,
    src_ods_id
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id;