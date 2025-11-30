create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    stg.id as sl_id,
    case
        when sk.n_ksg is null then 0
        when v023.id is null then -1
        else v023.id
    end as ksg_id,
    sk.n_ksg ksg_id_ods,
    sk.ver_ksg::numeric as ver_ksg,
    sk.ksg_pg::numeric as ksg_pg_flg,
    sk.koef_z::numeric as koef_z,
    sk.koef_up::numeric as koef_up,
    sk.bztsz::numeric as bztsz,
    sk.koef_d::numeric as koef_d,
    sk.koef_u::numeric as koef_u,
    sk.sl_k::numeric as sl_k_flg,
    sk.it_sl::numeric as it_sl,
    sk.ods_id as ksg_kpg_id,
    case
        when ((sk.n_ksg is null) and (sk.n_kpg is null)) then 0
        when v026.id is null then -1
        else v026.id
    end as kpg_id, 
    sk.n_kpg kpg_id_ods,
    sk.n_kpg,
    cast(null as text) as gr,
    sk.zl_list_id,
    l.period,
    stg.master_person_id,
    sk.ods_id,
    sk.zl_list_id doc_ods_id
from {{params.ods_schema}}.sl_ksg sk
inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = sk.zl_list_id
inner join stage.sl_{{params.temp_suffix}} stg on (sk.zl_list_id = stg.zl_list_id and sk.slid = stg.slid)
left join dds.nsi_v023 v023 on (
    v023.cd = sk.n_ksg
    and v023.koef_z = sk.koef_z::numeric
    and cast(sk.ver_ksg::numeric || '-' || substr(cast(l.period as text), 6, 2) || '-01' as date)
        between v023.start_dt and v023.end_dt)
left join dds.nsi_v026 v026 on (
    v026.ump_id = stg.usl_ok_id and v026.cd = sk.n_kpg 
	and (sk.n_ksg is null) and l.period between v026.start_dt and v026.end_dt
)
distributed by (doc_ods_id);