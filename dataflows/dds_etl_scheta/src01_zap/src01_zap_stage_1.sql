create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    zap.ods_id as id,
    zap.zl_list_id as src01_zl_list_id,
    zap.n_zap,
    zap.pr_nov,
    {{params.period_cd}} as period_cd,
    zap.tfoms as region_cd,
    zap.zl_list_id,
    l.period,
    zap.ods_id,
    zap.zl_list_id as doc_ods_id
from {{params.ods_schema}}.zap zap
inner join stage.src01_zl_list_{{params.temp_suffix}} l on l.id = zap.zl_list_id
distributed by (doc_ods_id);