create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    stg.id as onk_sl_id,
    bd.diag_date::date as diag_dt,
    bd.diag_tip::numeric as diag_tip_cd,
    case
        when (bd.diag_tip::numeric = 1 and bd.diag_code::numeric is null) then 0
        when n007.id is null then -1
        else n007.id
    end as diag_mrf_id,
    case
        when (bd.diag_tip::numeric = 2 and bd.diag_code::numeric is null) then 0
        when n010.id is null then -1
        else n010.id
    end as diag_igh_id,
    case
        when (bd.diag_tip::numeric = 1 and bd.rec_rslt::numeric = 1 and bd.diag_rslt::numeric is null) then 0
        when n008.id is null then -1
        else n008.id
    end as diag_rslt_mrf_id,
    case
        when (bd.diag_tip::numeric = 2 and bd.rec_rslt::numeric = 1 and bd.diag_rslt::numeric is null) then 0
        when n011.id is null then -1
        else n011.id
    end as diag_rslt_igh_id,
    bd.diag_code::numeric as diag_mrf_id_ods,
    bd.diag_code::numeric as diag_igh_id_ods,
    bd.diag_rslt::numeric as diag_rslt_mrf_id_ods,
    bd.diag_rslt::numeric as diag_rslt_igh_id_ods, 
    bd.rec_rslt::numeric as rec_rslt_flg,
    bd.zl_list_id,
    l.period as period,
    bd.ods_id as src_ods_id,
    stg.master_person_id,
    bd.ods_id,
    bd.zl_list_id doc_ods_id
from {{params.ods_schema}}.onk_b_diag bd
inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = bd.zl_list_id
inner join stage.onk_sl_{{params.temp_suffix}} stg on (bd.zl_list_id = stg.zl_list_id and bd.onk_sl_id = stg.onk_sl_id)
left join dds.nsi_n007 n007
    on (
        n007.b_id = bd.diag_code::numeric and bd.diag_tip::numeric = 1 and l.period between n007.start_dt 
        and n007.end_dt
    )
left join dds.nsi_n010 n010
    on (
        n010.b_id = bd.diag_code::numeric and bd.diag_tip::numeric = 2 and l.period between n010.start_dt 
        and n010.end_dt
    )
left join dds.nsi_n008 n008
    on (
        n008.b_id = bd.diag_rslt::numeric and bd.diag_tip::numeric = 1 and l.period between n008.start_dt 
        and n008.end_dt
    )
left join dds.nsi_n011 n011
    on (
        n011.b_id = bd.diag_rslt::numeric and bd.diag_tip::numeric = 2 and l.period between n011.start_dt 
        and n011.end_dt
    )
distributed by (doc_ods_id);