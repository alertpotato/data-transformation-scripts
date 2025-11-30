/*
   Формирование витрины w_erzl_attached_dm
   Версия: 1
   Дата: 22.12.2023
   Автор: Богословский О.
   Изменение:
      версия: 2.0 - 05.02.2024 - Борисенко Ю. - KMP-2392 - удалить фильтр attach_type = '1'
*/

delete from dma_oms.w_erzl_attached_dm
 where period = left(replace('{{params.period}}', '-', ''), 6)::integer;


insert into dma_oms.w_erzl_attached_dm
select to_char(att.day_dt::timestamp, 'dd.mm.yyyy'::text) as day_dt,
       to_char(att.period::date, 'yyyymm'::text)::integer as period,
       att.smo_okato_cd::varchar(2) o2_ter_b_id,
       case
          when att.smo_okato != 'M9999' then (att.smo_okato || '000000')::varchar(255)
          else att.smo_okato
       end as okato_code,
       case
          when att.smo_subject = '0' then 'Не определено'
          else att.smo_subject
       end::varchar(300) as o2_okato_name,
       case
          when att.gender = '1' then 'Мужской'
          when att.gender = '2' then 'Женский'
          else 'Не определено'
       end::text as gender,
       att.age_y::float8 as age_y,
       case
          when att.newborn_flg = 0 then 'N'
          else 'Y'
       end::text as new_baby_flg,
       case
          when att.death_dt is null then 0
          else 1
       end::int4 as death_flg,
       att.mo_code::varchar(300) f3_mo_b_id,
       att.mo_nam_mok::varchar(300) f3_nam_mok,
       att.area_type::varchar(16) area_type,
       coalesce(att.attach_type, '-9999')::varchar(255) as attach_type,
       att.area_num::varchar(255) area_num,
       att.attach_method::int4 attach_method,
       case
          when att.snils_doctor is null then '0'
          else att.snils_doctor
       end::varchar(255) as doctor_snils,
       att.attach_status::varchar(255) attach_status,  --'Статус страхования в ОМС: Y застрахован, N - не застрахован'
       --вычисления
       sum(1)::int8 as qty
  from dma_pre_oms.w_erzl_attached_fs as att
 where att.area_type = '1'
   -- and att.attach_type = '1'           -- KMP-2392
   and substring(att.attach_status, 1, 1) = 'Д' -- пока не включаем
   and att.period = '{{params.period}}'
 group by to_char(att.day_dt::timestamp, 'dd.mm.yyyy'::text),
       to_char(att.period::date, 'yyyymm'::text)::integer,
       att.smo_okato_cd::varchar(2),
       case
          when att.smo_okato != 'M9999' then (att.smo_okato || '000000')::varchar(255)
          else att.smo_okato
       end,
       case
          when att.smo_subject = '0' then 'Не определено'
          else att.smo_subject
       end::varchar(300),
       case
          when att.gender = '1' then 'Мужской'
          when att.gender = '2' then 'Женский'
          else 'Не определено'
       end::text,
       att.age_y::float8,
       case
          when att.newborn_flg = 0 then 'N'
          else 'Y'
       end::text,
       case
          when att.death_dt is null then 0
          else 1
       end::int4,
       att.mo_code::varchar(300),
       att.mo_nam_mok::varchar(300),
       att.area_type::varchar(16),
       coalesce(att.attach_type, '-9999')::varchar(255),
       att.area_num::varchar(255),
       att.attach_method::int4,
       case
          when att.snils_doctor is null then '0'
          else att.snils_doctor
       end::varchar(255),
       att.attach_status::varchar(255)
;


-- '2023-07-01' -- Query OK, 14782649 rows affected (execution time: 00:01:01; total time: 00:01:01)


analyze dma_oms.w_erzl_attached_dm;


