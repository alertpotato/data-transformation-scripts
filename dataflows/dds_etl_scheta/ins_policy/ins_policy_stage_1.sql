create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    stg.id as person_id,
    stg.master_person_id, 
    stg.vpolis_id,
    stg.spolis as spolis,
    stg.npolis as npolis,
    stg.smo_id,
    cast(null as date) as polis_start_dt,
    cast(null as date) as polis_end_dt,
    coalesce(stg.start_dt, '01.01.2000') as start_dt,
    coalesce(stg.end_dt, '01.01.2999') as end_dt,
    zap_id,
    id_pac,
    stg.zl_list_id,
    stg.period,
    stg.ods_id,
    stg.doc_ods_id as doc_ods_id,
    stg.enp,
    stg.smo as smo_cd
from stage.person_{{params.temp_suffix}} stg
distributed by (doc_ods_id);