--------------------------------

--lk_inform
--Всегда добавляем новую запись
--Соответственно, для lk_inform нет проверки на дубли (row_number) и нет конструкции merge

--------------------------------

--Пересоздание stage-таблицы для хранения инкрементальных данных
create table stage.ods_to_dds_siszl_lk_inform as 

select

    cpp.master_person_id,
    t1.mpioip,
    t1.last_login_dt,
    t1.ods_id

from        meta.log_document_load  t0
join        ods_siszl.lk_inform     t1  on t0.doc_ods_id = t1.ods_id
left join   dma_pre.cpp_patient     cpp on cpp.oip = t1.mpioip

where   t0.stream_status_cd in ('C', 'W') --C = completed (завершено успешно); W = warning (завершено с ошибкой) 
and     t0.stream_finish_dttm is not null --Условия уточнить!
and     t0.stream_finish_dttm > --Дата вставки ods-строк в мета-таблицу строго больше max(upd_dt) из dds-таблицы
        (
            select 
                coalesce(max(update_dttm), '1900-01-01'::date) 
            from dds.lk_inform
        )
;

--------------------------------

--Вставка в целевую dds-таблицу
insert into dds.lk_inform 
    (master_person_id, mpioip, last_login_dt, 
    src_ods_id, insert_dttm, update_dttm)

select

    master_person_id,
    mpioip,
    last_login_dt::date as last_login_dt,
    ods_id  as src_ods_id,
    now()   as insert_dttm,
    now()   as update_dttm

from stage.ods_to_dds_siszl_lk_inform

--Проверка на корректный формат по тем полям которые в dds не-строки
where ods_siszl.f_is_date(last_login_dt) is true
;

--------------------------------

--Логгирование не-валидных строк (продумать как и куда, пока что запрос примерный)
insert into stage.siszl_ods_to_dds_errors
    (
        ods_id, src_table_name, insert_dttm, update_dttm
    )

select

    ods_id,
    'ods_siszl.lk_inform'::text as src_table_name,
    now() as insert_dttm,
    now() as update_dttm

from stage.ods_to_dds_siszl_lk_inform

--Проверка на некорректный формат по тем полям которые в dds не-строки
where ods_siszl.f_is_date(last_login_dt) is false
;

--------------------------------
