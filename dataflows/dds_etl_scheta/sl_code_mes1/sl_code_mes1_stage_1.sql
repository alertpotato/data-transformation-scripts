create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    sl.id as sl_id,
    scm.code_mes1,
    scm.zl_list_id,
    l.period as period,
    scm.ods_id as src_ods_id,
    sl.master_person_id,
    scm.ods_id,
    scm.zl_list_id doc_ods_id
from {{params.ods_schema}}.sl_code_mes1 scm
inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = scm.zl_list_id
inner join stage.sl_{{params.temp_suffix}} sl on sl.slid = scm.slid
distributed by (doc_ods_id);