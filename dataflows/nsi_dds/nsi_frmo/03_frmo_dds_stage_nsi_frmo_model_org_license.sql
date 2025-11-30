-- 06.09.2023 Обновление справочников ФРМО
-- Филова ЕВ
-- описание реализации в wiki - https://wiki.element-lab.ru/pages/viewpage.action?pageId=55788993
-- ссылка на задачу с постановкой - https://jira.element-lab.ru/browse/KMP-1381
-- ссылка на git - https://git.element-lab.ru/etl/dwh_scripts/-/blob/main/user_folders/evfilova/jira/KMP-1381/01_frmo_dds_stage.sql

--Создание временной таблицы для dds.nsi_frmo_model_org_license (лицензии)
create table stage.nsi_frmo_model_org_license with (appendoptimized=true, orientation=column, compresstype=zstd) as
select case when d.id is null then nextval('dds.nsi_frmo_MODEL_ORG_LICENSE_seq'::regclass) else d.id end id
    , d.id d_id
    , l.__id src_id
    , t318.id activity_id
    , l.license_begin_date begin_lic_dt
    , l.license_date lic_dt
    , l.license_end_date end_lic_dt
    , l.license_number lic_num
    , l.license_series lic_series
    , t328.id license_id
    , t329.id status_id
    , l.app_number app_num
    , l.app_date app_dt
    , l.app_status app_status
    , o.start_dt
    , o. end_dt
    , o.le_id src_ext_id
    , o."__org_id" src_org_id
    , null src_version
    , null dict_code
    , now() insert_dttm
    , now() update_dttm
    , od.id org_id
from ( -- подселект для устранения дублей
    select row_number() over(partition by oe.oid, le."__object_id" order by le."__creation_date", le.__id) rn
    , first_value(oe."__deactivate_date") over (
        partition by oe.oid, le."__object_id" order by oe."__creation_date" desc, le.__id desc
    ) end_dt
    , oe.oid
    , le.__id  le_id
    , oe."__creation_date" start_dt
    , oe."__deactivate_date"
    , oe."__request_id"
    , oe."__active"
    , le."__id"
    , le."__object_id"
    , le."__org_id"
    , le."__creation_date" 
    from ods_nsi.frmo_model_org_org_ext_ext oe
    join ods_nsi.frmo_model_org_license_ext_ext le  on  oe.__id = le.__org_id   
) o 
left join ods_nsi.frmo_model_org_license_ext l on o.__object_id = l.__id
left join dds.nsi_rmz_99_2_329 t329 
    on
        t329.b_id = (l.status::json->>'code')::int and  o.start_dt::date >= t329.start_dt 
        and coalesce(o.start_dt::date, '2999-01-01') <= t329.end_dt
left join dds.nsi_rmz_99_2_318 t318 
    on
        t318.b_id = (l.activity::json->>'code')::int and  o.start_dt::date >= t318.start_dt 
        and coalesce(o.start_dt::date, '2999-01-01') <= t318.end_dt    
left join dds.nsi_rmz_99_2_328 t328 
    on
        t328.b_id = (l.licenser::json->>'code')::int and  o.start_dt::date >= t328.start_dt 
        and coalesce(o.start_dt::date, '2999-01-01') <= t328.end_dt    
full join dds.nsi_frmo_model_org_license d on o.le_id = d.src_ext_id 
left join stage.nsi_frmo_model_org od on od.src_ext_id =  o."__org_id"
where rn = 1 -- избавление от дублей
distributed by (id);
