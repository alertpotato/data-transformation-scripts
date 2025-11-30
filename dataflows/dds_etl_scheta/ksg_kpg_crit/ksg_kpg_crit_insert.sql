INSERT INTO {{params.dds_schema}}.{{params.table_name}} (
id, ksg_kpg_id, crit_id, insert_dttm, update_dttm, master_person_id, region_cd, period_cd, src_ods_id)
select stg.id
  , coalesce(stg.ksg_kpg_id, -1)
  , stg.crit_id
  , now()
  , now()
  , stg.master_person_id
  ,	{{params.region_cd}}
  , {{params.period_cd}}
  , stg.src_ods_id
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id;