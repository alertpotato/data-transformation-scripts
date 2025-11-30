create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    ol.lek_pr_type_cd,
    ol.sl_id /*идентификатор случая*/,
    ol.onk_usl_id,
    case
        when ol.regnum is null then 0
        when n020.id is null then -1
        else n020.id
    end as regnum_id,
    ol.regnum regnum_id_ods,
    case
        when (ol.lek_pr_type_cd = 1 and ol.code_sh is null) then 0
        when v024.id is null then -1
        else v024.id
    end as code_sh_id, ol.code_sh code_sh_id_ods,
    ol.lek_pr_type_cd lek_pr_type_cd_id_ods,
   
    cast(null as text) as mark_cd /*рмп*/,
    ol.date_inj as inj_dt,
    cast(null as text) as dose_inj,
    case
        when (ol.lek_pr_type_cd = 1 and ol.covid19_sh_id is null) then 0
        when v032.id is null then -1
        else v032.id
    end as covid19_sh_id,
    ol.covid19_sh_id as covid19_sh_id_ods,
    ol.lek_pr_id,
    ol.zl_list_id,
    ol.period,
    ol.src_ods_id,
    ol.master_person_id,
    ol.ods_id,
    ol.doc_ods_id
from (
    select
        2 as lek_pr_type_cd,
        o.regnum,
        o.code_sh,
        cast(null as text) as covid19_sh_id,
        i.date_inj::date as date_inj,
        cast(null as numeric) as sl_id,
        stg.id as onk_usl_id,
        l.period as period,
        stg.zl_list_id,
        cast(null as text) as lek_pr_id,
        o.ods_id as src_ods_id,
        stg.master_person_id,
        o.ods_id,
        o.zl_list_id doc_ods_id
    from {{params.ods_schema}}.onk_usl_lek o
    inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = o.zl_list_id
    inner join {{params.ods_schema}}.onk_usl_lek_inj i on o.zl_list_id = i.zl_list_id and o.ods_id = i.lek_pr_id
    inner join stage.onk_usl_{{params.temp_suffix}} stg 
        on (o.zl_list_id = stg.zl_list_id and o.onk_usl_id = stg.onk_usl_id)
    union all
    select
        1 as lek_pr_type_cd,
        sl.regnum,
        cast(null as text) as code_sh,
        sl.code_sh as covid19_sh_id,
        sl.data_inj::date as data_inj,
        stg.id as sl_id,
        cast(null as numeric) as onk_usl_id,
        l.period as period,
        stg.zl_list_id,
        sl.ods_id as lek_pr_id,
        sl.ods_id as src_ods_id,
        stg.master_person_id,
        sl.ods_id,
        sl.zl_list_id doc_ods_id
    from {{params.ods_schema}}.sl_lek sl
    inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = sl.zl_list_id
    inner join stage.sl_{{params.temp_suffix}} stg on (sl.zl_list_id = stg.zl_list_id and sl.slid = stg.slid)
) ol
left join dds.nsi_n020 n020 on (n020.cd = ol.regnum and ol.period between n020.start_dt and n020.end_dt)
left join dds.nsi_v024 v024
    on (
        lower(trim(v024.cd)) = lower(trim(regexp_replace(ol.code_sh, '^[[:digit:]]*(.*)$', '\1')))
        and ol.period between v024.start_dt and v024.end_dt
    )
left join dds.nsi_v032 v032
    on (v032.cd = ol.covid19_sh_id and ol.period between v032.start_dt and v032.end_dt)
distributed by (doc_ods_id);