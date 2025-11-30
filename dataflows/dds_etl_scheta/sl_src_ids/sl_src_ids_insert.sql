insert into {{params.dds_schema}}.{{params.table_name}} (
    sl_id, src01_zl_list_id, src01_zap_id, period_cd, region_cd, insert_dttm, update_dttm
)
select
    sl.id as sl_id,
    sl.zl_list_id as src01_zl_list_id,
    sl.zap_id as src01_zap_id,
    {{params.period_cd}} as period_cd,
    sl.region_cd::numeric,
    now(),
    now()
from stage.sl_{{params.temp_suffix}} sl
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = sl.doc_ods_id;