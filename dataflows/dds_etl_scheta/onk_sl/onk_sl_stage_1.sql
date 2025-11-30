create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    stg.id as sl_id,
    case
        when so.ds1_t::numeric is null then 0
        when n018.id is null then -1
        else n018.id
    end as ds1_t_id,
    so.ds1_t::numeric ds1_t_id_ods,
    
    case
        when so.stad::numeric is null then 0
        when n002.id is null then -1
        else n002.id
    end as stad_id,
    so.stad::numeric stad_id_ods,
    
    case
        when so.onk_t::numeric is null then 0
        when n003.id is null then -1
        else n003.id
    end as onk_t_id,
    so.onk_t::numeric onk_t_id_ods,
    case
        when so.onk_n::numeric is null then 0
        when n004.id is null then -1
        else n004.id
    end as onk_n_id,
    so.onk_n::numeric onk_n_id_ods,
    case
        when so.onk_m::numeric is null then 0
        when n005.id is null then -1
        else n005.id
    end as onk_m_id, 
    so.onk_m::numeric onk_m_id_ods,
    so.mtstz::numeric as mtstz_flg,
    so.sod::numeric as sod,
    so.k_fr::numeric as k_fr,
    so.wei::numeric as wei,
    so.hei::numeric as hei,
    so.bsa::numeric as bsa,
    so.ods_id as onk_sl_id,
    so.zl_list_id,
    l.period as period,
    stg.master_person_id,
    so.ods_id,
    so.zl_list_id doc_ods_id
from {{params.ods_schema}}.sl_onk so
inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = so.zl_list_id
inner join stage.sl_{{params.temp_suffix}} stg on (so.zl_list_id = stg.zl_list_id and so.slid = stg.slid)
left join dds.nsi_n018 n018 ON (n018.b_id = so.ds1_t::numeric and l.period between n018.start_dt and n018.end_dt)
left join dds.nsi_n002 n002 ON (n002.b_id = so.stad::numeric and l.period between n002.start_dt and n002.end_dt)
left join dds.nsi_n003 n003 ON (n003.b_id = so.onk_t::numeric and l.period between n003.start_dt and n003.end_dt)
left join dds.nsi_n004 n004 ON (n004.b_id = so.onk_n::numeric and l.period between n004.start_dt and n004.end_dt)
left join dds.nsi_n005 n005 ON (n005.b_id = so.onk_m::numeric and l.period between n005.start_dt and n005.end_dt)
distributed by (doc_ods_id);