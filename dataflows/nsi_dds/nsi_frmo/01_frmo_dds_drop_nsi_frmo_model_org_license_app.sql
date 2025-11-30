-- 06.09.2023 Обновление справочников ФРМО
-- Филова ЕВ
-- описание реализации в wiki - https://wiki.element-lab.ru/pages/viewpage.action?pageId=55788993
-- ссылка на задачу с постановкой - https://jira.element-lab.ru/browse/KMP-1381
-- ссылка на git - https://git.element-lab.ru/etl/dwh_scripts/-/blob/main/user_folders/evfilova/jira/KMP-1381/01_frmo_dds_stage.sql


-- Удаление старых таблиц в схеме stage
drop table if exists stage.nsi_frmo_model_org_license_app;
