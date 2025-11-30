create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    z.id as z_s_id,
    os.os_sluch as os_sluch_cd_src,
    --  regexp_replace(os.os_sluch, '<OS_SLUCH>(.*)</OS_SLUCH>', '\1')::numeric os_sluch_cd,
    regexp_replace(os.os_sluch, '<OS_SLUCH>([0-9]*)</OS_SLUCH>.*$', '\1')::numeric os_sluch_cd,    
	os.zl_list_id,
    l.period,
    z.master_person_id,
    os.ods_id as src_ods_id, 
    os.zl_list_id doc_ods_id,
    os.ods_id        
from {{params.ods_schema}}.z_sl_os_sluch os
inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = os.zl_list_id
left join stage.z_sl_{{params.temp_suffix}} z on (z.z_sl_id = os.z_sl_id)
distributed by (doc_ods_id);