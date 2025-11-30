create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    eum.mr_n::numeric as mr_num,
    ut.id as usl_id,
    coalesce((case
                  when eum.prvs::numeric is null then 0
                  when v021.id is null then -1
                  else v021.id
              end), ut.prvs_id) as prvs_id, 
    eum.prvs prvs_id_ods,
    coalesce(substr(eum.code_md, 1, 25), ut.md_cd) as md_cd,
    case
        when eum.mo_id::numeric is null then 0
        when f003.id is null then -1
        else f003.id
    end as mo_id,
    eum.mo_id mo_id_ods,
    now() as insert_dttm,
    now() as update_dttm,
    eum.ods_id as src_ods_id,
    ut.master_person_id,
    eum.ods_id,
    eum.zl_list_id doc_ods_id
from {{params.ods_schema}}.usl_mr eum
inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = eum.zl_list_id
inner join stage.usl_{{params.temp_suffix}} ut on eum.usl_id = ut.uslid
left join dds.nsi_v021 v021 
    on (eum.prvs::numeric = v021.b_id and l.period between v021.start_dt and v021.end_dt)
left join dds.nsi_f003 f003
    on (eum.mo_id::text = f003.mo_cd and l.period between f003.start_dt and f003.end_dt)
distributed by (doc_ods_id);