insert into {{params.dds_schema}}.{{params.table_name}} (
    id, sl_id, napr_dt, napr_mo_id, napr_v_id, met_issl_id, napr_usl_id, insert_dttm,
    update_dttm, region_cd, period_cd, master_person_id, src_ods_id, pk_id, dokt_id,
    napr_mo_s_id
)
select
    id,
    sl_id,
    napr_dt,
    napr_mo_id,
    napr_v_id,
    met_issl_id,
    napr_usl_id,
    now(),
    now(),
    {{params.region_cd}},
    {{params.period_cd}},
    master_person_id,
    src_ods_id,
    pk_id,
    dokt_id,
    napr_mo_s_id
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id;