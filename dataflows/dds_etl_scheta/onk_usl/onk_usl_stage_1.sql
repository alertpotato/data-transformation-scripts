create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    stg.id as onk_sl_id,
    case
        when (ou.usl_tip::numeric is null) then 0
        when n013.id is null then -1
        else n013.id
    end as usl_tip_id,
    ou.usl_tip::numeric usl_tip_id_ods,
    case
        when (ou.usl_tip::numeric = 1 and ou.hir_tip::numeric is null) then 0
        when n014.id is null then -1
        else n014.id
    end as hir_tip_id,
    ou.hir_tip::numeric hir_tip_id_ods,
    case
        when (ou.usl_tip::numeric = 2 and ou.lek_tip_l is null) then 0
        when n015.id is null then -1
        else n015.id
    end as lek_tip_l_id,
    ou.lek_tip_l::numeric lek_tip_l_id_ods,
    case
        when (ou.usl_tip::numeric = 2 and ou.lek_tip_v::numeric is null) then 0
        when n016.id is null then -1
        else n016.id
    end as lek_tip_v_id,
    ou.lek_tip_v::numeric lek_tip_v_id_ods, 
    ou.pptr::numeric as pptr_flg,
    case
        when (ou.usl_tip::numeric in (3, 4) and ou.luch_tip::numeric is null) then 0
        when n017.id is null then -1
        else n017.id
    end as luch_tip_id,
    ou.luch_tip::numeric luch_tip_id_ods,
    ou.ods_id as onk_usl_id,
    ou.zl_list_id,
    l.period as period,
    stg.master_person_id,
    ou.ods_id,
    ou.zl_list_id doc_ods_id
from {{params.ods_schema}}.onk_usl ou
inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = ou.zl_list_id
inner join stage.onk_sl_{{params.temp_suffix}} stg on (ou.zl_list_id = stg.doc_ods_id and ou.onk_sl_id = stg.onk_sl_id)
left join dds.nsi_n013 n013 
    on ( 
        n013.b_id = ou.usl_tip::numeric and l.period between n013.start_dt 
        and n013.end_dt
    )
left join dds.nsi_n014 n014
    on (
        n014.b_id = ou.hir_tip::numeric 
        and ou.usl_tip::numeric = 1 and l.period between n014.start_dt and n014.end_dt
    )
left join dds.nsi_n015 n015
    on (
        n015.b_id = ou.lek_tip_l::numeric and ou.usl_tip::numeric = 2 
        and l.period between n015.start_dt and n015.end_dt
    )
left join dds.nsi_n016 n016
    on (
        n016.b_id = ou.lek_tip_v::numeric and ou.usl_tip::numeric = 2 and l.period between n016.start_dt 
        and n016.end_dt)
left join dds.nsi_n017 n017 
    on (
         n017.b_id = ou.luch_tip::numeric and l.period between n017.start_dt and n017.end_dt
    )
distributed by (doc_ods_id);