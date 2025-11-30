create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    nextval('{{params.dds_schema}}.{{params.table_name}}_id_seq'::regclass) as id,
    stg.id as sl_id,
    u.idserv as serv_b_id,
    case
        when u.lpu_id is null then 0
        when f003.id is null then -1
        else f003.id
    end as lpu_id,
    u.lpu_id as lpu_id_ods,
    u.lpu_1 as lpu_reg_cd,
    u.podr as podr_cd,
    case
        when u.profil::numeric is null then 0
        when v002.id is null then -1
        else v002.id
    end as profil_id,
    u.profil::numeric as profil_id_ods,
    case
        when u.vid_vme is null then 0
        when v001.id is null then -1
        else v001.id
    end as vid_vme_id,
    u.vid_vme as vid_vme_id_ods,
    u.det::numeric as det_flg,
    u.date_in::date as in_dt,
    u.date_out::date as out_dt,
    u.p_otk::numeric as p_otk_flg,
    case
        when u.ds is null then 0
        when mkb.id is null then -1
        else mkb.id
    end as ds_id,
    u.ds as ds_id_ods,
    -1 as usl_id /*необходимо заполнение после создания общего спр-ка территориальных услуг регионов*/,
    -1 as usl_id_ods,
    u.kol_usl::numeric as kol_usl,
    u.tarif::numeric as tarif,
    u.sumv_usl::numeric as sumv_usl,
    case
        when u.prvs::numeric is null then 0
        when v021.id is null then -1
        else v021.id
    end as prvs_id,
    u.prvs::numeric as prvs_id_ods,
    u.code_md as md_cd,
    u.npl::numeric as npl_cd,
    u.comentu,
    stg.region_cd,
    {{params.period_cd}} as period_cd, 
    case 
	    when (cu2.id is not null) and (cu.id is null) and u.code_ua is not null then u.code_ua  
        else u.code_usl
    end usl_cd, --DMP-6233 (дополнение)	
    u.ods_id as uslid,
    coalesce(case 
        when (cu2.id is not null) and (cu.id is null) then cu2.id
        when u.code_ua is null then 0
        when cu.id is null then -1
        else cu.id
    end, 0) as centr_usl_id, --DMP-6233 (дополнение)
    u.code_ua as centr_usl_id_ods,
    0 as gen_flg,
    u.zl_list_id,
    l.period as period,
    stg.master_person_id,
    u.ods_id,
    u.zl_list_id doc_ods_id,
	u.usl_level::numeric as usl_level_cd
from {{params.ods_schema}}.sl_usl u
inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = u.zl_list_id
left join stage.sl_{{params.temp_suffix}} stg on (u.zl_list_id = stg.zl_list_id and u.slid = stg.slid)
left join dds.nsi_centr_usl cu on (
    cu.cd = u.code_ua and l.period between cu.start_dt and cu.end_dt --DMP-6233 (дополнение)
)
left join dds.nsi_centr_usl cu2 on (
    cu2.cd = u.code_usl and l.period between cu2.start_dt and cu2.end_dt --DMP-6233 (дополнение)
)
left join dds.nsi_f003 f003 on (f003.mo_cd = u.lpu_id and l.period between f003.start_dt and f003.end_dt)
left join dds.nsi_v002 v002 on (v002.b_id = u.profil::numeric and l.period between v002.start_dt and v002.end_dt)
left join dds.nsi_v001 v001 on (v001.cd = u.vid_vme and l.period between v001.start_dt and v001.end_dt 
    and v001.active_flg = 1)
left join dds.nsi_mkb10 mkb on (mkb.cd = u.ds and l.period between mkb.start_dt and mkb.end_dt
    /*and mkb.active_flg = 1*/) -- DMP-5591
left join dds.nsi_v021 v021 on (v021.b_id = u.prvs::numeric and l.period between v021.start_dt and v021.end_dt)
distributed by (doc_ods_id);