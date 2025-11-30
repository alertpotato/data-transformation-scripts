/*
   Промежуточная таблица w_erzl_death_a
   Версия: 1
   Дата: 22.12.2023
   Автор: Богословский О.
   Изменение:
      версия: 2.0 - 05.07.2024 - Богословский О. - KMP-3882 - Изменить алгоритм заполнения поля dma_oms.w_erzl_insured_dm.subject
*/

truncate table dma_calc.w_erzl_death_a;


insert into dma_calc.w_erzl_death_a
select ins.death_dt as period,
       case
          when ins.smo_region = 'Не определено' then '-9999'
          when substring(ins.smo_region, 1, 1) = '0' then substring(ins.smo_region, 2, 1)
          else ins.smo_region
       end::numeric as region,
       case
          when ins.smo_okato != 'M9999' then ins.smo_okato || '000000'
          else ins.smo_okato
       end::text as okato_id,
       ins.smo_subject::varchar(300) as subject,               -- KMP-3882
       case
          when ins.gender = 'Не определено' then '0'
          else ins.gender
       end::integer as gender,
       ins.age_y::integer as age_y,
       case
          when ins.w_status = 'Не определено' then '0'
          else ins.w_status
       end::integer as w_status,
       ins.ctzn as rus,
       ins.smo::varchar(250) as smo_cd,
       ins.smo_nam_mok::varchar(300) as nam_smok,
       case
          when ins.parent_id = 'Не определено' then '0'
          else ins.parent_id
       end::bigint as parent_id,
       ins.parent_name::varchar(300) as parent_name,
       ins.pcy_type2::varchar(255) as pcy_name,
       --считаем
       sum(case
              when ins.death_dt is null then 0
              else 1
           end)::bigint as qty_death                  -- Количество - ЗЛ умерших.
  from dma_pre_oms.w_erzl_insured_fs as ins
 group by ins.death_dt,
          case
             when ins.smo_region = 'Не определено' then '-9999'
             when substring(ins.smo_region, 1, 1) = '0' then substring(ins.smo_region, 2, 1)
             else ins.smo_region
          end::numeric,
          case
             when ins.smo_okato != 'M9999' then ins.smo_okato || '000000'
             else ins.smo_okato
          end::text,
          ins.smo_subject::varchar(300),
          case
             when ins.gender = 'Не определено' then '0'
             else ins.gender
          end::integer,
          ins.age_y::integer,
          case
             when ins.w_status = 'Не определено' then '0'
             else ins.w_status
          end::integer,
          ins.ctzn,
          ins.smo::varchar(250),
          ins.smo_nam_mok::varchar(300),
          case
             when ins.parent_id = 'Не определено' then '0'
             else ins.parent_id
          end::bigint,
          ins.parent_name::varchar(300),
          ins.pcy_type2::varchar(255)
;


-- '2023-07-01' -- Query OK, 1045119 rows affected (execution time: 00:04:17; total time: 00:04:17)


analyze dma_calc.w_erzl_death_a;

