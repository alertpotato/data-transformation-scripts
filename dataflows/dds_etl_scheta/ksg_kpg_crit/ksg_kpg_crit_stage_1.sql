create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    stg.id as ksg_kpg_id,
    case
        when kk.crit is null then 0
        when v024.id is null then -1
        else v024.id
    end as crit_id, 
    kk.crit crit_id_ods,
    kk.crit,
    kk.zl_list_id,
    kk.period,
    kk.id as src_ods_id,
    kk.doc_ods_id,
    stg.master_person_id,
    kk.id ods_id 
from (
    select
        zl_list_id,
        l.period as period,
        ksg_kpg_id,
        (regexp_matches(crit, '(sh[\w[[:punct:]]*)'))[1] as crit,
        z.ods_id as id,
        z.zl_list_id doc_ods_id
    from {{params.ods_schema}}.ksg_crit z
    inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = z.zl_list_id
    ) kk
inner join stage.ksg_kpg_{{params.temp_suffix}} stg on (kk.zl_list_id = stg.zl_list_id and kk.ksg_kpg_id = stg.ksg_kpg_id)
left join dds.nsi_v024 v024 on (
        lower(trim(v024.cd)) = lower(trim(regexp_replace(kk.crit, '^[[:digit:]]*(.*)$', '\1')))
        and kk.period between v024.start_dt and v024.end_dt
    )
distributed by (doc_ods_id);