create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    stg.id as lek_pr_id,
    case
        when cast(ld.ed_izm as numeric) is null then 0
        when izm.id is null then -1
        else izm.id
    end as ed_izm_id,
    cast(ld.ed_izm as numeric) as ed_izm_id_ods,
    ld.dose_inj,
    case
        when cast(ld.method_inj as numeric) is null then 0
        when met.id is null then -1
        else met.id
    end as method_inj_id,
    cast(ld.method_inj as numeric) as method_inj_id_ods,
    ld.col_inj,
    ld.lek_dose_id,
    ld.zl_list_id,
    ld.period,
    stg.master_person_id,
    ld.ods_id,
    ld.doc_ods_id
from (
    select
        case
            when ed_izm ~ '^[-+]?[0-9]*\.?[0-9]+$' then cast(ed_izm as numeric)
            when ed_izm is null then null
            else -1
        end as ed_izm,
        case when z.dose_inj::numeric > 10 ^ 7 then null else z.dose_inj::numeric end as dose_inj,
        method_inj,
        z.col_inj::numeric,
        zl_list_id,
        z.ods_id as lek_dose_id,
        lek_id,
       l.period as period,
        z.ods_id,
        z.zl_list_id doc_ods_id
    from {{params.ods_schema}}.lek_dose z
    inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = z.zl_list_id
) ld
inner join stage.lek_pr_{{params.temp_suffix}} stg on (ld.zl_list_id = stg.zl_list_id and ld.lek_id = stg.lek_pr_id)
left join dds.nsi_ed_izm izm
    on (izm.b_id = cast(ld.ed_izm as numeric) and ld.period between izm.start_dt and izm.end_dt)
left join dds.nsi_method_inj met
    on (met.b_id = cast(ld.method_inj as numeric) and ld.period between met.start_dt and met.end_dt)
distributed by (doc_ods_id);
