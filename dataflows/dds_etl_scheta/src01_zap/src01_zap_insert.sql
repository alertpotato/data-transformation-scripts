insert into {{params.dds_schema}}.{{params.table_name}} (
    id, src01_zl_list_id, n_zap, pr_nov, period_cd, region_cd, insert_dttm, update_dttm
)
select
    coalesce(id, ''),
    coalesce(src01_zl_list_id, ''),
    coalesce(n_zap, '-1'),--!!
    coalesce(pr_nov::numeric, -1), --!!
    coalesce(period_cd, -1),
    coalesce(region_cd::numeric, -1),
    now() as insert_dttm,
    now() as update_dttm
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id;