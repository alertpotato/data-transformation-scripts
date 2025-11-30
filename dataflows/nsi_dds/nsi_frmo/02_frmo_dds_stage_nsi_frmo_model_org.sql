-- 06.09.2023 Обновление справочников ФРМО
-- Филова ЕВ
-- описание реализации в wiki - https://wiki.element-lab.ru/pages/viewpage.action?pageId=55788993
-- ссылка на задачу с постановкой - https://jira.element-lab.ru/browse/KMP-1381
-- ссылка на git - https://git.element-lab.ru/etl/dwh_scripts/-/blob/main/user_folders/evfilova/jira/KMP-1381/01_frmo_dds_stage.sql

--Создание временной таблицы для dds.nsi_frmo_model_org_org (организации)
create table stage.nsi_frmo_model_org with (appendoptimized=true, orientation=column, compresstype=zstd) as
select nextval('dds.nsi_frmo_model_org_org_seq'::regclass) id
    , d.id d_id
    , d.start_dt d_start_dt
    , o.__id src_id
    , e.__id src_ext_id
    , o.oid b_id
    , case when o.oid is not null and t1461.id is null then -1 else t1461.id end cd
    , t206_addr.id addr_region_id 
    , o.address add_guid
    , o.cadastral_number cadastral_num
    , o.latitude latitude
    , o.longitude longitude
    , o.post_index post_index
    , t251.id edu_org_id 
    , o.email email
    , o.founder founder
    , o.health_care_conditions mc_conditions_cd
    , o.kpp kpp
    , null legal_address_id -- как будет справочник ГАР, добавятся значения
    , t289.id mo_agency_kind_id
    , t773.id mo_dept_id
    , t298.id mo_level_id 
    , o.name_full full_name
    , o.name_short short_name
    , o.ogrn ogrn
    , t737.id opf_id
    , t588.id org_type_id
    , t289_pr.id profile_agency_kind_id 
    , t206.id region_id
    , o.site site
    , t293.id terr_feature_id
    , o.cert_date cert_dt
    , o.cert_number cert_num
    , o.cert_series cert_series
    , o.inn inn
    , o.ogrn_date orgn_dt
    , o.reg_date reg_dt
    , o.reg_org reg_org
    , o.reg_org_address reg_org_address
    , o.reg_org_name reg_org_name
    , e.__creation_date start_dt
    , e.end_dt
    , e.__request_id src_version 
    , null dict_code
    , now() insert_dttm
    , now() update_dttm
from ( -- подселект для устранения дублей
    select o."__id"
        , o."__object_id"
        , o."__creation_date"
        , o."__deactivate_date"
        , o."__request_id"
        , o."__active"
        , o."oid"
        , row_number() over(partition by oid, "__object_id" order by "__creation_date") rn
        , first_value("__deactivate_date") over (
            partition by oid, "__object_id" order by "__creation_date" desc
        ) end_dt
    from ods_nsi.frmo_model_org_org_ext_ext o 
    where o."__creation_date" > (
        select coalesce(max(start_dt), '2000-01-01 00:00:00.00') 
        from dds.nsi_frmo_model_org_license nfmol 
        where insert_dttm < now()
    )
) e
join ods_nsi.frmo_model_org_org_ext o on o.__id = e.__object_id
left join dds.nsi_rmz_99_2_206 t206_addr
    on
       t206_addr.b_id = (o.addr_region::json->>'code')::int and  e.__creation_date >= t206_addr.start_dt 
       and coalesce(e.__creation_date, '2999-01-01') <= t206_addr.end_dt 
left join dds.nsi_rmz_99_2_206 t206
    on
       t206.b_id = (o.region::json->>'code')::int and  e.__creation_date >= t206.start_dt 
       and coalesce(e.__creation_date, '2999-01-01') <= t206.end_dt 
left join dds.nsi_rmz_99_2_293 t293
    on
       t293.b_id = (o.territorial_feature::json->>'code')::int and  e.__creation_date >= t293.start_dt 
       and coalesce(e.__creation_date, '2999-01-01') <= t293.end_dt 
left join dds.nsi_rmz_99_2_588 t588
    on
       t588.b_id = (o.org_type::json->>'code')::int and  e.__creation_date >= t588.start_dt 
       and coalesce(e.__creation_date, '2999-01-01') <= t588.end_dt 
left join dds.nsi_rmz_11_1461 t1461
    on
       t1461.cd = o.oid and  e.__creation_date::date >= t1461.start_dt 
       and coalesce(e.__creation_date::date, '2999-01-01') <= t1461.end_dt
left join dds.nsi_rmz_2_1_1_737 t737
    on
       t737.cd = (o.opf::json->>'code') and  e.__creation_date::date >= t737.start_dt 
       and coalesce(e.__creation_date::date, '2999-01-01') <= t737.end_dt
left join dds.nsi_rmz_99_2_298 t298
    on
       t298.b_id = (o.mo_level::json->>'code')::int and  e.__creation_date::date >= t298.start_dt 
       and coalesce(e.__creation_date::date, '2999-01-01') <= t298.end_dt
left join dds.nsi_rmz_2_1_1_773 t773
    on
       t773.b_id = (o.mo_dept::json->>'code')::int and  e.__creation_date::date >= t773.start_dt 
       and coalesce(e.__creation_date::date, '2999-01-01') <= t773.end_dt
left join dds.nsi_rmz_99_2_289 t289_pr
    on
       t289_pr.b_id = (o.profile_agency_kind::json->>'code')::int and  e.__creation_date::date >= t289_pr.start_dt 
       and coalesce(e.__creation_date::date, '2999-01-01') <= t289_pr.end_dt
left join dds.nsi_rmz_99_2_289 t289
    on
       t289.b_id = (o.mo_agency_kind::json->>'code')::int and  e.__creation_date::date >= t289.start_dt 
       and coalesce(e.__creation_date::date, '2999-01-01') <= t289.end_dt
left join dds.nsi_rmz_99_2_251 t251
    on
       t251.b_id = (o.educational_org_type::json->>'code')::int and  e.__creation_date::date >= t251.start_dt 
       and coalesce(e.__creation_date::date, '2999-01-01') <= t251.end_dt
full join dds.nsi_frmo_model_org_org d on d.b_id = o.oid and d.start_dt =o."__creation_date" 
where rn = 1 -- избавление от дублей
distributed by (id);
