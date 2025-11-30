create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    z.id as z_s_id,
    v.vnov_m::numeric,
    v.zl_list_id,
    l.period,
    v.ods_id as src_ods_id,
    z.master_person_id,
    v.zl_list_id doc_ods_id,
    v.ods_id    
from {{params.ods_schema}}.z_sl_vnov_m v
inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = v.zl_list_id
left join stage.z_sl_{{params.temp_suffix}} z on (z.z_sl_id = v.z_sl_id)  
distributed by (doc_ods_id);