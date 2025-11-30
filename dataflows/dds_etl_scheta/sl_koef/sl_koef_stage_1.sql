create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    stg.id as ksg_kpg_id,
    kk.idsl::numeric as idsl,
    kk.z_sl::numeric as z_sl,
    kk.zl_list_id,
    l.period as period,
    kk.ods_id as src_ods_id,
    stg.master_person_id,
    kk.ods_id,
    kk.zl_list_id doc_ods_id
from {{params.ods_schema}}.ksg_koef kk
inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = kk.zl_list_id
inner join stage.ksg_kpg_{{params.temp_suffix}} stg on (
    kk.zl_list_id = stg.zl_list_id and kk.ksg_kpg_id = stg.ksg_kpg_id
)
distributed by (doc_ods_id);