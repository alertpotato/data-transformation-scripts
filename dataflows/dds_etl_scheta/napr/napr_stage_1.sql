create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    sl.id as sl_id,
    sn.napr_date::date as napr_dt,
    case
        when cast(sn.napr_mo as numeric) is null then 0
        when f003.id is null then -1
        else f003.id
    end as napr_mo_id,
    cast(sn.napr_mo as numeric) as napr_mo_id_ods,
    case
        when cast(sn.napr_v as numeric) is null then 0
        when v028.id is null then -1
        else v028.id
    end as napr_v_id,
    cast(sn.napr_v as numeric) as napr_v_id_ods,
    case
        when cast(sn.met_issl as numeric) is null then 0
        when v029.id is null then -1
        else v029.id
    end as met_issl_id,
    cast(sn.met_issl as numeric) as met_issl_id_ods,
    case
        when cast(sn.napr_usl as text) is null then 0
        when v001.id is null then -1
        else v001.id
    end as napr_usl_id,
    cast(sn.napr_usl as text) as napr_usl_id_ods,
    sn.zl_list_id,
    l.period as period,
    sn.ods_id as src_ods_id,
    sl.master_person_id,
    sn.ods_id,
    sn.zl_list_id doc_ods_id,
    case
        when sn.naz_pk::numeric is null then 0
        when v020.id is null then -1
        else v020.id
    end as pk_id, 
    sn.naz_pk pk_id_ods,
     case
        when sn.naz_iddokt::numeric is null then 0
        when v021.id is null then -1
        else v021.id
    end as dokt_id, 
    sn.naz_iddokt dokt_id_ods,
	case
        when sn.naz_pmp is null then 0
        when v2.id is null then -1
        else v2.id
    end as pmp_id,
    sn.naz_pmp pmp_id_ods,
    case
        when sn.napr_mo is null then 0
        when mo.id is null then -1
        else mo.id
    end as napr_mo_s_id
from {{params.ods_schema}}.sl_napr sn
inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = sn.zl_list_id
inner join stage.sl_{{params.temp_suffix}} sl on sl.slid = sn.slid
left join dds.nsi_f003 f003 on (f003.mo_cd = sn.napr_mo and l.period between f003.start_dt and f003.end_dt)
left join dds.nsi_v028 v028 on (v028.b_id = sn.napr_v::numeric and l.period between v028.start_dt and v028.end_dt)
left join dds.nsi_v029 v029 on (v029.b_id = sn.met_issl::numeric and l.period between v029.start_dt and v029.end_dt)
left join dds.nsi_v001 v001 on (v001.cd = sn.napr_usl and l.period between v001.start_dt and v001.end_dt and v001.active_flg = 1)
left join dds.nsi_v020 v020 on (v020.cd =  sn.naz_pk::numeric and l.period between v020.start_dt and v020.end_dt)
left join dds.nsi_v021 v021 on (v021.cd =  sn.naz_iddokt::numeric and l.period between v021.start_dt and v021.end_dt)
left join dds.nsi_v002 v2  on sn.naz_pmp::numeric = v2.cd and l.period between v2.start_dt and v2.end_dt
left join dds.nsi_mo mo on sn.napr_mo = mo.cd
distributed by (doc_ods_id);