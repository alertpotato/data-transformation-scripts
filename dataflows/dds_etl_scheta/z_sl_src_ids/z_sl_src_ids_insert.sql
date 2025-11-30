insert into {{params.dds_schema}}.{{params.table_name}} (
    z_sl_id, src01_zl_list_id, src01_zap_id, period_cd, region_cd, insert_dttm, update_dttm
)
select
    z.id as z_sl_id,
    z.zl_list_id as src01_zl_list_id,
    z.zap_id as src01_zap_id,
    {{params.period_cd}} as period_cd,
    z.region_cd::numeric,
    now(),
    now()
from stage.z_sl_{{params.temp_suffix}} z 
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = z.doc_ods_id
;