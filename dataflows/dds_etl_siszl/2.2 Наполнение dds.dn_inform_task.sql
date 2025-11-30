--------------------------------

--dn_inform_task
--Ключ по полю (tm_task_id). Есть атрибут статуса (operation_type), принимает значения create и update.
--Для обоих значений operation_type добавляем новую запись (delete - отсутствует).

--------------------------------

--Пересоздание stage-таблицы для хранения инкрементальных данных
create table stage.ods_to_dds_siszl_dn_inform_task as 

select

    t1.tm_task_id,
    t1.tm_task_number,
    cpp.master_person_id,
    t1.mpioip,
    t1.tm_task_type_cd,
    t1.tm_task_type_name,
    t1.tm_task_type_sys,
    t1.dispensary_type_cd,
    t1.dispensary_type_name,
    t1.dispensary_type_short_name,
    t1.dispensary_type_sys,
    t1.tm_status_cd,
    t1.tm_status_name,
    t1.tm_status_sys,
    t1.ds_cd,
    t1.ds_name,
    t1.ds_sys,
    t1.end_dt,
    t1.tfoms_cd,
    t1.tfoms_name,
    t1.tfoms_sys,
    t1.mo_cd,
    t1.mo_name,
    t1.mo_sys,
    t1.planned_start_dt,
    t1.planned_end_dt,
    t1.ds_group_cd,
    t1.ds_group_name,
    t1.ds_group_sys,
    t1.disp_type_cd,
    t1.disp_type_name,
    t1.disp_type_sys,
    t1.gender_code,
    t1.full_age,
    t1.smo_cd,
    t1.smo_name,
    t1.smo_sys,
    t1.smo_user_id,
    t1.siszl_patient_id,
    t1.created_dt,
    t1.updated_dt,
    t1.tm_closed_dt,
    t1.full_message,
    t1.push_message,
    t1.dispensary_episode_id,
    t1.dispensary_episode_cmp_id,
    t1.tm_event_type,
    t1.operation_type,
    t1.ods_id

from        meta.log_document_load      t0
join        ods_siszl.dn_inform_task    t1  on t0.doc_ods_id = t1.ods_id
left join   dma_pre.cpp_patient         cpp on cpp.oip = t1.mpioip

where   t0.stream_status_cd in ('C', 'W') --C = completed (завершено успешно); W = warning (завершено с ошибкой) 
and     t0.stream_finish_dttm is not null --Условия уточнить!
and     t0.stream_finish_dttm > --Дата вставки ods-строк в мета-таблицу строго больше max(upd_dt) из dds-таблицы
        (
            select
                coalesce(max(update_dttm), '1900-01-01'::date) 
            from dds.dn_inform_task
        )
;

--------------------------------

--Вставка в целевую dds-таблицу. Вставка происходит всегда без проверок на дубли. Merge не требуется
insert into dds.dn_inform_task 
    (tm_task_id, tm_task_number, master_person_id, mpioip, tm_task_type_cd, tm_task_type_name, tm_task_type_sys, 
    dispensary_type_cd, dispensary_type_name, dispensary_type_short_name, dispensary_type_sys, tm_status_cd, tm_status_name, tm_status_sys, ds_cd, ds_name, ds_sys, 
    end_dt, tfoms_cd, tfoms_name, tfoms_sys, mo_cd, mo_name, mo_sys, planned_start_dt, planned_end_dt, ds_group_cd, ds_group_name, ds_group_sys, 
    disp_type_cd, disp_type_name, disp_type_sys, gender_code, full_age, smo_cd, smo_name, smo_sys, smo_user_id, siszl_patient_id, 
    created_dt, updated_dt, tm_closed_dt, full_message, push_message, dispensary_episode_id, dispensary_episode_cmp_id, tm_event_type, operation_type,
    insert_dttm, update_dttm, src_ods_id)

select

    uuid(tm_task_id) as tm_task_id,
    tm_task_number,
    master_person_id,
    mpioip,
    tm_task_type_cd,
    tm_task_type_name,
    tm_task_type_sys,
    dispensary_type_cd,
    dispensary_type_name,
    dispensary_type_short_name,
    dispensary_type_sys,
    tm_status_cd,
    tm_status_name,
    tm_status_sys,
    ds_cd,
    ds_name,
    ds_sys,
    end_dt::date as end_dt,
    tfoms_cd,
    tfoms_name,
    tfoms_sys,
    mo_cd,
    mo_name,
    mo_sys,
    planned_start_dt::date  as planned_start_dt,
    planned_end_dt::date    as planned_end_dt,
    ds_group_cd::numeric    as ds_group_cd,
    ds_group_name,
    ds_group_sys,
    disp_type_cd,
    disp_type_name,
    disp_type_sys,
    gender_code,
    full_age::integer as full_age,
    smo_cd,
    smo_name,
    smo_sys,
    smo_user_id,
    siszl_patient_id,
    created_dt::timestamp   as created_dt, 
    updated_dt::timestamp   as updated_dt,
    tm_closed_dt::date      as tm_closed_dt,
    full_message,
    push_message,
    dispensary_episode_id,
    dispensary_episode_cmp_id::bigint as dispensary_episode_cmp_id,
    tm_event_type,
    operation_type,
    now()   as insert_dttm,
    now()   as update_dttm,
    ods_id  as src_ods_id

from stage.ods_to_dds_siszl_dn_inform_task

--Проверка на соответствие формату (там где в dds поля не-строки)
where   ods_siszl.f_is_integer(full_age)                    is true
and     ods_siszl.f_is_uuid(tm_task_id)                     is true
and     ods_siszl.f_is_timestamp(created_dt)                is true
and     ods_siszl.f_is_timestamp(updated_dt)                is true
and     ods_siszl.f_is_date(end_dt)                         is true
and     ods_siszl.f_is_date(planned_start_dt)               is true
and     ods_siszl.f_is_date(planned_end_dt)                 is true
and     ods_siszl.f_is_date(tm_closed_dt)                   is true
and     ods_siszl.f_is_integer(dispensary_episode_cmp_id)   is true
and     ods_siszl.f_is_number(ds_group_cd)                  is true
;

--------------------------------

--Логгирование не-валидных строк (продумать как и куда, пока что запрос примерный)
--Конкретно по dn_inform_task в лог пишутся только строки, которые нарушают свой целевой формат (строка в числе, например)
insert into stage.siszl_ods_to_dds_errors
    (
        ods_id, src_table_name, insert_dttm, update_dttm
    )

select

    ods_id,
    'ods_siszl.dn_inform_task'::text as src_table_name,
    now() as insert_dttm,
    now() as update_dttm

from stage.ods_to_dds_siszl_dn_inform_task

--Проверка на некорректный формат по тем полям которые в dds не-строки
where   ods_siszl.f_is_integer(full_age)                    is false
OR      ods_siszl.f_is_uuid(tm_task_id)                     is false
OR      ods_siszl.f_is_timestamp(created_dt)                is false
OR      ods_siszl.f_is_timestamp(updated_dt)                is false
OR      ods_siszl.f_is_date(end_dt)                         is false
OR      ods_siszl.f_is_date(planned_start_dt)               is false
OR      ods_siszl.f_is_date(planned_end_dt)                 is false
OR      ods_siszl.f_is_date(tm_closed_dt)                   is false
OR      ods_siszl.f_is_integer(dispensary_episode_cmp_id)   is false
OR      ods_siszl.f_is_number(ds_group_cd)                  is false
;

--------------------------------
