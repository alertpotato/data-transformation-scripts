--------------------------------

--dn_signal_flags
--Ключ по полю signal_flag_id, зависит от tm_task_id
--Проверяем по signal_flag_id. При дубле отклоняем новую версию, записываем в логи

--------------------------------

--Пересоздание stage-таблицы для хранения инкрементальных данных
create table stage.ods_to_dds_siszl_dn_signal_flags as 

select

    t1.tm_task_id,
    t1.signal_flag_id,
    cpp.master_person_id,
    t2.mpioip,
    t1.signal_flag_cd,
    t1.signal_flag_name,
    t1.signal_flag_sys,
    t1.period_start,
    t1.period_end,
    t1.ods_id,

    --Определяем - были ли в dds уже строки по такому ключу
    case 
        when dds.signal_flag_id is not null 
            then 1
        else 0
    end as dup_flg,

    row_number() over (partition by t1.signal_flag_id order by t1.version_time asc) as rn --Для поиска дублей, забираем первую (для dn_signal_flags - именно первую!) строку в истории

from        meta.log_document_load      t0
join        ods_siszl.dn_signal_flags   t1  on t0.doc_ods_id = t1.ods_id
join        dds.dn_inform_task          t2  on t2.tm_task_id::text = t1.tm_task_id
left join   dma_pre.cpp_patient         cpp on cpp.oip = t2.mpioip
left join   dds.dn_signal_flags         dds on dds.signal_flag_id::text = t1.signal_flag_id --Обратный join на dds-таблицу для выявления уже имеющихся по ключу строк

where   t0.stream_status_cd in ('C', 'W') --C = completed (завершено успешно); W = warning (завершено с ошибкой) 
and     t0.stream_finish_dttm is not null --Условия уточнить!
and     t0.stream_finish_dttm > --Дата вставки ods-строк в мета-таблицу строго больше max(upd_dt) из dds-таблицы
        (
            select 
                coalesce(max(update_dttm), '1900-01-01'::date) 
            from dds.dn_signal_flags
        )
;

--------------------------------

--Вставка в целевую dds-таблицу. Вставка происходит только по тем строкам, ключ которых ещё не существует в dds (dup_flg = 0)
insert into dds.dn_signal_flags 
    (tm_task_id, signal_flag_id, master_person_id, mpioip, signal_flag_cd, 
    signal_flag_name, signal_flag_sys, period_start, period_end,
    insert_dttm, update_dttm, src_ods_id)

select 

    uuid(tm_task_id)        as tm_task_id,
    uuid(signal_flag_id)    as signal_flag_id,
    master_person_id,
    mpioip,
    signal_flag_cd::integer as signal_flag_cd,
    signal_flag_name,
    signal_flag_sys,
    period_start::date  as period_start,
    period_end::date    as period_end,
    now()   as insert_dttm,
    now()   as update_dttm,
    ods_id  as src_ods_id

from stage.ods_to_dds_siszl_dn_signal_flags

where rn = 1 --Только самые "старые" строки в разрезе ключа с сортировкой по upd_dttm asc
and dup_flg = 0 --Строки, которых ещё не было в dds по ключу

--Проверка на корректный формат по тем полям которые в dds не-строки
and ods_siszl.f_is_uuid(tm_task_id)           is true
and ods_siszl.f_is_uuid(signal_flag_id)       is true
and ods_siszl.f_is_integer(signal_flag_cd)    is true
and ods_siszl.f_is_date(period_start)         is true
and ods_siszl.f_is_date(period_end)           is true
;

--------------------------------

--Логгирование не-валидных строк (продумать как и куда, пока что запрос примерный)
--Конкретно по dn_signal_flags в лог пишутся: строки, которые уже были в dds (по ключу), строки-дубли (если в одной ods-пачке пришло N строк по ключу)
--и строки, которые нарушают свой целевой формат (строка в числе, например)
insert into stage.siszl_ods_to_dds_errors
    (
        ods_id, src_table_name, insert_dttm, update_dttm
    )

select

    ods_id,
    'ods_siszl.dn_signal_flags'::text as src_table_name,
    now() as insert_dttm,
    now() as update_dttm

from stage.ods_to_dds_siszl_dn_signal_flags

where rn > 1 --Строки-дубли в одной ods-пачке данных
or dup_flg = 1 --Строки, которые уже были в dds (по ключу)

--Проверка на некорректный формат по тем полям которые в dds не-строки
or 
    (
            ods_siszl.f_is_uuid(tm_task_id)           is false
        OR  ods_siszl.f_is_uuid(signal_flag_id)       is false
        OR  ods_siszl.f_is_integer(signal_flag_cd)    is false
        OR  ods_siszl.f_is_date(period_start)         is false
        OR  ods_siszl.f_is_date(period_end)           is false
    )
;

--------------------------------
