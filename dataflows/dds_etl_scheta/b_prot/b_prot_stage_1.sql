create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    stg.id as onk_sl_id,
    case
        when (bp.prot::numeric is null) then 0
        when n001.id is null then -1
        else n001.id
    end as prot_id,
    bp.prot::numeric as prot_id_ods,
    d_prot::date as prot_dt,
    bp.zl_list_id,
    l.period as period,
    bp.ods_id as src_ods_id,
    stg.master_person_id,
    bp.ods_id,
    bp.zl_list_id doc_ods_id
from {{params.ods_schema}}.onk_b_prot bp
inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = bp.zl_list_id
inner join stage.onk_sl_{{params.temp_suffix}} stg on (bp.zl_list_id = stg.zl_list_id and bp.onk_sl_id = stg.onk_sl_id)
left join dds.nsi_n001 n001 on (n001.b_id = bp.prot::numeric and l.period between n001.start_dt and n001.end_dt)
distributed by (doc_ods_id);