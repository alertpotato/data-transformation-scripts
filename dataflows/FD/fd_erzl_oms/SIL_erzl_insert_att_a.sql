/*
   Промежуточная таблица w_erzl_attached_a
   Версия: 1
   Дата: 22.12.2023
   Автор: Богословский О.
   Изменение:
      версия: 2.0 - 05.02.2024 - Борисенко Ю. - KMP-2392 - удалить фильтр attach_type = '1'
      версия: 3.0 - 05.07.2024 - Богословский О. - KMP-3882 - Изменить алгоритм заполнения поля dma_oms.w_erzl_insured_dm.subject
*/

truncate table dma_calc.w_erzl_attached_a;


insert into dma_calc.w_erzl_attached_a
select att.period::date as period,
       case
          when att.smo_region = 'Не определено' then '-9999'
          when substring(att.smo_region, 1, 1) = '0' then substring(att.smo_region, 2, 1)
          else att.smo_region
       end::numeric as region,
       case
          when att.smo_okato != 'M9999' then att.smo_okato || '000000'
          else att.smo_okato
       end::text as okato_id,
       att.smo_subject::varchar(300) as subject,      -- KMP-3882
       case
          when att.gender = 'Не определено' then '0'
          else att.gender
       end::integer as gender,
       att.age_y::integer as age_y,
       case
          when att.w_status = 'Не определено' then '0'
          else att.w_status
       end::integer as w_status,
       att.ctzn rus,
       --  Гражданство ЗЛ. 1 - РФ, 2 - не РФ
       att.smo::varchar(250) as smo_cd,
       att.smo_nam_mok::varchar(300) as nam_smok,
       case
          when att.parent_id = 'Не определено' then '0'
          else att.parent_id
       end::bigint as parent_id,
       att.parent_name::varchar(300) as parent_name,
       att.pcy_type2::varchar(255) as pcy_name,
       -- считаем
       sum(case
              when att.attach_status like 'Д%' then 1
              else 0
           end)::bigint as qty_att,                   -- Количество Прикрепленных
       sum(case
              when att.enp is null then 0
              else 1
           end)::bigint as qty_enp,                   -- Количество ЗЛ прикреплённых к МО (медицинской организации)
       sum(case
              when att.snils_doctor is null then 0
              else 1
           end)::bigint as qty_doctor                 -- Количество ЗЛ прикреплённых к врачам
  from dma_pre_oms.w_erzl_attached_fs as att
 where att.area_type = '1'
   -- and att.attach_type = '1'           -- KMP-2392
 group by
   att.period::date,
   (case
      when att.smo_region = 'Не определено' then '-9999'
      when substring(att.smo_region,
      1,
      1) = '0' then substring(att.smo_region,
      2,
      1)
      else att.smo_region
   end)::numeric,
   (case when att.smo_okato != 'M9999' then att.smo_okato || '000000' else att.smo_okato end)::text,
   att.smo_subject::varchar(300),
   (case
      when att.gender = 'Не определено' then '0'
      else att.gender
   end)::integer,
   att.age_y::integer,
   (case
      when att.w_status = 'Не определено' then '0'
      else att.w_status
   end)::integer,
   att.ctzn,
   att.smo::varchar(250),
   att.smo_nam_mok::varchar(300),
   (case
      when att.parent_id = 'Не определено' then '0'
      else att.parent_id
   end)::bigint,
   att.parent_name::varchar(300),
   att.pcy_type2::varchar(255)
;


analyze dma_calc.w_erzl_attached_a;

