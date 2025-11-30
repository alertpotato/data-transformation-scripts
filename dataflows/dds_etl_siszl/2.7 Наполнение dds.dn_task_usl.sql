--------------------------------

--dn_task_usl
--Зависит от task_id. При дубле usl_id заменить на новую версию

--------------------------------

--Пересоздание stage-таблицы для хранения инкрементальных данных
create table stage.ods_to_dds_siszl_dn_task_usl as 

with main_cte as 
(
    select

        t1.usl_id,
        t1.task_id,
        cpp.master_person_id,
        t1.mpioip,
        t1.ods_id,
        row_number() over (partition by t1.usl_id order by t1.version_time desc) as rn --Ищем последнюю строку в разрезе бизнес-ключа

    from        meta.log_document_load  t0
    join        ods_siszl.dn_task_usl   t1  on t0.doc_ods_id = t1.ods_id
    left join   dma_pre.cpp_patient     cpp on cpp.oip = t1.mpioip

    where   t0.stream_status_cd in ('C', 'W') --C = completed (завершено успешно); W = warning (завершено с ошибкой) 
    and     t0.stream_finish_dttm is not null --Условия уточнить!
    and     t0.stream_finish_dttm > --Дата вставки ods-строк в мета-таблицу строго больше max(upd_dt) из dds-таблицы
            (
                select 
                    coalesce(max(update_dttm), '1900-01-01'::date) 
                from dds.dn_task_usl
            )
)

select
    ods_id,
    master_person_id,
    mpioip,
    task_id,
    usl_id
from main_cte
where rn = 1 --Забираем только последние версии строк в разрезе бизнес-ключа
;

--------------------------------

--Вставка в целевую dds-таблицу (если пришла новая версия строки - обновляем, новые строки - просто вставляем)
with main_cte as
(
    select
        usl_id::numeric(38) as usl_id,
        task_id,
        master_person_id,
        mpioip,
        ods_id
    from stage.ods_to_dds_siszl_dn_task_usl
    where ods_siszl.f_is_number(usl_id) is true --Проверка на корректный формат по тем полям которые в dds не-строки
)

update dds.dn_task_usl
set
    task_id             = src.task_id,
    master_person_id    = src.master_person_id,
    mpioip              = src.mpioip,
    src_ods_id          = src.ods_id,
    update_dttm         = now()
FROM main_cte src
WHERE dds.dn_task_usl.usl_id = src.usl_id
;



with main_cte as 
(
    select
        usl_id::numeric(38) as usl_id,
        task_id,
        master_person_id,
        mpioip,
        ods_id
    from stage.ods_to_dds_siszl_dn_task_usl
    where ods_siszl.f_is_number(usl_id) is true --Проверка на корректный формат по тем полям которые в dds не-строки
)

insert into dds.dn_task_usl
    (usl_id, task_id, master_person_id, mpioip, src_ods_id, insert_dttm, update_dttm)

select
    src.usl_id,
    src.task_id,
    src.master_person_id, 
    src.mpioip,
    src.ods_id,
    now(), 
    now()
from main_cte as src
where src.usl_id not in 
    (select usl_id from main_cte);

--------------------------------

--Логгирование не-валидных строк (продумать как и куда, пока что запрос примерный)
insert into stage.siszl_ods_to_dds_errors
    (
        ods_id, src_table_name, insert_dttm, update_dttm
    )

select

    ods_id,
    'ods_siszl.dn_task_usl'::text as src_table_name,
    now() as insert_dttm,
    now() as update_dttm

from stage.ods_to_dds_siszl_dn_task_usl
where ods_siszl.f_is_number(usl_id) is false
;

--------------------------------
