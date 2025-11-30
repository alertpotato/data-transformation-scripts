create table stage.{{params.table_name}}_{{params.temp_suffix}} as 
select doc_ods_id doi
from meta.log_document_load
where etl_proc_id = {{params.etl_proc_id}}
    and etl_dq_status_cd in ('C', 'W')
distributed by (doi);