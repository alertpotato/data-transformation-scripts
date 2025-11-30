update meta.nsi_last_update_date 
set nsi_max_timestamp = '{{ nsi_last_update_date }}'
, check_timestamp = now(), update_timestamp = now()
where nsi_table_name = '{{ table_name_dds }}';