create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    stg.id as ins_policy_id,
    stg.person_id,
    stg.master_person_id,
    zap.src01_zl_list_id,
    zap.id as src01_zap_id,
    stg.id_pac as src01_pac_id,
    {{params.period_cd}} as period_cd,
    zap.region_cd,
	stg.doc_ods_id
from stage.ins_policy_{{params.temp_suffix}} stg
left join stage.src01_zap_{{params.temp_suffix}} zap on (stg.zl_list_id = zap.src01_zl_list_id and stg.zap_id = zap.id)
distributed by (doc_ods_id);