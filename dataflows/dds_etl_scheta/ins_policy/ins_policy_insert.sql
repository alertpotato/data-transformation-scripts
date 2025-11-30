insert into {{params.dds_schema}}.{{params.table_name}} (
    id, person_id, master_person_id, vpolis_id, spolis, npolis, smo_id, polis_start_dt, polis_end_dt, start_dt,
    end_dt, insert_dttm, update_dttm, enp, smo_cd
)
select
    stg.id,
    stg.person_id,
    stg.master_person_id,
    stg.vpolis_id,
    substr(stg.spolis, 1, 100),
    substr(stg.npolis, 1, 100),
    stg.smo_id,
    cast(null as date) /*поле  polis_start_dt должно заполняться на основании ферзл*/,
    cast(null as date) /*поле polis_end_dt должно заполняться на основании ферзл*/,
    stg.start_dt,
    stg.end_dt,
    now(),
    now(),
    enp,
    smo_cd
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id;