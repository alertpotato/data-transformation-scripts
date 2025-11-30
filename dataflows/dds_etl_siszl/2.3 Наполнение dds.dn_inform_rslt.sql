--------------------------------

--dn_inform_rslt
--Ключ по полю (зависит от tm_task_id). Есть атрибут статуса (operation_type).
--Для значений create и update добавляем новую запись. При значении delete удаляем запись из таблицы слоя dds + без логирования удаления

--------------------------------

--Пересоздание stage-таблицы для хранения инкрементальных данных
create table stage.ods_to_dds_siszl_dn_inform_rslt as 

select

    t1.tm_result_id,
    t1.tm_task_id,
    cpp.master_person_id,
    t2.mpioip,
    t1.comment,
    t1.tm_result_cd,
    t1.tm_result_name,
    t1.tm_result_sys,
    t1.tm_reaction_cd,
    t1.tm_reaction_name,
    t1.tm_reaction_sys,
    t1.communication_method_cd,
    t1.communication_method_name,
    t1.communication_method_sys,
    t1.tm_result_author_id,
    t1.created_dttm,
    t1.smo_cd,
    t1.smo_name,
    t1.smo_sys,
    t1.operation_type,
    t1.ods_id

from        meta.log_document_load      t0
join        ods_siszl.dn_inform_rslt    t1  on t0.doc_ods_id = t1.ods_id
join        dds.dn_inform_task          t2  on t2.tm_task_id::text = t1.tm_task_id
left join   dma_pre.cpp_patient         cpp on cpp.oip = t2.mpioip

where   t0.stream_status_cd in ('C', 'W') --C = completed (завершено успешно); W = warning (завершено с ошибкой) 
and     t0.stream_finish_dttm is not null --Условия уточнить!
and     t0.stream_finish_dttm > --Дата вставки ods-строк в мета-таблицу строго больше max(upd_dt) из dds-таблицы
        (
            select 
                coalesce(max(update_dttm), '1900-01-01'::date) 
            from dds.dn_inform_rslt
        )
;

--------------------------------

--Вставка в целевую dds-таблицу. Для dn_inform_rslt вставка выполняется всегда (без проверки на существование ключа в dds) 
--и только для operation_type in ('create', 'update'). Merge не требуется
insert into dds.dn_inform_rslt 
    (tm_result_id, tm_task_id, mpioip, master_person_id, comment, tm_result_cd, tm_result_name, tm_result_sys, tm_reaction_cd, 
    tm_reaction_name, tm_reaction_sys, communication_method_cd, communication_method_name, communication_method_sys, 
    tm_result_author_id, created_dttm, smo_cd, smo_name, smo_sys, operation_type,
    insert_dttm, update_dttm, src_ods_id)

select

    uuid(tm_result_id)  as tm_result_id, 
    uuid(tm_task_id)    as tm_task_id, 
    mpioip, 
    master_person_id, 
    comment, 
    tm_result_cd, 
    tm_result_name, 
    tm_result_sys, 
    tm_reaction_cd, 
    tm_reaction_name, 
    tm_reaction_sys, 
    communication_method_cd, 
    communication_method_name, 
    communication_method_sys, 
    tm_result_author_id, 
    created_dttm::timestamp as created_dttm, 
    smo_cd, 
    smo_name,
    smo_sys,
    operation_type,
    now()   as insert_dttm,
    now()   as update_dttm,
    ods_id  as src_ods_id

from stage.ods_to_dds_siszl_dn_inform_rslt

where upper(operation_type) in ('CREATED', 'UPDATED') --инсёрт только по этим действиям

--Проверка на соответствие формату (там где в dds поля не-строки)
and ods_siszl.f_is_uuid(tm_result_id)         is true
and ods_siszl.f_is_uuid(tm_task_id)           is true
and ods_siszl.f_is_timestamp(created_dttm)    is true
;

--------------------------------

--Удаление строк из dds.dn_inform_rslt, если в ods пришла строка operation_type = delete
delete from dds.dn_inform_rslt
where tm_result_id::text in
    (
        select
            tm_result_id
        from stage.ods_to_dds_siszl_dn_inform_rslt
        where upper(operation_type) = 'DELETED' --удаление только по записи с действием = DELETED
    )
;

--------------------------------

--Логгирование не-валидных строк (продумать как и куда, пока что запрос примерный)
insert into stage.siszl_ods_to_dds_errors
    (
        ods_id, src_table_name, insert_dttm, update_dttm
    )

select

    ods_id,
    'ods_siszl.dn_inform_rslt'::text as src_table_name,
    now() as insert_dttm,
    now() as update_dttm

from stage.ods_to_dds_siszl_dn_inform_rslt

--Проверка на соответствие формату (там где в dds поля не-строки)
where   ods_siszl.f_is_uuid(tm_result_id)         is false
OR      ods_siszl.f_is_uuid(tm_task_id)           is false
OR      ods_siszl.f_is_timestamp(created_dttm)    is false
;

--------------------------------
