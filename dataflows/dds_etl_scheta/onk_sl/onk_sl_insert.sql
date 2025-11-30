insert into {{params.dds_schema}}.{{params.table_name}} (
    id, sl_id, ds1_t_id, stad_id, onk_t_id, onk_n_id, onk_m_id, mtstz_flg, sod, k_fr, wei,
    hei, bsa, insert_dttm, update_dttm, region_cd, period_cd, master_person_id, src_ods_id
)
select
    stg.id,
    coalesce(stg.sl_id, 0),
    stg.ds1_t_id,
    stg.stad_id,
    stg.onk_t_id,
    stg.onk_n_id,
    stg.onk_m_id,
    stg.mtstz_flg,
    stg.sod,
    stg.k_fr,
    case when stg.wei > 10 ^ 3 then null else stg.wei end,
    case when stg.hei > 10 ^ 3 then null else stg.hei end,
    case when stg.bsa > 10 then null else stg.bsa end,
    now(),
    now(),
    {{params.region_cd}},
    {{params.period_cd}},
    stg.master_person_id,
    stg.onk_sl_id
from stage.{{params.table_name}}_{{params.temp_suffix}} stg
inner join stage.doc_ods_id_for_ins_{{params.temp_suffix}} as dld on dld.doi = stg.doc_ods_id;