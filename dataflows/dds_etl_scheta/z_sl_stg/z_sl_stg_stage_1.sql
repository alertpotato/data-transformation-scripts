create table stage.{{params.table_name}}_{{params.temp_suffix}} as
select
    coalesce(cast(z.idcase as text), '') as case_b_id,
    case
        when z.usl_ok::numeric is null then 0
        when v006.id is null then -1
        else v006.id
    end as usl_ok_id,
    z.usl_ok::numeric as usl_ok, 
    z.usl_ok::numeric usl_ok_id_ods,
    case
        when z.vidpom is null then 0
        when v008.id is null then -1
        else v008.id
    end as vidpom_id, 
    z.vidpom::numeric vidpom_id_ods,
    z.vidpom::numeric as vidpom,
    case
        when z.for_pom::numeric is null then 0
        when v014.id is null then -1
        else v014.id
    end as for_pom_id, 
    z.for_pom::numeric for_pom_id_ods,
    z.for_pom::numeric as for_pom, 
    case
        when z.npr_mo is null then 0
        when f003.id is null then -1
        else f003.id
    end as npr_mo_id, 
    z.npr_mo npr_mo_id_ods,
    z.npr_mo as npr_mo,
    z.npr_date::date as npr_dt,
    case
        when z.lpu_id is null then 0
        when f3.id is null then -1
        else f3.id
    end as lpu_id, 
    z.lpu_id as lpu_id_ods,
    z.vbr::numeric as vbr_flg,
    z.date_z_1::date as z_1_dt,
    z.date_z_2::date as z_2_dt,
    z.kd_z::numeric as kd_z,
    case when z.disp_type is null then
        case
            when z.rslt::numeric is null then 0
            when v009.id is null then -1
            else v009.id
        end 
    else 0 end  as rslt_id, 
    case when z.disp_type is null then
    z.rslt::numeric -- Нужно будет убрать
    else null end as rslt_id_ods,
    z.rslt::numeric as rslt,
    z.p_otk::numeric as p_otk_flg,
    case when z.disp_type is not null then
        case
            when z.rslt::numeric is null then 0
            when v017.id is null then -1
            else v017.id
        end 
    else 0 end  as rslt_d_id,
    case when z.disp_type is not null then
    z.rslt::numeric 
    else null end as rslt_d_id_ods,
        
    z.rslt_d::numeric as rslt_d, -- Нужно будет убрать
    case
        when z.ishod::numeric is null then 0
        when v012.id is null then -1
        else v012.id
    end as ishod_id, 
    z.ishod::numeric ishod_id_ods,
    z.ishod::numeric as ishod,
    z.vb_p::numeric as vb_p_flg,
    case
        when z.idsp::numeric is null then 0
        when v010.id is null then -1
        else v010.id
    end as sp_id, 
    z.idsp::numeric sp_id_ods,
    z.idsp::numeric as idsp,
    COALESCE(z.sumv::numeric, 0) as sumv,
    z.oplata::numeric as oplata_cd,
    COALESCE(z.sump::numeric, 0) as sump,
    z.sank_it::numeric, -- !!ЭТОТ АЛГОРИТМ НЕ УЧИТЫВАЕТСЯ ПРИ ВСТАВКЕ В ТАБЛИЦУ DMP-2254
    z.tfoms as region_cd,
    {{params.period_cd}} as period_cd,
    z.zap_id,
    z.zl_list_id,
    z.zl_list_id doc_ods_id,
    l.period as period,
    z.ods_id,
    z.p_disp2::numeric p_disp2_flg,
    z.fin_type::numeric fin_type_cd,
    case
        when z.disp_type is null then 0
        when v016.id is null then -1
        else v016.id
    end as disp_id, z.disp_type disp_id_ods,
    case
        when z.npr_mo is null then 0
        when mo.id is null then -1
        else mo.id
    end as npr_mo_s_id,
    case
        when z.lpu is null then 0
        when mo.id is null then -1
        else mo.id
    end as mo_s_id 
from {{params.ods_schema}}.zap_z_sl z
inner join stage.head_zl_list_{{params.temp_suffix}} l on l.doc_ods_id = z.zl_list_id
left join dds.nsi_v016 v016 on (v016.cd = z.disp_type and l.period between v016.start_dt and v016.end_dt)
left join dds.nsi_v006 v006 on (v006.b_id = z.usl_ok::numeric and l.period between v006.start_dt and v006.end_dt)
left join dds.nsi_v008 v008 on (v008.b_id = z.vidpom::numeric and l.period between v008.start_dt and v008.end_dt)
left join dds.nsi_v014 v014 on (v014.b_id = z.for_pom::numeric and l.period between v014.start_dt and v014.end_dt)
left join dds.nsi_f003 f003 ON (f003.mo_cd = z.npr_mo and l.period between f003.start_dt and f003.end_dt)
left join dds.nsi_f003 f3 ON (f3.mo_cd = z.lpu and l.period between f3.start_dt and f3.end_dt)
left join dds.nsi_v009 v009 on (v009.b_id = z.rslt::numeric and l.period between v009.start_dt and v009.end_dt)
left join dds.nsi_v017 v017 on (v017.b_id = z.rslt::numeric and l.period between v017.start_dt and v017.end_dt)
left join dds.nsi_v012 v012 on (v012.b_id = z.ishod::numeric and l.period between v012.start_dt and v012.end_dt)
left join dds.nsi_v010 v010 on (v010.b_id = z.idsp::numeric and l.period between v010.start_dt and v010.end_dt)
left join dds.nsi_mo mo_npr ON (mo_npr.b_id = z.npr_mo)
left join dds.nsi_mo mo ON (mo.b_id = z.lpu)
distributed by (doc_ods_id);
