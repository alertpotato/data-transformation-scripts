create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    sl.id as sl_id,
    case
        when cast(sl.ds0 as text) is null then 0
        when mkb10.id is null then -1
        else mkb10.id
    end as ds_id,
    cast(sl.ds0 as text) as ds_id_ods,
    0 as ds_v_cd,
    0 as ds_pr_flg,
    sl.zl_list_id,
    sl.period,
    sl.slid as src_ods_id,
    sl.master_person_id,
    sl.ods_id,
    sl.doc_ods_id,
    sl.dn_id, 
    dn_id_ods::text dn_id_ods
from stage.sl_{{params.temp_suffix}} sl
left join dds.nsi_mkb10 mkb10 on (mkb10.cd = sl.ds0 
    and sl.period between mkb10.start_dt and mkb10.end_dt 
    and mkb10.active_flg = 1)
where sl.ds0 is not null --!! ДМП-2757
union all
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    sl.id as sl_id,
    case
        when cast(sl.ds1 as text) is null then 0
        when mkb10.id is null then -1
        else mkb10.id
    end as ds_id,
    sl.ds1 as ds_id_ods,
    1 as ds_v_cd,
    coalesce(sl.ds1_pr, 0) as ds_pr_flg,
    sl.zl_list_id,
    sl.period,
    sl.slid as src_ods_id,
    sl.master_person_id,
    sl.ods_id,
    sl.doc_ods_id,
    sl.dn_id, 
    dn_id_ods::text dn_id_ods
from stage.sl_{{params.temp_suffix}} sl
left join dds.nsi_mkb10 mkb10 on (mkb10.cd = sl.ds1 and 
sl.period between mkb10.start_dt and mkb10.end_dt /*and mkb10.active_flg = 1*/) --DMP-5591
union all
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    sl.id as sl_id,
    case
        when cast(d2.ds2 as text) is null then 0
        when mkb10.id is null then -1
        else mkb10.id
    end as ds_id,
    d2.ds2 as ds_id_ods,
    2 as ds_v_cd,
    coalesce(d2.ds2_pr::numeric, 0) as ds_pr_flg,
    d2.zl_list_id,
    l.period as period,
    d2.ods_id as src_ods_id,
    sl.master_person_id,
    d2.ods_id,
    d2.zl_list_id doc_ods_id,
    case 
        when d2.pr_ds2_n is null then 0
        when nd.id is null then -1
        else nd.id
    end as dn_id, d2.pr_ds2_n::text dn_id_ods
from {{params.ods_schema}}.sl_ds2_n d2
inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = d2.zl_list_id
left join stage.sl_{{params.temp_suffix}} sl on sl.slid = d2.slid
left join dds.nsi_mkb10 mkb10 on (mkb10.cd = d2.ds2 
and l.period between mkb10.start_dt and mkb10.end_dt /*and mkb10.active_flg = 1*/) --DMP-5591
left join dds.nsi_dn nd on (nd.id = d2.pr_ds2_n::numeric and l.period between nd.start_dt and nd.end_dt)
union all
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    sl.id as sl_id,
    case
        when cast(d3.ds3 as text) is null then 0
        when mkb10.id is null then -1
        else mkb10.id
    end as ds_id,
    d3.ds3 as ds_id_ods,
    3 as ds_v_cd,
    coalesce(d3.ds3_pr::numeric, 0) as ds_pr_flg,
    d3.zl_list_id,
    l.period as period,
    d3.ods_id as src_ods_id,
    sl.master_person_id,
    d3.ods_id,
    d3.zl_list_id doc_ods_id,
    case 
        when d3.pr_ds3_n is null then 0
        when nd.id is null then -1
        else nd.id
    end as dn_id, 
    d3.pr_ds3_n::text dn_id_ods    
from {{params.ods_schema}}.sl_ds3_n d3
inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = d3.zl_list_id
left join stage.sl_{{params.temp_suffix}} sl on sl.slid = d3.slid
left join dds.nsi_mkb10 mkb10 
    on (
        mkb10.cd = d3.ds3 and l.period between mkb10.start_dt and mkb10.end_dt
        --and mkb10.active_flg = 1 --DMP-5591
    )
left join dds.nsi_dn nd on (nd.id = d3.pr_ds3_n::numeric and l.period between nd.start_dt and nd.end_dt)
distributed by (doc_ods_id);