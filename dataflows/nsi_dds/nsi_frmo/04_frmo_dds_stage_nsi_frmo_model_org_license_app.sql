-- 06.09.2023 Обновление справочников ФРМО
-- Филова ЕВ
-- описание реализации в wiki - https://wiki.element-lab.ru/pages/viewpage.action?pageId=55788993
-- ссылка на задачу с постановкой - https://jira.element-lab.ru/browse/KMP-1381
-- ссылка на git - https://git.element-lab.ru/etl/dwh_scripts/-/blob/main/user_folders/evfilova/jira/KMP-1381/01_frmo_dds_stage.sql

-- Создание временной таблицы для nsi_frmo_model_org_license_app (приложения к лицензиям)
create table stage.nsi_frmo_model_org_license_app with (appendoptimized=true, orientation=column, compresstype=zstd) as
select oe_oid
    , lae_object_id
    , d.id d_id
    , case when d.id is null then nextval('dds.nsi_frmo_model_org_license_app_seq'::regclass) else d.id end id
    , la.__id src_id
    , la.status status
    , null addr_ap_id -- пока нет справочников ГАР 
    , null addr_house_id -- пока нет справочников ГАР
    , t326.id type_id
    , la.services services_cd
    , o.start_dt
    , o.end_dt
    , o.lae_id src_ext_id
    , o.lae_org_license_id src_org_license_id
    , null src_version
    , null dict_code
    , now() insert_dttm
    , now() update_dttm
    , o.rn
    , ld.src_ext_id ld_src_ext_id
    , o.lae_org_license_id o_lae_org_license_id
    , ld.id org_license_id
from ( -- подселект для устранения дублей
    select  oe.oid oe_oid
        , row_number() over(
            partition by oe.oid, le.__object_id, lae.__object_id  order by oe."__creation_date", lae."__id"
        ) rn
        , first_value(oe."__deactivate_date") over(
            partition by oe.oid, le.__object_id, lae.__object_id  order by oe."__creation_date" desc, lae."__id" desc
        ) end_dt    
        ,__org_license_id lae_org_license_id
        , oe.__object_id __ext_id
        , oe.oid
        , oe."__creation_date" start_dt
        , oe."__deactivate_date" 
        , oe."__request_id"
        , oe."__active"
        , le."__id"
        , le."__object_id"
        , le."__org_id"
        , le."__creation_date" 
        , lae.__object_id lae_object_id
        , lae."__id" lae_id
    from ods_nsi.frmo_model_org_org_ext_ext oe
    inner join ods_nsi.frmo_model_org_license_ext_ext le  on  oe.__id = le.__org_id   
    inner join ods_nsi.frmo_model_org_license_app_ext_ext lae on le.__id = lae.__org_license_id 
) o 
left join ods_nsi.frmo_model_org_license_app_ext la on la.__id = o.lae_object_id
left join dds.nsi_rmz_99_2_326 t326 
    on
        t326.b_id = (la.type::json->>'code')::int and  o.__creation_date::date >= t326.start_dt 
        and coalesce(o.__creation_date::date, '2999-01-01') <= t326.end_dt
full join dds.nsi_frmo_model_org_license_app d on o.lae_id = d.src_ext_id 
left join stage.nsi_frmo_model_org_license ld on ld.src_ext_id =  o.lae_org_license_id    
where rn = 1 --избавление от дублей
distributed by (id);