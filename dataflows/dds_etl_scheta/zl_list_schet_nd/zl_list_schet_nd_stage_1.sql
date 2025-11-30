create table stage.{{params.table_name}}_{{params.temp_suffix}} as 
select ods_zl_list_id from (
    select row_number() over(partition by ldl.period_cd, s.schet_code
        order by version_time desc
    ) rn
    , ods_zl_list_id 
    from {{params.ods_schema}}.zl_list_schet s 
    left join meta.log_document_load ldl  on ldl.doc_ods_id = s.ods_zl_list_id 
    where  ldl.period_cd  = {{params.period_cd}}
) t 
where rn = 1;
