--------------------------------

--dn_plan
--Всегда в любом случае добавляем новую запись (даже при дубле бизнес-ключа plan_id)
--Соответственно, для dn_plan нет проверки на дубли (row_number) и нет конструкции merge

--------------------------------

--Пересоздание stage-таблицы для хранения инкрементальных данных
create table stage.ods_to_dds_siszl_dn_plan as 

select

    t1.plan_id,
    cpp.master_person_id,
    t1.mpioip,
    t1.group_cd,
    t1.group_sys,
    t1.profile_cd,
    t1.profile_sys,
    t1.duration_type,
    t1.duration_type_sys,
    t1.plan_status,
    t1.plan_status_sys,
    t1.sl_id,
    t1.title,
    t1.plan_start,
    t1.plan_end,
    t1.ods_id

from        meta.log_document_load  t0
join        ods_siszl.dn_plan       t1  on t0.doc_ods_id = t1.ods_id
left join   dma_pre.cpp_patient     cpp on cpp.oip = t1.mpioip

where   t0.stream_status_cd in ('C', 'W') --C = completed (завершено успешно); W = warning (завершено с ошибкой) 
and     t0.stream_finish_dttm is not null --Условия уточнить!
and     t0.stream_finish_dttm > --Дата вставки ods-строк в мета-таблицу строго больше max(upd_dt) из dds-таблицы
        (
            select 
                coalesce(max(update_dttm), '1900-01-01'::date) 
            from dds.dn_plan
        )
;

--------------------------------

--Вставка в целевую dds-таблицу
insert into dds.dn_plan
    (plan_id, master_person_id, mpioip, group_cd, group_sys, profile_cd, profile_sys, 
    duration_type_cd, duration_type_sys, plan_status_cd, plan_status_sys, sl_id, title, plan_start, plan_end, 
    insert_dttm, update_dttm, src_ods_id)

select

    plan_id::numeric(38)    as plan_id, 
    master_person_id, 
    mpioip, 
    group_cd::numeric(38)   as group_cd, 
    group_sys, 
    profile_cd::numeric(38) as profile_cd, 
    profile_sys, 
    duration_type::bigint   as duration_type_cd, 
    duration_type_sys, 
    plan_status         as plan_status_cd, 
    plan_status_sys, 
    sl_id::numeric(38)  as sl_id, 
    title, 
    plan_start::date    as plan_start, 
    plan_end::date      as plan_end, 
    now()   as insert_dttm, 
    now()   as update_dttm,
    ods_id  as src_ods_id

from stage.ods_to_dds_siszl_dn_plan

--Проверка на корректный формат по тем полям которые в dds не-строки
where   ods_siszl.f_is_number(plan_id)          is true
and     ods_siszl.f_is_number(group_cd)         is true
and     ods_siszl.f_is_number(profile_cd)       is true
and     ods_siszl.f_is_number(sl_id)            is true
and     ods_siszl.f_is_date(plan_start)         is true
and     ods_siszl.f_is_date(plan_end)           is true
and     ods_siszl.f_is_integer(duration_type)   is true
;

--------------------------------

--Логгирование не-валидных строк (продумать как и куда, пока что запрос примерный)
insert into stage.siszl_ods_to_dds_errors
    (
        ods_id, src_table_name, insert_dttm, update_dttm
    )

select

    ods_id,
    'ods_siszl.dn_plan'::text as src_table_name,
    now() as insert_dttm,
    now() as update_dttm

from stage.ods_to_dds_siszl_dn_plan

--Проверка на некорректный формат по тем полям которые в dds не-строки
where   ods_siszl.f_is_number(plan_id)          is false
OR      ods_siszl.f_is_number(group_cd)         is false
OR      ods_siszl.f_is_number(profile_cd)       is false
OR      ods_siszl.f_is_number(sl_id)            is false
OR      ods_siszl.f_is_date(plan_start)         is false
OR      ods_siszl.f_is_date(plan_end)           is false
OR      ods_siszl.f_is_integer(duration_type)   is false
;

--------------------------------
