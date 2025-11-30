--------------------------------

--dn_event_task
--Всегда в любом случае добавляем новую запись (даже при дубле task_id)
--Соответственно, для dn_event_task нет проверки на дубли (row_number) и нет конструкции merge

--------------------------------

--Пересоздание stage-таблицы для хранения инкрементальных данных
create table stage.ods_to_dds_siszl_dn_event_task as 

select

    t1.task_id,
    t1.plan_id,
    cpp.master_person_id,
    t1.mpioip,
    t1.task_status  as task_status_cd,
    t1.task_status_sys,
    t1.event_type   as event_type_cd,
    t1.event_type_sys,
    t1.task_start,
    t1.task_end,
    t1.closed_dt,
    t1.patient_task_status,
    t1.patient_task_status_dt,
    t1.ods_id

from        meta.log_document_load  t0
join        ods_siszl.dn_event_task t1  on t0.doc_ods_id = t1.ods_id
left join   dma_pre.cpp_patient     cpp on cpp.oip = t1.mpioip

where   t0.stream_status_cd in ('C', 'W') --C = completed (завершено успешно); W = warning (завершено с ошибкой) 
and     t0.stream_finish_dttm is not null --Условия уточнить!
and     t0.stream_finish_dttm > --Дата вставки ods-строк в мета-таблицу строго больше max(upd_dt) из dds-таблицы
        (
            select 
                coalesce(max(update_dttm), '1900-01-01'::date) 
            from dds.dn_event_task
        )
;

--------------------------------

--Вставка в целевую dds-таблицу
insert into dds.dn_event_task 
    (task_id, plan_id, master_person_id, mpioip, task_status_cd, task_status_sys, event_type_cd, event_type_sys, 
    task_start, task_end, closed_dt, patient_task_status, patient_task_status_dt, 
    insert_dttm, update_dttm, src_ods_id)

select
    task_id,
    plan_id,
    master_person_id,
    mpioip,
    task_status_cd,
    task_status_sys,
    event_type_cd::bigint   as event_type_cd,
    event_type_sys,
    task_start::date        as task_start,
    task_end::date          as task_end,
    closed_dt::date         as closed_dt,
    patient_task_status,
    patient_task_status_dt::date as patient_task_status_dt,
    now()   as insert_dttm,
    now()   as update_dttm,
    ods_id  as src_ods_id
from stage.ods_to_dds_siszl_dn_event_task

--Проверка на корректный формат по тем полям которые в dds не-строки
where   ods_siszl.f_is_date(task_start) is true
and     ods_siszl.f_is_date(task_end)   is true
and     ods_siszl.f_is_date(closed_dt)  is true
and     ods_siszl.f_is_date(patient_task_status_dt) is true
and     ods_siszl.f_is_integer(event_type_cd)       is true 
;

--------------------------------

--Логгирование не-валидных строк (продумать как и куда, пока что запрос примерный)
insert into stage.siszl_ods_to_dds_errors
    (
        ods_id, src_table_name, insert_dttm, update_dttm
    )

select

    ods_id,
    'ods_siszl.dn_event_task'::text as src_table_name,
    now() as insert_dttm,
    now() as update_dttm

from stage.ods_to_dds_siszl_dn_event_task

--Проверка на некорректный формат по тем полям которые в dds не-строки
where   ods_siszl.f_is_date(task_start)   is false
OR      ods_siszl.f_is_date(task_end)     is false
OR      ods_siszl.f_is_date(closed_dt)    is false
OR      ods_siszl.f_is_date(patient_task_status_dt) is false
OR      ods_siszl.f_is_integer(event_type_cd)       is false
;

--------------------------------
