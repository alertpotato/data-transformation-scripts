create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    stg.id as usl_id,
    um.date_med::date as med_dt,
    case
        when um.code_med_dev::numeric is null then 0
        when mdt.id is null then -1
        else mdt.id
    end as med_dev_type_id,
    um.code_med_dev::numeric med_dev_type_id_ods,
    um.number_ser as number_ser,
    um.zl_list_id,
    l.period as period,
    um.ods_id as src_ods_id,
    stg.master_person_id,
    um.ods_id,
    um.zl_list_id doc_ods_id
from {{params.ods_schema}}.usl_med um
inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = um.zl_list_id
left join stage.usl_{{params.temp_suffix}} stg on (stg.zl_list_id = um.zl_list_id and stg.uslid = um.usl_id)
left join dds.nsi_med_dev_type mdt ON 
    mdt.id = um.code_med_dev ::numeric
    and l.period between mdt.start_dt and mdt.end_dt
    and mdt.actual_flg = 1
distributed by (doc_ods_id);