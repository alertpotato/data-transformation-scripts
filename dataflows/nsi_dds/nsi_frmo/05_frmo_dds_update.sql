-- 06.09.2023 Обновление справочников ФРМО
-- Филова ЕВ
-- описание реализации в wiki - https://wiki.element-lab.ru/pages/viewpage.action?pageId=55788993
-- ссылка на задачу с постановкой - https://jira.element-lab.ru/browse/KMP-1381
-- ссылка на git - https://git.element-lab.ru/etl/dwh_scripts/-/blob/main/user_folders/evfilova/jira/KMP-1381/02_frmo_dds_update.sql

-- Для сохранения целостности данных необходимо, чтобы все таблицы обновлялись в рамках одной транзакции.
-- Если какая-то из таблиц не обновится, то для предыдущих таблиц необходимо вернуть старые данные.
-- Поэтому скрипт выполнен в виде одного файла.

-- Обновление таблицы организаций в dds
update dds.nsi_frmo_model_org_org d set end_dt = sub.end_dt, update_dttm = sub.update_dttm
from (
    select o.d_id, o.end_dt, o.update_dttm
    from stage.nsi_frmo_model_org o
) sub 
where
    sub.d_id is not null
    and d.id = sub.d_id
    and sub.end_dt != d.end_dt;

insert into dds.nsi_frmo_model_org_org (
    id, src_id, b_id, cd, addr_region_id, add_guid, cadastral_num, 
    latitude, longitude, post_index, edu_org_id, email, founder, mc_conditions_cd, kpp, legal_address_id, 
    mo_agency_kind_id, mo_dept_id, mo_level_id, full_name, short_name, ogrn, opf_id, org_type_id, 
    profile_agency_kind_id, region_id, site, terr_feature_id, cert_dt, cert_num, cert_series, inn, 
    orgn_dt, reg_dt, reg_org, reg_org_address, reg_org_name, start_dt, end_dt, src_ext_id, src_version, 
    dict_code, insert_dttm, update_dttm
)
select o.id
    , o.src_id
    , o.b_id
    , o.cd
    , o.addr_region_id
    , o.add_guid
    , o.cadastral_num
    , o.latitude
    , o.longitude
    , o.post_index
    , o.edu_org_id
    , o.email
    , o.founder
    , o.mc_conditions_cd
    , o.kpp
    , o.legal_address_id
    , o.mo_agency_kind_id
    , o.mo_dept_id
    , o.mo_level_id
    , o.full_name
    , o.short_name
    , o.ogrn
    , o.opf_id
    , o.org_type_id
    , o.profile_agency_kind_id
    , o.region_id
    , o.site
    , o.terr_feature_id
    , o.cert_dt
    , o.cert_num
    , o.cert_series
    , o.inn
    , o.orgn_dt
    , o.reg_dt
    , o.reg_org
    , o.reg_org_address
    , o.reg_org_name
    , o.start_dt
    , o.end_dt
    , o.src_ext_id
    , o.src_version
    , o.dict_code
    , o.insert_dttm
    , o.update_dttm 
from stage.nsi_frmo_model_org o 
where o.d_id is null;

-- Обновление таблицы лицензий в dds
update dds.nsi_frmo_model_org_license d set end_dt = sub.end_dt, update_dttm = sub.update_dttm
from (
    select ol.d_id, ol.end_dt, ol.update_dttm 
    from stage.nsi_frmo_model_org_license ol
) sub 
where
    sub.d_id is not null
    and d.id = sub.d_id
    and sub.end_dt != d.end_dt;

insert into dds.nsi_frmo_model_org_license (
    id, src_id, activity_id, begin_lic_dt, lic_dt, end_lic_dt, lic_num, lic_series, license_id, status_id, app_num, 
    app_dt, app_status, start_dt, end_dt, src_ext_id, src_version, dict_code, insert_dttm, update_dttm,
    src_org_id, org_id
)
select ol.id
    , ol.src_id
    , ol.activity_id
    , ol.begin_lic_dt
    , ol.lic_dt
    , ol.end_lic_dt
    , ol.lic_num
    , ol.lic_series
    , ol.license_id
    , ol.status_id
    , ol.app_num
    , ol.app_dt
    , ol.app_status
    , ol.start_dt
    , ol.end_dt
    , ol.src_ext_id
    , ol.src_version
    , ol.dict_code
    , ol.insert_dttm
    , ol.update_dttm
    , ol.src_org_id
    , ol.org_id::int8 
from stage.nsi_frmo_model_org_license ol 
where d_id is null;

-- Обновление таблицы приложений к лицензиям в dds
update dds.nsi_frmo_model_org_license_app d set end_dt = sub.end_dt, update_dttm = sub.update_dttm
from (
    select ola.d_id, ola.end_dt, ola.update_dttm 
    from stage.nsi_frmo_model_org_license_app ola
) sub 
where
    sub.d_id is not null
    and d.id = sub.d_id
    and sub.end_dt != d.end_dt;

insert into dds.nsi_frmo_model_org_license_app (
    id, src_id, status, addr_ap_id, addr_house_id, type_id, services_cd, start_dt, end_dt,
    src_ext_id, src_org_license_id, org_license_id, src_version, dict_code, insert_dttm, update_dttm
)
select ola.id,
    ola.src_id,
    ola.status,
    ola.addr_ap_id,
    ola.addr_house_id,
    ola.type_id,
    ola.services_cd,
    ola.start_dt,
    ola.end_dt,
    ola.src_ext_id,
    ola.src_org_license_id,
    ola.org_license_id,
    ola.src_version,
    ola.dict_code,
    ola.insert_dttm,
    ola.update_dttm 
from stage.nsi_frmo_model_org_license_app ola 
where d_id is null;