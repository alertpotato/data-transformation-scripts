create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    cast(null as text) as snils_num,
    cast(null as text) as last_name,
    cast(null as text) as first_name,
    cast(null as text) as middle_name,
    case
        when cast(p.pol as numeric) is null then 0
        when v5.id is null then -1
        else v5.id
    end as pol_id, p.pol pol_id_ods,
    cast(pol as numeric) as pol,
    p.dr_pers as birth_dt,
    cast(null as date) as death_dt,
    cast(null as text) as birth_place,
    cast(-1 as numeric) as country_id,
    cast('01.01.2000' as date) as start_dt,
    cast('01.01.2999' as date) as end_dt,
    p.zap_id,
    p.id_pac,
    case
        when p.vpolis is null then 0
        when f008.id is null then -1
        else f008.id
    end as vpolis_id, p.vpolis vpolis_id_ods,
    p.vpolis,
    p.spolis,
    p.npolis,
    case
        when p.smo is null then 0
        when f002.id is null then -1
        else f002.id
    end as smo_id,  p.smo smo_id_ods,
    p.smo,
    p.zl_list_id,
    p.period,
    p.novor,
    p.vnov_d,
    p.ods_id,
    p.zl_list_id doc_ods_id,
    p.enp,
    p.master_person_id	
from stage.zap_patient_stg_{{params.temp_suffix}} p
left join dds.nsi_v005 v5 on (v5.b_id = pol and p.period between v5.start_dt and v5.end_dt)
left join dds.nsi_f002 f002 ON (f002.smo_cd = p.smo and p.period between f002.start_dt and f002.end_dt)
left join dds.nsi_f008 f008 on (f008.b_id = p.vpolis and p.period between f008.start_dt and f008.end_dt)
distributed by (doc_ods_id);
