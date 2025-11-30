create table stage.{{params.table_name}}_{{params.temp_suffix}} as 
 select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    sl.id as sl_id,
    sc.dt_cons::date as cons_dt,
    case
        when cast(sc.pr_cons as numeric) is null then 0
        when n019.id is null then -1
        else n019.id
    end as pr_cons_id,
    cast(sc.pr_cons as numeric) as pr_cons_id_ods,
    sc.zl_list_id,
    l.period as period,
    sc.ods_id as src_ods_id,
    sl.master_person_id,
    sc.ods_id,
    sc.zl_list_id doc_ods_id
from {{params.ods_schema}}.sl_cons sc
inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = sc.zl_list_id
left join stage.sl_{{params.temp_suffix}} sl on sl.slid = sc.slid
left join dds.nsi_n019 n019 on (n019.b_id = sc.pr_cons::numeric and l.period between n019.start_dt and n019.end_dt)
distributed by (doc_ods_id);